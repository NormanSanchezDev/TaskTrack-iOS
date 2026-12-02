---
title: "Data layer"
aliases: []
type: architecture
status: active
created: 2026-12-01
updated: 2026-12-02
platform:
  - ios
  - watchos
layer:
  - data
feature:
  - pomodoro
  - projects
tags:
  - type/architecture
  - layer/data
related:
  - "[[02-Development/01-Architecture/Domain-Layer]]"
  - "[[02-Development/01-Architecture/Dependency-Injection]]"
  - "[[02-Development/02-Features/Pomodoro]]"
  - "[[02-Development/02-Features/Projects]]"
  - "[[02-Development/05-ADR/ADR-0008 Milestones as SwiftData relationship and computed project statistics]]"
---

# Data layer

Location: `Packages/TaskTrackKit/Sources/Data`. The only module that imports SwiftData. Local-first: the on-device store is the source of truth and every operation works offline.

## Files

| Folder | Type | Visibility | Responsibility |
|--------|------|------------|----------------|
| `Persistence` | `PersistenceController` | public | `makeContainer(inMemory:)` builds the `ModelContainer` with the four entities; older stores open through lightweight migration |
| `Persistence` | `TaskEntity` | internal | `@Model` for tasks, optional `milestone` |
| `Persistence` | `ProjectEntity` | internal | `@Model` for projects, `details = ""`, optional `updatedAt`; `tasks` and `milestones` relationships with cascade delete |
| `Persistence` | `MilestoneEntity` | internal | `@Model` for milestones, unique `id`, every attribute with a default or optional; `tasks` relationship with nullify delete |
| `Persistence` | `PomodoroSessionEntity` | internal | `@Model` for one segment of a Pomodoro cycle, `#Unique` on `cycleID` + `segmentIndex`, every property with a default |
| `Persistence` | `SampleData` | public | `seed(into:)` inserts Inbox, Personal with the milestone "Weekly errands" and three tasks for previews |
| `Mappers` | `TaskMapper`, `ProjectMapper`, `MilestoneMapper`, `PomodoroSessionMapper` | internal | Entity ↔ domain conversion; a Pomodoro record with an unknown segment or status maps to `nil`; `updatedAt ?? createdAt` for projects; a milestone or task without project maps to `nil` |
| `Repositories` | `SwiftDataTaskRepository` | public | Implements `TaskRepository` on a `ModelContext` |
| `Repositories` | `SwiftDataProjectRepository` | public | Implements `ProjectRepository` on a `ModelContext` |
| `Repositories` | `SwiftDataMilestoneRepository` | public | Implements `MilestoneRepository` on a `ModelContext` |
| `Repositories` | `SwiftDataPomodoroRepository` | public | Implements `PomodoroRepository` on a `ModelContext` |

## Data model

```d2
direction: right
ProjectEntity: {
  shape: sql_table
  id: UUID {constraint: primary_key}
  name: String
  colorHex: String
  emoji: String
  details: "String = \"\""
  isDefault: Bool
  createdAt: Date
  updatedAt: Date?
}
MilestoneEntity: {
  shape: sql_table
  id: UUID {constraint: [primary_key; unique]}
  name: String
  details: String?
  statusRaw: String
  dueDate: Date?
  position: Int
  createdAt: Date
  completedAt: Date?
  project: ProjectEntity {constraint: foreign_key}
}
MilestoneEntity.project -> ProjectEntity.id: "many to one (cascade on project delete)"
TaskEntity: {
  shape: sql_table
  id: UUID {constraint: primary_key}
  title: String
  statusRaw: String
  dueDate: Date
  assignee: String?
  createdAt: Date
  project: ProjectEntity {constraint: foreign_key}
  milestone: MilestoneEntity? {constraint: foreign_key}
}
TaskEntity.project -> ProjectEntity.id: "many to one (cascade on project delete)"
TaskEntity.milestone -> MilestoneEntity.id: "many to one (nullify on milestone delete)"
PomodoroSessionEntity: {
  shape: sql_table
  id: UUID
  cycleID: UUID {constraint: unique}
  segmentIndex: Int {constraint: unique}
  taskID: UUID
  projectID: UUID
  phaseRaw: String
  focusSessionNumber: Int
  startedAt: Date
  expectedEndAt: Date?
  completedAt: Date?
  accumulatedFocusDuration: Double
  remainingDuration: Double
  statusRaw: String
  verificationRaw: String?
}
```

## Repository behaviour

| Operation | Implementation detail |
|-----------|-----------------------|
| `save` | Fetches by `id`; updates the existing entity or inserts a new one; then `context.save()` |
| `delete(id:)` on projects | Deletes the `ProjectEntity`; SwiftData cascades to its `TaskEntity` and `MilestoneEntity` rows |
| Project `save(_:milestones:)` | Upserts the project, deletes its milestones missing from the list, upserts the rest, then one `context.save()`; on any error `context.rollback()` and rethrows. A milestone of another project throws `milestoneNotInProject` |
| Milestone `save(_:)`, `delete(id:keeping:)` | Upsert (and delete) inside one `context.save()` with rollback on error; unknown project throws `projectNotFound` |
| Milestone delete | SwiftData nullifies `TaskEntity.milestone` on the milestone's tasks; tasks and sessions stay |
| Task `save` | Links the milestone only if it belongs to the task's project, so moving a task to another project drops its milestone |
| Pomodoro `fetchSessions(projectID:taskIDs:)` | Predicate `projectID == id || taskIDs.contains(taskID)`, sorted by `startedAt` and `segmentIndex` |
| `fetchAll(projectID:)` | Predicate on the related project ID when not `nil` |
| `fetchDefault` | Predicate `isDefault == true` |
| Pomodoro `save` | Upserts every session by `(cycleID, segmentIndex)` and saves once; a stored `completed`, `interrupted` or `canceled` record is left unchanged; on error the context rolls back |
| Pomodoro `taskID`, `projectID` | Plain UUIDs without relationships, so the history survives deleting a task or project |
| Errors | SwiftData errors propagate to the use case and then to the view model, which shows them |

## Migration

Adding milestones changes the schema without `VersionedSchema`: SwiftData infers a lightweight migration because every new attribute has a default or is optional (decision in [[02-Development/05-ADR/ADR-0008 Milestones as SwiftData relationship and computed project statistics|ADR-0008]]).

| Change | Value for existing rows |
|--------|-------------------------|
| `ProjectEntity.details` | `""` |
| `ProjectEntity.updatedAt` | `nil`, read as `createdAt` by `ProjectMapper` |
| `ProjectEntity.milestones` | Empty |
| `TaskEntity.milestone` | `nil` |
| `MilestoneEntity` | New, empty table |

`ProjectStoreMigrationTests` writes an on-disk store with `LegacyStoreSchema` (the entities before milestones), reopens it with `PersistenceController.schema` and checks IDs, name, emoji, `details == ""`, `updatedAt == createdAt`, no milestones, the task and its Pomodoro session.

## Store lifetime

`AppContainer` keeps the `ModelContainer` alive for the whole app. The repositories only hold `mainContext`, and a context stops working once its container is released (see [[01-Business/03-InternalBugs/IB-0003 ModelContainer released at launch|IB-0003]]).

| Factory | Store | Use |
|---------|-------|-----|
| `AppContainer.live()` | On disk | App |
| `AppContainer.inMemory()` | Memory | Integration tests |
| `AppContainer.preview()` | Memory + `SampleData` | `#Preview` |

Tests: `DataTests` (tag `slow`), see [[02-Development/03-Testing/Strategy|Testing strategy]]. Back to [[02-Development/01-Architecture/_Index|Architecture]].
