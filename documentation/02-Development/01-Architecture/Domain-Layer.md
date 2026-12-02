---
title: "Domain layer"
aliases: []
type: architecture
status: active
created: 2026-12-01
updated: 2026-12-02
platform:
  - ios
  - watchos
layer:
  - domain
feature:
  - tasks
  - projects
  - pomodoro
tags:
  - type/architecture
  - layer/domain
related:
  - "[[02-Development/01-Architecture/Data-Layer]]"
  - "[[02-Development/01-Architecture/Dependency-Injection]]"
  - "[[02-Development/06-Guides/Add-a-Use-Case]]"
  - "[[02-Development/02-Features/Pomodoro]]"
  - "[[02-Development/05-ADR/ADR-0006 Pomodoro engine with persisted timestamps]]"
  - "[[02-Development/02-Features/Projects]]"
  - "[[02-Development/05-ADR/ADR-0008 Milestones as SwiftData relationship and computed project statistics]]"
---

# Domain layer

Location: `Packages/TaskTrackKit/Sources/Domain`. Pure Swift: no SwiftUI, no SwiftData.

| Folder | Content |
|--------|---------|
| `Entities` | Value types of tasks, projects, milestones, project statistics and the Pomodoro |
| `Errors` | `DomainError`, `PomodoroError` |
| `Repositories` | Storage contracts |
| `Ports` | Contracts for system services that the app implements: notifications, Live Activity, widget |
| `Services` | Pure rules shared by several use cases: `PomodoroEngine`, `ProjectValidation`, `ProjectStatisticsCalculator` |
| `UseCases/<Feature>` | One protocol and one `Default…` per file |

## Entities

### `TaskItem`

| Property | Type | Default | Notes |
|----------|------|---------|-------|
| `id` | `UUID` | `UUID()` | Immutable |
| `title` | `String` | — | Trimmed and validated by `SaveTaskUseCase` |
| `status` | `TaskStatus` | `.todo` | |
| `dueDate` | `Date` | `.now` | Sort key of task lists |
| `assignee` | `String?` | `Assignee.defaultName` | Single fixed user for now |
| `projectID` | `UUID` | — | Every task belongs to a project |
| `createdAt` | `Date` | `.now` | Immutable |
| `milestoneID` | `UUID?` | `nil` | Optional milestone of the same project; last `init` parameter |

### `Project`

| Property | Type | Notes |
|----------|------|-------|
| `id` | `UUID` | Immutable |
| `name` | `String` | Trimmed, 1–100 characters (`ProjectValidation`) |
| `details` | `String` | Description, default `""`. Trimmed, 1–1000 characters; may stay empty only for the Inbox. Projects stored before it existed read `""` until edited |
| `colorHex` | `String` | One of `ProjectColor.all` |
| `emoji` | `String` | One of `ProjectEmoji.all`, default `📁` |
| `isDefault` | `Bool` | `true` only for the Inbox |
| `createdAt` | `Date` | Immutable |
| `updatedAt` | `Date` | Defaults to `createdAt`; stamped by `SaveProjectUseCase` |
| `Project.inboxName` | `static let` | `"Inbox"` |

### `Milestone`

A meaningful outcome of a project, reached by its tasks. Deleting it keeps those tasks.

| Property | Type | Default | Notes |
|----------|------|---------|-------|
| `id` | `UUID` | `UUID()` | Immutable |
| `projectID` | `UUID` | — | Immutable |
| `name` | `String` | — | Trimmed, 1–100 characters |
| `details` | `String?` | `nil` | Trimmed, up to 1000 characters; empty is stored as `nil` |
| `status` | `MilestoneStatus` | `.pending` | Set by the user only |
| `dueDate` | `Date?` | `nil` | Past dates are accepted |
| `position` | `Int` | `0` | Zero-based order inside the project |
| `createdAt` | `Date` | `.now` | Immutable |
| `completedAt` | `Date?` | `nil` | Set on entering `.completed`, cleared on leaving it (`stampingCompletion(previous:now:)`) |

### Project statistics

