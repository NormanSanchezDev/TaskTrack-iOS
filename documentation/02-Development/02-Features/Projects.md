---
title: "Projects"
aliases: []
type: feature
status: active
created: 2026-12-01
updated: 2026-12-02
platform:
  - ios
  - watchos
layer:
  - presentation
  - domain
feature:
  - projects
tags:
  - type/feature
  - feature/projects
  - layer/presentation
  - layer/domain
related:
  - "[[02-Development/01-Architecture/Domain-Layer]]"
  - "[[02-Development/01-Architecture/Data-Layer]]"
  - "[[02-Development/01-Architecture/Presentation-Layer]]"
  - "[[02-Development/02-Features/Tasks]]"
  - "[[02-Development/02-Features/Pomodoro]]"
  - "[[01-Business/01-UserStories/US-0003 Manage projects]]"
  - "[[01-Business/01-UserStories/US-0006 Project management and milestones]]"
  - "[[02-Development/05-ADR/ADR-0008 Milestones as SwiftData relationship and computed project statistics]]"
---

# Projects

Projects group tasks, define milestones and show progress and focused Pomodoro time. Milestones, statistics and the milestone picker exist on iOS only; watchOS edits the project description and keeps the fields it does not show. Behaviour comes from [[01-Business/01-UserStories/US-0003 Manage projects|US-0003]] and [[01-Business/01-UserStories/US-0006 Project management and milestones|US-0006]]; the storage and statistics decisions are in [[02-Development/05-ADR/ADR-0008 Milestones as SwiftData relationship and computed project statistics|ADR-0008]].

## Screens

| Screen | View model | Use cases | Interactions |
|--------|------------|-----------|--------------|
| `ProjectListView` | `ProjectListViewModel` | `FetchProjects`, `CountProjectTasks`, `EnsureDefaultProject`, `DeleteProject` | Leading swipe Edit, trailing swipe Delete with confirmation dialog, `+` adds a project |
| `ProjectFormView` | `ProjectFormViewModel` | `FetchProject`, `SaveProject` | Name and description with `n/100` and `n/1000` counters and an error in the section footer once the field is touched; colour and emoji chips; when creating, `ProjectFormMilestonesSection` adds and removes milestones from a `MilestoneDraft` |
| `ProjectDetailView` (iOS) | `ProjectDetailViewModel` | `FetchProject`, `FetchTasks`, `DeleteTask`, `FetchProjectStatistics`, `SaveMilestones`, `DeleteMilestone` | `ProjectDetailHeader`, `ProjectStatisticsSection`, milestones section with `MilestoneRow` and `MilestoneEditorView` sheet, tasks with focus per task, own `EditMode` for move and delete, Edit project, Add task with `projectID` preset |
| `ProjectDetailView` (watchOS) | `ProjectDetailViewModel` | `FetchProject`, `FetchTasks`, `DeleteTask` | Task rows of the project |
| `TaskFormView` (iOS) | `TaskFormViewModel` | `FetchMilestones` (plus the task use cases) | Optional Milestone picker under Project, see [[02-Development/02-Features/Tasks\|Tasks]] |

## Platforms

| Item | iOS | watchOS |
|------|-----|---------|
| Description field | Required except for the Inbox | Required except for the Inbox |
| Milestones in the create form | Yes | — |
| Milestones and statistics in the detail | Yes | — |
| Milestone picker in the task form | Yes | — (an existing `milestoneID` is kept; it is cleared if the project changes) |
| Preserves `details` and `milestoneID` when editing | Yes | Yes, the form view models start from the stored value |

## Model

