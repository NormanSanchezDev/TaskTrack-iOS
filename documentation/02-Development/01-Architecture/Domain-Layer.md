---
title: "Domain layer"
aliases: []
type: architecture
status: active
created: 2026-12-01
updated: 2026-12-01
platform:
  - ios
  - watchos
layer:
  - domain
feature:
  - tasks
  - projects
tags:
  - type/architecture
  - layer/domain
related:
  - "[[02-Development/01-Architecture/Data-Layer]]"
  - "[[02-Development/01-Architecture/Dependency-Injection]]"
  - "[[02-Development/06-Guides/Add-a-Use-Case]]"
---

# Domain layer

Location: `Packages/TaskTrackKit/Sources/Domain`. Pure Swift: no SwiftUI, no SwiftData.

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

### `Project`

| Property | Type | Notes |
|----------|------|-------|
| `id` | `UUID` | Immutable |
| `name` | `String` | Trimmed and validated by `SaveProjectUseCase` |
| `colorHex` | `String` | One of `ProjectColor.all` |
| `emoji` | `String` | One of `ProjectEmoji.all`, default `📁` |
| `isDefault` | `Bool` | `true` only for the Inbox |
| `createdAt` | `Date` | Immutable |
| `Project.inboxName` | `static let` | `"Inbox"` |

### Value catalogues

| Type | Values |
|------|--------|
| `TaskStatus` | `backlog` (Backlog, `tray`), `todo` (To do, `circle`), `inProgress` (In progress, `circle.lefthalf.filled`), `review` (Review, `eye`), `done` (Done, `checkmark.circle.fill`) |
| `ProjectColor.all` | `#0A6CF2` Blue, `#34C759` Green, `#FF9500` Orange, `#FF2D55` Pink, `#AF52DE` Purple, `#5AC8FA` Teal |
| `ProjectEmoji.all` | 📁 💼 🏠 🛒 💡 🎯 📚 💪 ✈️ 🎨 💻 ❤️ |
| `Assignee.defaultName` | Single assignee |

## Errors

| Case | Message | Thrown by |
|------|---------|-----------|
| `DomainError.emptyName` | Name can't be empty. | `SaveTaskUseCase`, `SaveProjectUseCase` |
| `DomainError.projectNotFound` | Project not found. | `SaveTaskUseCase`, `DeleteProjectUseCase`, view models when an ID no longer exists |
| `DomainError.cannotDeleteDefaultProject` | Inbox can't be deleted. | `DeleteProjectUseCase` |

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
| | `save(_:)` | Insert or update by `id` |
| | `delete(id:)` | Deletes the project **and its tasks** |

All methods are `async throws`.

## Use cases

Each use case is a protocol with `callAsFunction` and a `Default…` struct that receives repository protocols in `init`. One file per protocol, grouped by feature.

| Use case | Input | Output | Errors | Rule |
|----------|-------|--------|--------|------|
| `FetchTasksUseCase` | `projectID: UUID?` (or none) | `[TaskItem]` | Repository errors | Sorted by `dueDate` |
| `FetchTaskUseCase` | `id: UUID` | `TaskItem?` | Repository errors | |
| `SaveTaskUseCase` | `TaskItem` | — | `emptyName`, `projectNotFound` | Trims title; project must exist |
| `DeleteTaskUseCase` | `id: UUID` | — | Repository errors | |
| `FetchProjectsUseCase` | — | `[Project]` | Repository errors | Inbox first, then by name |
| `FetchProjectUseCase` | `id: UUID` | `Project?` | Repository errors | |
| `CountProjectTasksUseCase` | `projectID: UUID` | `Int` | Repository errors | |
| `SaveProjectUseCase` | `Project` | — | `emptyName` | Trims name |
| `DeleteProjectUseCase` | `id: UUID` | — | `projectNotFound`, `cannotDeleteDefaultProject` | Cascades to tasks |
| `EnsureDefaultProjectUseCase` | — | `Project` (discardable) | Repository errors | Creates the Inbox once |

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
  }
}
tr: TaskRepository {shape: cylinder}
pr: ProjectRepository {shape: cylinder}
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
```

Tests: [[02-Development/03-Testing/Strategy|Testing strategy]]. Back to [[02-Development/01-Architecture/_Index|Architecture]].