Computed by `ProjectStatisticsCalculator`; nothing is persisted (see [[02-Development/05-ADR/ADR-0008 Milestones as SwiftData relationship and computed project statistics|ADR-0008]]).

| Type | Members |
|------|---------|
| `ProjectStatistics` | `focusedDuration`, `completedPomodoros`, `totalTasks`, `completedTasks`, `milestones: [MilestoneStatistics]` ordered by position, `focusedDurationByTask`; computed `totalMilestones`, `completedMilestones`, `taskProgress` (done / total), `milestoneProgress` (completed / not canceled) |
| `MilestoneStatistics` | `milestone`, `totalTasks`, `completedTasks`, `focusedDuration`; computed `progress` (done / total, independent of `status`) |

Every ratio is `0` when its denominator is `0`.

### Value catalogues

| Type | Values |
|------|--------|
| `MilestoneStatus` | `pending` (Pending, `circle.dashed`), `inProgress` (In progress, `circle.lefthalf.filled`), `completed` (Completed, `flag.checkered`), `canceled` (Canceled, `xmark.circle`) |
| `TaskStatus` | `backlog` (Backlog, `tray`), `todo` (To do, `circle`), `inProgress` (In progress, `circle.lefthalf.filled`), `review` (Review, `eye`), `done` (Done, `checkmark.circle.fill`) |
| `ProjectColor.all` | `#0A6CF2` Blue, `#34C759` Green, `#FF9500` Orange, `#FF2D55` Pink, `#AF52DE` Purple, `#5AC8FA` Teal |
| `ProjectEmoji.all` | 📁 💼 🏠 🛒 💡 🎯 📚 💪 ✈️ 🎨 💻 ❤️ |
| `Assignee.defaultName` | Single assignee |

## Errors

| Case | Message | Thrown by |
|------|---------|-----------|
| `DomainError.emptyName` | Name can't be empty. | `SaveTaskUseCase`, `SaveProjectUseCase`, `SaveMilestonesUseCase` |
| `DomainError.nameTooLong` | Name can't be longer than 100 characters. | `ProjectValidation` for projects and milestones |
| `DomainError.emptyDescription` | Description can't be empty. | `ProjectValidation` for projects other than the Inbox |
| `DomainError.descriptionTooLong` | Description can't be longer than 1000 characters. | `ProjectValidation` for projects and milestones |
| `DomainError.projectNotFound` | Project not found. | `SaveTaskUseCase`, `DeleteProjectUseCase`, `SaveMilestonesUseCase`, view models when an ID no longer exists |
| `DomainError.cannotDeleteDefaultProject` | Inbox can't be deleted. | `DeleteProjectUseCase` |
| `DomainError.milestoneNotFound` | Milestone not found. | Declared; no use case throws it yet |
| `DomainError.milestoneNotInProject` | The milestone belongs to another project. | `SaveTaskUseCase`, `SaveProjectUseCase`, `SaveMilestonesUseCase`, the SwiftData repositories |
| `PomodoroError.cycleAlreadyActive` | A Pomodoro cycle is already in progress. | `PomodoroEngine.start`, `StartPomodoroUseCase` |
| `PomodoroError.noActiveCycle` | There's no Pomodoro cycle in progress. | Pause, Resume, Stop while idle |
| `PomodoroError.notRunning` | The Pomodoro timer isn't running. | Pause while paused or at `0` |
| `PomodoroError.notPaused` | The Pomodoro timer isn't paused. | Resume while running |
| `PomodoroError.taskNotFound` | Task not found. | `StartPomodoroUseCase` |

## Repository contracts

