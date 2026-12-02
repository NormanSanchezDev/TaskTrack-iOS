---
title: "Dependency injection"
aliases: []
type: architecture
status: active
created: 2026-12-01
updated: 2026-12-02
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
  - "[[02-Development/02-Features/Pomodoro]]"
  - "[[02-Development/02-Features/Projects]]"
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
  mr: SwiftDataMilestoneRepository
  pomr: SwiftDataPomodoroRepository
  ports: "Pomodoro ports (notifications, Live Activity, widget)"
  uc: "lazy any XxxUseCase (19 on iOS)"
}
factory: ViewModelFactory
vm: View models
app -> container: "AppContainer.live()"
app -> factory: "ViewModelFactory(container:)"
container.mc -> container.tr: mainContext
container.mc -> container.pr: mainContext
container.mc -> container.mr: mainContext
container.mc -> container.pomr: mainContext
container.tr -> container.uc
container.pr -> container.uc
container.mr -> container.uc
container.pomr -> container.uc
container.ports -> container.uc
factory -> container.uc: reads
factory -> vm: init(useCases…)
```

## `AppContainer`

| Member | Kind | Detail |
|--------|------|--------|
| `init(taskRepository:projectRepository:milestoneRepository:pomodoroRepository:notifications:liveActivity:widget:now:)` | init | Any repository implementation; used with fakes in tests. The four repositories are required; the three ports default to the `NoOp…` adapters and `now` to `Date.init` |
| `init(modelContainer:notifications:liveActivity:widget:)` | init | Builds the four SwiftData repositories on `mainContext` and **retains** the container; ports default to `NoOp…` |
| `live()` | static, throws | On-disk store with `UserNotificationsPomodoroScheduler`, `ActivityKitPomodoroLiveActivityController` and `AppGroupPomodoroWidgetPublisher` |
| `inMemory()` | static, throws | Empty memory store, `NoOp…` ports |
| `preview()` | static | Memory store seeded with `SampleData`, `NoOp…` ports |
| `now` | `let () -> Date` | Clock shared by the Pomodoro use cases and `PomodoroViewModel` |
| `fetchTasks`, `fetchTask`, `saveTask`, `deleteTask` | `private(set) lazy var` | Task use cases |
| `fetchProjects`, `fetchProject`, `countProjectTasks`, `saveProject`, `deleteProject`, `ensureDefaultProject` | `private(set) lazy var` | Project use cases; `saveProject` receives `now` |
| `fetchMilestones`, `saveMilestones`, `deleteMilestone`, `fetchProjectStatistics` | `private(set) lazy var` | Milestone and statistics use cases; `saveTask` also receives the milestone repository, `saveMilestones` receives `now`, `fetchProjectStatistics` reads tasks, milestones and Pomodoro sessions |
| `startPomodoro`, `pausePomodoro`, `resumePomodoro`, `stopPomodoro`, `reconcilePomodoro` | `private(set) lazy var` | Pomodoro use cases; they receive the ports, the task and project repositories and `now`. `fetchFocusStatistics` (`DefaultFetchFocusStatisticsUseCase`) feeds today's focus in `PomodoroViewModel` |

The watchOS `AppContainer` has no Pomodoro: `init(taskRepository:projectRepository:milestoneRepository:)` or `init(modelContainer:)`, and ten use cases (tasks and projects). It builds `SwiftDataMilestoneRepository` only because `SaveTaskUseCase` needs it.

## Pomodoro adapters

The Domain ports are implemented in `TaskTrack/App/Adapters`, so ActivityKit, UserNotifications and WidgetKit stay out of the package. Only `AppContainer` chooses which implementation runs.

| Port | `live()` | Previews and tests |
|------|----------|--------------------|
| `PomodoroNotificationScheduling` | `UserNotificationsPomodoroScheduler` | `NoOpPomodoroNotificationScheduler` (reports not authorized) or `FakePomodoroNotificationScheduler` |
| `PomodoroLiveActivityControlling` | `ActivityKitPomodoroLiveActivityController` | `NoOpPomodoroLiveActivityController` or `FakePomodoroLiveActivityController` |
| `PomodoroWidgetPublishing` | `AppGroupPomodoroWidgetPublisher` | `NoOpPomodoroWidgetPublisher` or `FakePomodoroWidgetPublisher` |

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
| 2 | `UNUserNotificationCenter.current().delegate = PomodoroNotificationPresenter()` in `TaskTrackApp.init` | — |
| 3 | `ContentView(factory: ViewModelFactory(container:))`, which keeps one `PomodoroViewModel` | — |
| 4 | `.task { await factory.ensureDefaultProject() }` | Inbox exists before the first screen loads data |
| 5 | `.task(id: scenePhase)` calls `pomodoro.reconcile()` and `trackTime()` while `.active` | Errors show through `errorMessage` in the Pomodoro screen |

Back to [[02-Development/01-Architecture/_Index|Architecture]].
