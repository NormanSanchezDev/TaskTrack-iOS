---
title: "ADR-0008 Milestones as SwiftData relationship and computed project statistics"
aliases: []
type: adr
status: accepted
created: 2026-12-02
updated: 2026-12-02
platform:
  - ios
  - watchos
layer:
  - domain
  - data
feature:
  - projects
  - pomodoro
tags:
  - type/adr
  - status/accepted
  - feature/projects
  - feature/pomodoro
  - layer/domain
  - layer/data
related:
  - "[[01-Business/01-UserStories/US-0006 Project management and milestones]]"
  - "[[02-Development/02-Features/Projects]]"
  - "[[02-Development/01-Architecture/Domain-Layer]]"
  - "[[02-Development/01-Architecture/Data-Layer]]"
  - "[[02-Development/05-ADR/ADR-0006 Pomodoro engine with persisted timestamps]]"
  - "[[02-Development/05-ADR/_Index]]"
---

# ADR-0008 Milestones as SwiftData relationship and computed project statistics

| Field | Value |
|-------|-------|
| Date | 2026-12-02 |
| Status | accepted |
| Deciders | BA and tech manager, reconciled by the orchestrator |
| User story | [[01-Business/01-UserStories/US-0006 Project management and milestones\|US-0006]] |

## Context

[[01-Business/01-UserStories/US-0006 Project management and milestones|US-0006]] adds milestones to projects, an optional milestone to tasks, a description and `updatedAt` to projects, and progress and focus statistics per project and milestone. Existing stores must open with every project, task and Pomodoro session intact. Pomodoro sessions already store `taskID` and `projectID` as plain UUIDs so their history survives deleting a task or project ([[02-Development/01-Architecture/Data-Layer|Data layer]]). Tasks can move between projects, so a session's stored `projectID` can differ from its task's current project.

## Decision

| Part | Decision |
|------|----------|
| Milestone storage | New `MilestoneEntity` linked to `ProjectEntity` and `TaskEntity` with SwiftData relationships, not with stored UUIDs |
| Delete rules | `ProjectEntity.milestones` cascades: deleting a project deletes its milestones (and, as before, its tasks). `MilestoneEntity.tasks` nullifies: deleting a milestone leaves its tasks in the project with no milestone |
| Pomodoro sessions | Unchanged: no relationship to tasks, projects or milestones, so no delete rule can remove focus history |
| Domain shape | `TaskItem.milestoneID: UUID?` and `Milestone.projectID: UUID`; the Data mappers translate to and from the relationships |
| Migration | Lightweight migration inferred by SwiftData, without `VersionedSchema` or `SchemaMigrationPlan`. Every added attribute has a default or is optional: `details = ""`, `updatedAt: Date?` (mapped to `createdAt` when `nil`), `milestone: MilestoneEntity?`, new `MilestoneEntity` table |
| Statistics | Computed on every load by the pure `ProjectStatisticsCalculator` in `Domain/Services`; no aggregate (focused time, counts, progress) is stored |
| Focus rule | Reuses `FocusStatistics.record(_:)`: only focus segments with status `completed` count, summing `accumulatedFocusDuration`; breaks and interrupted, canceled, active or paused sessions add nothing |
| Attribution (rule 3) | Each session counts once. If its task exists, it counts for the task's current project and current milestone. If its task was deleted, it counts only for the session's stored `projectID` and for no milestone |
| Session query | `PomodoroRepository.fetchSessions(projectID:taskIDs:)` returns sessions recorded for the project OR for any of its current tasks; a filter on `projectID` alone would miss sessions of tasks moved into the project |
| Atomic writes | `ProjectRepository.save(_:milestones:)` and `MilestoneRepository.save(_:)` / `delete(id:keeping:)` write in one `context.save()` and roll back on error |

The relationship declarations carry the two delete rules; the Domain contracts on `ProjectRepository` and `MilestoneRepository` state them for callers, so the entities need no extra comment.

```swift
@Relationship(deleteRule: .cascade, inverse: \MilestoneEntity.project)
var milestones: [MilestoneEntity] = []

@Relationship(deleteRule: .nullify, inverse: \TaskEntity.milestone)
var tasks: [TaskEntity] = []
```

```d2
direction: right
session: PomodoroSession {shape: page}
task: Task exists? {shape: diamond}
current: "Task's current project\n+ task's current milestone"
recorded: "session.projectID only\n(no milestone)"
skip: Not counted for this project
session -> task
task -> current: yes
task -> recorded: "no, task deleted"
task -> skip: "no, task moved and still exists elsewhere"
```

## Options considered

| Option | Pros | Cons |
|--------|------|------|
| SwiftData relationships with cascade and nullify (chosen) | Delete rules enforced by the store; one save covers related rows | Data layer must map relationships to IDs |
| Plain `milestoneID` UUID on `TaskEntity` | Same pattern as Pomodoro sessions | Deleting a milestone needs manual cleanup of tasks; dangling IDs possible |
| Implicit lightweight migration (chosen) | No schema versions to maintain; covered by `ProjectStoreMigrationTests` on a legacy on-disk store | Every future attribute must keep a default or be optional, or a `VersionedSchema` becomes necessary |
| `VersionedSchema` with `SchemaMigrationPlan` | Explicit, supports custom transforms | Requires freezing a V1 copy of every entity for a change that only adds fields |
| Computed statistics (chosen) | Always consistent with tasks, milestones and sessions; nothing to synchronise | Recomputed on each load of the detail screen |
| Stored aggregates on project and milestone | Cheaper reads | Must be updated on every task, milestone and session change, and after task moves or deletes |
| Attribute by `session.projectID` only | One simple predicate | Sessions follow the old project after a task moves; milestones can't be attributed |

## Consequences

| Consequence | Mitigation |
|-------------|------------|
| Moving a task to another project moves its past focus time with it | Intended by rule 3; `SwiftDataTaskRepository` drops the milestone when the task changes project |
| Statistics need the set of deleted task IDs | `DefaultFetchProjectStatisticsUseCase` checks each unknown `taskID` among the fetched sessions with `TaskRepository.fetch(id:)` |
| Store schema must stay lightweight-compatible | New attributes get defaults; `ProjectStoreMigrationTests` writes a store with the pre-milestone schema (`LegacyStoreSchema`) and reopens it with the current one |
| Milestone status and progress are separate concepts | Progress comes from task completion only; recording focus never changes `MilestoneStatus` |

Back to [[02-Development/05-ADR/_Index|ADR]].