| Protocol | Method | Contract |
|----------|--------|----------|
| `TaskRepository` | `fetchAll(projectID: UUID?) -> [TaskItem]` | `nil` returns every task |
| | `fetch(id:) -> TaskItem?` | |
| | `save(_:)` | Insert or update by `id` |
| | `delete(id:)` | |
| | `count(projectID:) -> Int` | |
| `ProjectRepository` | `fetchAll() -> [Project]` | |
| | `fetch(id:) -> Project?` | |
| | `fetchDefault() -> Project?` | The Inbox, if it exists |
| | `save(_:)` | Insert or update by `id`; milestones unchanged |
| | `save(_:milestones:)` | Upserts the project and exactly these milestones, deleting its stored milestones not in the list, in one write; nothing is written on failure |
| | `delete(id:)` | Deletes the project **and its tasks and milestones** |
| `MilestoneRepository` | `fetchAll(projectID:) -> [Milestone]` | Unordered |
| | `save(_: [Milestone])` | Upsert in one write; nothing is written on failure |
| | `delete(id:keeping:)` | Deletes the milestone and saves the remaining ones in the same write; its tasks keep no milestone |
| `PomodoroRepository` | `save(_: [PomodoroSession])` | Upsert by `(cycleID, segmentIndex)` in one write; a terminal record stays unchanged |
| | `fetchActive() -> PomodoroSession?` | Most recent `active` or `paused` session |
| | `fetchSessions(startedIn: DateInterval?) -> [PomodoroSession]` | `nil` returns every session |
| | `fetchSessions(projectID:taskIDs:) -> [PomodoroSession]` | Sessions recorded for the project or for any of the tasks, each once |

All methods are `async throws`.

## Use cases

Each use case is a protocol with `callAsFunction` and a `Default…` struct that receives repository protocols in `init`. One file per protocol, grouped by feature.

| Use case | Input | Output | Errors | Rule |
|----------|-------|--------|--------|------|
| `FetchTasksUseCase` | `projectID: UUID?` (or none) | `[TaskItem]` | Repository errors | Sorted by `dueDate` |
| `FetchTaskUseCase` | `id: UUID` | `TaskItem?` | Repository errors | |
| `SaveTaskUseCase` | `TaskItem` | — | `emptyName`, `projectNotFound`, `milestoneNotInProject` | Trims title; project must exist; the milestone, if any, must be one of the project's |
| `DeleteTaskUseCase` | `id: UUID` | — | Repository errors | |
| `FetchProjectsUseCase` | — | `[Project]` | Repository errors | Inbox first, then by name |
| `FetchProjectUseCase` | `id: UUID` | `Project?` | Repository errors | |
| `CountProjectTasksUseCase` | `projectID: UUID` | `Int` | Repository errors | |
| `SaveProjectUseCase` | `Project` | — | Name and description errors | Validates with `ProjectValidation`, stamps `updatedAt`; milestones unchanged |
| | `Project`, `milestones: [Milestone]` | — | Same, plus milestone name and description errors, `milestoneNotInProject` | Positions from list order, `completedAt` for completed ones; one write through `save(_:milestones:)` |
| `FetchMilestonesUseCase` | `projectID: UUID` | `[Milestone]` | Repository errors | Sorted by `position` |
| `SaveMilestonesUseCase` | `[Milestone]`, `projectID: UUID` | `[Milestone]` as stored | `projectNotFound`, `milestoneNotInProject`, name and description errors | Pass the full ordered list: positions renumbered from `0`, `completedAt` stamped or cleared, one write |
| `DeleteMilestoneUseCase` | `Milestone` | Remaining `[Milestone]` | Repository errors | Deletes and renumbers the rest in one write through `delete(id:keeping:)` |
| `FetchProjectStatisticsUseCase` | `projectID: UUID` | `ProjectStatistics` | Repository errors | Fetches tasks, milestones and `fetchSessions(projectID:taskIDs:)`, finds deleted task IDs, then calls `ProjectStatisticsCalculator` |
| `DeleteProjectUseCase` | `id: UUID` | — | `projectNotFound`, `cannotDeleteDefaultProject` | Cascades to tasks and milestones |
| `EnsureDefaultProjectUseCase` | — | `Project` (discardable) | Repository errors | Creates the Inbox once |
| `StartPomodoroUseCase` | `task: TaskItem` | `PomodoroStartResult` | `taskNotFound`, `cycleAlreadyActive` | Uses the stored task's project; asks for notification permission after saving |
| `PausePomodoroUseCase` | — | `PomodoroState` | `noActiveCycle`, `notRunning` | Freezes remaining and focused time |
| `ResumePomodoroUseCase` | — | `PomodoroState` | `noActiveCycle`, `notPaused` | New `expectedEndAt` from the frozen remaining time |
| `StopPomodoroUseCase` | — | `PomodoroState` | `noActiveCycle` | Focus with work becomes `interrupted`, otherwise `canceled` |
| `ReconcilePomodoroUseCase` | `observing: Bool` | `PomodoroState` | Repository errors | Closes every passed boundary; idempotent |
| `FetchFocusStatisticsUseCase` | `in: DateInterval?` | `FocusStatistics` | Repository errors | Focus only; completed, scheduled and interrupted apart |