```d2
direction: right
Project: {
  shape: sql_table
  id: UUID {constraint: primary_key}
  name: "String (1-100)"
  details: "String (1-1000, Inbox may be empty)"
  colorHex: String
  emoji: String
  isDefault: Bool
  createdAt: Date
  updatedAt: Date
}
Milestone: {
  shape: sql_table
  id: UUID {constraint: primary_key}
  projectID: UUID {constraint: foreign_key}
  name: "String (1-100)"
  details: "String? (0-1000)"
  status: MilestoneStatus
  dueDate: Date?
  position: Int
  createdAt: Date
  completedAt: Date?
}
TaskItem: {
  shape: sql_table
  id: UUID {constraint: primary_key}
  projectID: UUID {constraint: foreign_key}
  milestoneID: UUID? {constraint: foreign_key}
  status: TaskStatus
}
PomodoroSession: {
  shape: sql_table
  id: UUID {constraint: primary_key}
  taskID: UUID
  projectID: UUID
  phase: PomodoroPhase
  status: PomodoroSessionStatus
  accumulatedFocusDuration: TimeInterval
}
Milestone.projectID -> Project.id: "cascade on project delete"
TaskItem.projectID -> Project.id: "cascade on project delete"
TaskItem.milestoneID -> Milestone.id: "nullify on milestone delete"
PomodoroSession.taskID -> TaskItem.id: "plain UUID, history kept" {style.stroke-dash: 3}
PomodoroSession.projectID -> Project.id: "plain UUID, history kept" {style.stroke-dash: 3}
```

## Creation flow

`ProjectFormViewModel` generates the project ID once, so a retry after a failed save updates the same project instead of adding a second one. A milestone still typed in the draft is added on Save when it is valid; an invalid draft keeps Save disabled.

```d2
direction: down
form: ProjectFormView
vm: ProjectFormViewModel
uc: SaveProjectUseCase
repo: "ProjectRepository.save(_:milestones:)"
store: SwiftData store {shape: cylinder}
form -> vm: "Save (ignored while isSaving)"
vm -> vm: "commit valid MilestoneDraft"
vm -> uc: "project (draftID) + milestones"
uc -> uc: "ProjectValidation, position = index, updatedAt = now"
uc -> repo
repo -> store: "upsert project + milestones, delete absent ones\none context.save(), rollback on error"
vm -> form: "true: router.pop()\nfalse: alert, fields kept"
```

## Statistics flow

```d2
direction: down
detail: ProjectDetailViewModel
uc: FetchProjectStatisticsUseCase
tasks: "TaskRepository.fetchAll(projectID:)"
milestones: "MilestoneRepository.fetchAll(projectID:)"
sessions: "PomodoroRepository.fetchSessions(projectID:taskIDs:)"
deleted: "TaskRepository.fetch(id:)\nfor unknown session taskIDs"
calc: ProjectStatisticsCalculator {shape: hexagon}
stats: ProjectStatistics {shape: page}
detail -> uc: "load / after every write"
uc -> tasks
uc -> milestones
uc -> sessions: "current task IDs"
uc -> deleted
uc -> calc: "tasks, milestones, sessions, deletedTaskIDs"
calc -> stats: "focus, Pomodoros, task and milestone progress,\nMilestoneStatistics, focus per task"
stats -> detail
```

| Statistic | Rule |
|-----------|------|
| Focused time, completed Pomodoros | Focus segments with status `completed` only, through `FocusStatistics.record(_:)`; each session counted once |
| Attribution | Session of an existing task → task's current project and milestone. Session of a deleted task → `session.projectID` only, no milestone |
| Task progress | `done` tasks / all tasks; `0` when there are none |
| Milestone progress (per milestone) | `done` tasks of the milestone / its tasks; `0` when it has none; independent of `MilestoneStatus` |
| Milestone progress (project) | `completed` milestones / milestones that are not `canceled`; `0` when the denominator is `0` |

## Rules

