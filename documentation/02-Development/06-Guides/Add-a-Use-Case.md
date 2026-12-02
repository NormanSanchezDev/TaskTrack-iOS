---
title: "Add a use case"
aliases: []
type: guide
status: active
created: 2026-12-01
updated: 2026-12-01
platform:
  - ios
  - watchos
layer:
  - domain
  - composition
feature: []
tags:
  - type/guide
  - layer/domain
  - layer/composition
related:
  - "[[02-Development/01-Architecture/Dependency-Injection]]"
---

# Add a use case

Example: `ToggleTaskDoneUseCase`.

```d2
direction: right
p: "1. Protocol + Default (Domain)"
t: "2. Tests (DomainTests)"
c: "3. Register (AppContainer)"
f: "4. Inject (ViewModelFactory)"
v: "5. Use (ViewModel)"
p -> t -> c -> f -> v
```

| Step | File | Content |
|------|------|---------|
| 1 | `Packages/TaskTrackKit/Sources/Domain/UseCases/Tasks/ToggleTaskDoneUseCase.swift` | `public protocol ToggleTaskDoneUseCase { func callAsFunction(id: UUID) async throws }` |
| 1 | `…/DefaultToggleTaskDoneUseCase.swift` | `public struct DefaultToggleTaskDoneUseCase: ToggleTaskDoneUseCase` with `public init(repository: any TaskRepository)` |
| 2 | `Packages/TaskTrackKit/Tests/DomainTests/UseCases/Tasks/ToggleTaskDoneUseCaseTests.swift` | `@Suite("Toggle task done use case", .tags(.domain, .useCase, .tasks))` |
| 3 | `<Target>/App/DI/AppContainer.swift` | `private(set) lazy var toggleTaskDone: any ToggleTaskDoneUseCase = DefaultToggleTaskDoneUseCase(repository: taskRepository)` |
| 4 | `<Target>/App/DI/ViewModelFactory.swift` | Pass `container.toggleTaskDone` to the view model |
| 5 | View model | `private let toggleTaskDone: any ToggleTaskDoneUseCase` |
| 6 | Vault | Add the row to [[02-Development/01-Architecture/Domain-Layer\|Domain layer]] |

## Checklist

| Check | Command |
|-------|---------|
| Domain imports only Foundation | `rtk grep -rn "^import" Packages/TaskTrackKit/Sources/Domain` |
| Package tests pass | `rtk proxy swift test --package-path Packages/TaskTrackKit` |
| Both schemes build | See [[02-Development/06-Guides/Build-and-Run\|Build and run]] |

Back to [[02-Development/06-Guides/_Index|Guides]].