## Project services

| Service | Contract |
|---------|----------|
| `ProjectValidation` | Trims spaces and newlines and counts with `String.count`. `nameLimit = 100`, `descriptionLimit = 1000`. `nameError(_:)`, `descriptionError(_:isRequired:)`, `validated(_: Project)` (description required unless `isDefault`), `validated(_: Milestone)` (description optional) |
| `ProjectStatisticsCalculator` | `statistics(projectID:tasks:milestones:sessions:deletedTaskIDs:)`. Applies the focus rule of `FocusStatistics.record(_:)` and counts each session once: for the task's current project and milestone if the task is in `tasks`, for the project only if the task is in `deletedTaskIDs` and `session.projectID` matches |

## Pomodoro

The Pomodoro entities, ports, `PomodoroEngine` and the shared `PomodoroWorkflow` are described in [[02-Development/02-Features/Pomodoro|Pomodoro]]. Every Pomodoro use case except `FetchFocusStatistics` reconciles, saves through `PomodoroRepository` and then updates the three ports; the policy behind it is [[02-Development/05-ADR/ADR-0006 Pomodoro engine with persisted timestamps|ADR-0006]].

| Port | Methods | Implemented in the app by |
|------|---------|---------------------------|
| `PomodoroNotificationScheduling` | `requestAuthorization() -> Bool`, `replacePending(with:)` | `UserNotificationsPomodoroScheduler` |
| `PomodoroLiveActivityControlling` | `show(_ snapshot:)`, `end()` | `ActivityKitPomodoroLiveActivityController` |
| `PomodoroWidgetPublishing` | `publish(_ snapshot:)` | `AppGroupPomodoroWidgetPublisher` |

```d2
direction: right
uc: Use cases {
  tasks: Tasks {
    ft: FetchTasks
    f1: FetchTask
    st: SaveTask
    dt: DeleteTask
  }
  projects: Projects {
    fp: FetchProjects
    f1p: FetchProject
    cp: CountProjectTasks
    sp: SaveProject
    dp: DeleteProject
    ed: EnsureDefaultProject
    fm: FetchMilestones
    sm: SaveMilestones
    dm: DeleteMilestone
    fs: FetchProjectStatistics
  }
}
tr: TaskRepository {shape: cylinder}
pr: ProjectRepository {shape: cylinder}
mr: MilestoneRepository {shape: cylinder}
pomr: PomodoroRepository {shape: cylinder}
calc: ProjectStatisticsCalculator {shape: hexagon}
uc.tasks.ft -> tr
uc.tasks.f1 -> tr
uc.tasks.st -> tr
uc.tasks.st -> pr: project exists?
uc.tasks.dt -> tr
uc.projects.cp -> tr
uc.projects.fp -> pr
uc.projects.f1p -> pr
uc.projects.sp -> pr
uc.projects.dp -> pr
uc.projects.ed -> pr
uc.tasks.st -> mr: milestone in project?
uc.projects.fm -> mr
uc.projects.sm -> mr
uc.projects.sm -> pr: project exists?
uc.projects.dm -> mr
uc.projects.fs -> tr
uc.projects.fs -> mr
uc.projects.fs -> pomr
uc.projects.fs -> calc
```

Tests: [[02-Development/03-Testing/Strategy|Testing strategy]]. Back to [[02-Development/01-Architecture/_Index|Architecture]].
