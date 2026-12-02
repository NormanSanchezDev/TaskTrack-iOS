---
title: "Dependency injection"
aliases: []
type: architecture
status: active
created: 2026-12-01
updated: 2026-12-01
platform:
  - ios
  - watchos
layer:
  - composition
feature: []
tags:
  - type/architecture
  - layer/composition
related:
  - "[[02-Development/05-ADR/ADR-0003 Manual dependency injection]]"
  - "[[02-Development/06-Guides/Add-a-Use-Case]]"
  - "[[02-Development/01-Architecture/Navigation-Layer]]"
---

# Dependency injection

TaskTrack uses a hand-written container per app, without third-party libraries (see [[02-Development/05-ADR/ADR-0003 Manual dependency injection|ADR-0003]]).

## Object graph

```d2
direction: right
app: "@main App"
container: AppContainer {
  mc: ModelContainer
  tr: SwiftDataTaskRepository
  pr: SwiftDataProjectRepository
  uc: "lazy any XxxUseCase (10)"
}
factory: ViewModelFactory
vm: View models
app -> container: "AppContainer.live()"
app -> factory: "ViewModelFactory(container:)"
container.mc -> container.tr: mainContext
container.mc -> container.pr: mainContext
container.tr -> container.uc
container.pr -> container.uc
factory -> container.uc: reads
factory -> vm: init(useCases…)
```

## `AppContainer`

| Member | Kind | Detail |
|--------|------|--------|
| `init(taskRepository:projectRepository:)` | init | Any repository implementation; used with fakes in tests |
| `init(modelContainer:)` | init | Builds SwiftData repositories on `mainContext` and **retains** the container |
| `live()` | static, throws | On-disk store |
| `inMemory()` | static, throws | Empty memory store |
| `preview()` | static | Memory store seeded with `SampleData` |
| `fetchTasks`, `fetchTask`, `saveTask`, `deleteTask` | `private(set) lazy var` | Task use cases |
| `fetchProjects`, `fetchProject`, `countProjectTasks`, `saveProject`, `deleteProject`, `ensureDefaultProject` | `private(set) lazy var` | Project use cases |

## `ViewModelFactory`

| Method | iOS | watchOS |
|--------|-----|---------|
| `ensureDefaultProject()` | Yes | Yes |
| `makeHomeViewModel(navigate:)` | Yes | — |
| `makePomodoroViewModel()` | Yes | — |
| `makeTaskListViewModel()` | Yes | Yes |
| `makeTaskFormViewModel(taskID:projectID:)` | Yes | Yes |
| `makeProjectListViewModel()` | Yes | Yes |
| `makeProjectDetailViewModel(projectID:)` | Yes | Yes |
| `makeProjectFormViewModel(projectID:)` | Yes | Yes |
| `preview()` | static | static |

## Startup

| Step | Code | Failure handling |
|------|------|------------------|
| 1 | `Result { try AppContainer.live() }` in the `App` struct | `StartupErrorView` shows the error instead of crashing |
| 2 | `ContentView(factory: ViewModelFactory(container:))` | — |
| 3 | `.task { await factory.ensureDefaultProject() }` | Inbox exists before the first screen loads data |

Back to [[02-Development/01-Architecture/_Index|Architecture]].