| Rule | Enforced by |
|------|-------------|
| Inbox always exists and is listed first | `EnsureDefaultProjectUseCase`, `FetchProjectsUseCase` |
| Inbox can't be deleted | `DeleteProjectUseCase` (`cannotDeleteDefaultProject`), shown as an alert |
| Deleting a project deletes its tasks and milestones; sessions stay | Cascade relationships in `ProjectEntity` |
| Name 1–100, description 1–1000 (optional for the Inbox), trimmed | `ProjectValidation` in `SaveProjectUseCase`; the form view models use the same rules for `canSave` and footers |
| Editing a project never changes its milestones | `SaveProjectUseCase(_:)` → `ProjectRepository.save(_:)` |
| Project and milestones of a new project are written together | `SaveProjectUseCase(_:milestones:)` → `ProjectRepository.save(_:milestones:)` |
| New milestone is `pending` and goes last | `Milestone` default status; `ProjectDetailViewModel.newMilestone()` sets `position` to the current count |
| Positions are `0..n-1` after save, move or delete, in one write | `SaveMilestonesUseCase`, `DeleteMilestoneUseCase` → `MilestoneRepository.delete(id:keeping:)` |
| `completedAt` is set on entering `completed` and cleared on leaving it | `Milestone.stampingCompletion(previous:now:)` in `SaveMilestonesUseCase` and `SaveProjectUseCase` |
| Deleting a milestone keeps its tasks without a milestone | Nullify relationship on `MilestoneEntity.tasks` |
| A task's milestone belongs to the task's project | `SaveTaskUseCase` (`milestoneNotInProject`); `SwiftDataTaskRepository` drops the milestone when the task changes project |
| Milestone editing only starts from the stored list | `ProjectDetailViewModel.hasCurrentMilestones` is `false` until a reload succeeds; `canEditMilestones` disables add, move and delete |
| Each row shows the task count | `CountProjectTasksUseCase` → `ProjectSummary` |

## Navigation

```d2
direction: right
list: ProjectListView
detail: ProjectDetailView
form: ProjectFormView
editor: "MilestoneEditorView (sheet)"
taskform: TaskFormView
list -> detail: row tap
list -> form: + / Edit
detail -> form: Edit project
detail -> editor: "Add milestone / tap milestone"
detail -> taskform: Add task (projectID)
```

## Tests

| Suite | Target | Tags |
|-------|--------|------|
| `SaveProjectUseCaseTests`, `DeleteProjectUseCaseTests`, `FetchProjectsUseCaseTests`, `EnsureDefaultProjectUseCaseTests` | `DomainTests` | `.domain`, `.useCase`, `.projects` |
| `MilestoneUseCasesTests` | `DomainTests` | `.domain`, `.useCase`, `.projects`, `.milestones` |
| `FetchProjectStatisticsUseCaseTests` | `DomainTests` | `.domain`, `.useCase`, `.projects` |
| `ProjectStatisticsCalculatorTests` | `DomainTests` | `.domain`, `.projects`, `.milestones` |
| `SwiftDataProjectRepositoryTests` | `DataTests` | `.data`, `.repository`, `.persistence`, `.projects`, `.slow` |
| `SwiftDataMilestoneRepositoryTests` | `DataTests` | `.data`, `.repository`, `.persistence`, `.milestones`, `.slow` |
| `ProjectStoreMigrationTests` | `DataTests` | `.data`, `.persistence`, `.projects`, `.milestones`, `.slow` |
| `ProjectListViewModelTests`, `ProjectFormViewModelTests` | `TaskTrackTests` | `.presentation`, `.viewModel`, `.projects` |
| `ProjectDetailViewModelTests` | `TaskTrackTests` | `.presentation`, `.viewModel`, `.projects`, `.milestones` |
| `ProjectFormViewModelTests` | `TaskTrackWatch Watch AppTests` | `.presentation`, `.viewModel`, `.projects` |
| `ProjectFlowUITests` (XCTest) | `TaskTrackUITests` | Plan `TaskTrack-UI`; launches with `-ui-testing` (in-memory store). Save stays disabled until name and description are filled; creating a project with a milestone shows both in the detail |

Stories: [[01-Business/01-UserStories/US-0003 Manage projects|US-0003]], [[01-Business/01-UserStories/US-0006 Project management and milestones|US-0006]]. Back to [[02-Development/02-Features/_Index|Features]].
