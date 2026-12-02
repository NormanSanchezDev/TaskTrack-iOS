---
title: "Architecture overview"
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
  - data
  - shared
  - presentation
  - navigation
  - design-system
  - composition
feature: []
tags:
  - type/architecture
  - layer/domain
  - layer/data
  - layer/presentation
related:
  - "[[02-Development/01-Architecture/Module-Graph]]"
  - "[[02-Development/01-Architecture/Dependency-Injection]]"
  - "[[02-Development/05-ADR/ADR-0001 MVVM and Clean Architecture]]"
  - "[[02-Development/05-ADR/ADR-0007 Local-first Live Activity and widget]]"
---

# Architecture overview

## Layers

```d2
direction: down
app: App target (TaskTrack / TaskTrackWatch Watch App) {
  composition: App/DI {
    container: AppContainer
    factory: ViewModelFactory
  }
  navigation: Navigation {
    route: AppRoute
    router: AppRouter
    dest: RouteDestination
  }
  presentation: Presentation/Features {
    view: XxxView
    vm: XxxViewModel
  }
  ds: DesignSystem {
    theme: TTTheme
    comps: Components
  }
}
kit: Packages/TaskTrackKit {
  domain: Domain {
    entities: Entities
    usecases: UseCases
    repos: Repository protocols
  }
  data: Data {
    swiftdata: SwiftData repositories
    models: "@Model entities"
  }
  shared: Shared
}

app.presentation.view -> app.presentation.vm: observes
app.presentation.vm -> kit.domain.usecases: calls
kit.domain.usecases -> kit.domain.repos: depends on
kit.data.swiftdata -> kit.domain.repos: implements
app.composition.container -> kit.data.swiftdata: creates
app.composition.container -> kit.domain.usecases: creates
app.composition.factory -> app.presentation.vm: builds
app.navigation.dest -> app.composition.factory: asks for view models
app.presentation.view -> app.ds: reads tokens
app.ds -> kit.shared: uses
```

## Dependency rules

| Layer | Location | May import | Never imports |
|-------|----------|------------|---------------|
| Domain | `Packages/TaskTrackKit/Sources/Domain` | Foundation | SwiftUI, SwiftData, Data |
| Data | `Packages/TaskTrackKit/Sources/Data` | Domain, SwiftData, Foundation | SwiftUI, app code |
| Shared | `Packages/TaskTrackKit/Sources/Shared` | Foundation, SwiftUI (value extensions only) | Domain, Data |
| Presentation | `<Target>/Presentation/Features` | Domain, Shared, SwiftUI | Data, SwiftData |
| Navigation | `<Target>/Navigation` | Domain identifiers, SwiftUI | Data, SwiftData |
| Design System | `<Target>/DesignSystem` | SwiftUI, Shared | Domain, Data |
| Composition | `<Target>/App/DI` | Everything | — |
| Adapters | `TaskTrack/App/Adapters` | Domain, ActivityKit, UserNotifications, WidgetKit | Data, SwiftData |
| Widget bridge | `TaskTrack/App/WidgetBridge` (also member of `TaskTrackWidgets`) | Domain, ActivityKit, Foundation | Data, SwiftData |

The package enforces the first three rows: `Domain` has no dependencies, so `import SwiftData` inside it compiles only because SwiftData is a system framework. That is why reviews also check imports (see [[02-Development/06-Guides/Add-a-Use-Case|Add a use case]]). The app rows are enforced by review and by the fact that only `App/DI` files import `Data`.

## Responsibilities

| Piece | Responsibility | Rules |
|-------|----------------|-------|
| `XxxView` | Draws state and sends actions | No business logic, no repositories, reads Design System tokens |
| `XxxViewModel` | Screen state and actions | `@Observable final class`, `private(set) var` state, use cases injected in `init`, `async` load and save |
| Use case | One business rule | Protocol + `Default…` struct, `callAsFunction`, depends on repository protocols |
| Domain service | Pure rules shared by several use cases | `Domain/Services`, e.g. `PomodoroEngine`; no I/O, time passed in |
| Port | Contract for a system service | Protocol in `Domain/Ports`, implemented in `App/Adapters` |
| Repository protocol | Storage contract | Lives in Domain, async throwing methods |
| Repository implementation | SwiftData access | Lives in Data, maps with `Data/Mappers` |
| Entity | Domain data | `struct`, `Sendable`, no SwiftUI or SwiftData |
| `AppContainer` | Composition root | Only type that knows concrete repositories |
| `ViewModelFactory` | View model assembly | Receives the container, returns ready view models |

## Targets

| Target | Kind | Links |
|--------|------|-------|
| `TaskTrack` | iOS app, embeds `TaskTrackWidgets` | Domain, Data, Shared |
| `TaskTrackWidgets` | iOS widget extension (widget, Live Activity, Dynamic Island) | Domain |
| `TaskTrackWatch Watch App` | watchOS app | Domain, Data, Shared |
| `TaskTrackTests` | Swift Testing bundle | Domain, TestSupport |
| `TaskTrackWatch Watch AppTests` | Swift Testing bundle | Domain, TestSupport |
| `TaskTrackUITests`, `TaskTrackWatch Watch AppUITests` | UI tests | — |
| `TaskTrackKit` | Local Swift package | Products: Domain, Data, Shared, TestSupport |

Back to [[02-Development/01-Architecture/_Index|Architecture]].
