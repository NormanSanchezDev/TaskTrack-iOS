---
title: "Navigation layer"
aliases: []
type: architecture
status: active
created: 2026-12-01
updated: 2026-12-02
platform:
  - ios
  - watchos
layer:
  - navigation
feature: []
tags:
  - type/architecture
  - layer/navigation
related:
  - "[[02-Development/01-Architecture/Presentation-Layer]]"
  - "[[02-Development/01-Architecture/Dependency-Injection]]"
---

# Navigation layer

Location: `<Target>/Navigation`. Type-safe navigation with `NavigationStack` and a value-based path.

| Type | Kind | Responsibility |
|------|------|----------------|
| `AppRoute` | `enum`, `Hashable` | Every destination and its parameters |
| `AppRouter` | `@Observable final class` | Owns `path`; `push(_:)`, `pop()`, `popToRoot()` |
| `RouteDestination` | `View` | Maps an `AppRoute` to its screen, asking `ViewModelFactory` for the view model |

## Routes

| Route | Parameters | iOS screen | watchOS screen |
|-------|------------|------------|----------------|
| `.taskList` | — | `TaskListView` | `TaskListView` |
| `.taskForm` | `taskID: UUID?`, `projectID: UUID?` | `TaskFormView` | `TaskFormView` |
| `.projectList` | — | `ProjectListView` | `ProjectListView` |
| `.projectDetail` | `projectID: UUID` | `ProjectDetailView` | `ProjectDetailView` |
| `.projectForm` | `projectID: UUID?` | `ProjectFormView` | `ProjectFormView` |
| `.pomodoro` | — | `PomodoroView` (shared view model) | `ComingSoonView` |
| `.settings` | — | `ComingSoonView` | `ComingSoonView` |

```d2
direction: right
content: ContentView {
  stack: NavigationStack(path: router.path)
}
router: AppRouter {shape: queue}
dest: RouteDestination
factory: ViewModelFactory
screen: Feature view
content.stack -> dest: navigationDestination(for: AppRoute)
dest -> factory: makeXxxViewModel
dest -> screen: view(viewModel:)
screen -> router: "push(.route) via @Environment(AppRouter.self)"
router -> content.stack: path changes
```

## Decisions

| Decision | Reason |
|----------|--------|
| `RouteDestination` receives `ViewModelFactory` in its initializer | Keeps the factory out of `EnvironmentValues`, whose default value would need a `MainActor` container at static-initialisation time |
| iOS keeps one `PomodoroViewModel` in `ContentView` | The timer keeps running while the user navigates away; `ContentView` also reconciles it each time the scene becomes active |
| `tasktrack://pomodoro` opens the Pomodoro screen | `ContentView.onOpenURL` checks `PomodoroDeepLink`, pops to root and pushes `.pomodoro` unless it is already on top; used by the widget and the Live Activity |
| Router injected with `.environment(router)` | Any screen can push without passing closures down |

Back to [[02-Development/01-Architecture/_Index|Architecture]].
