---
title: "Module graph"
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
  - "[[02-Development/01-Architecture/Overview]]"
  - "[[02-Development/05-ADR/ADR-0002 Local Swift package for layers]]"
---

# Module graph

## Package `TaskTrackKit`

`Packages/TaskTrackKit/Package.swift` uses swift-tools-version 6.2 and supports iOS 27, watchOS 27 and macOS 27 (macOS lets `swift test` run without a simulator). Every target uses `.defaultIsolation(MainActor.self)`.

| Target | Kind | Depends on | Product |
|--------|------|------------|---------|
| `Domain` | library | — | `Domain` |
| `Data` | library | `Domain` | `Data` |
| `Shared` | library | — | `Shared` |
| `TestSupport` | library (path `Tests/TestSupport`) | `Domain` | `TestSupport` |
| `DomainTests` | test | `Domain`, `TestSupport` | — |
| `DataTests` | test | `Data`, `Domain`, `TestSupport` | — |

```d2
direction: up
Domain
Data -> Domain: import
Shared
TestSupport -> Domain: import
DomainTests -> Domain
DomainTests -> TestSupport
DataTests -> Data
DataTests -> TestSupport
TaskTrack: TaskTrack app {shape: hexagon}
Widgets: TaskTrackWidgets extension {shape: hexagon}
Watch: TaskTrackWatch Watch App {shape: hexagon}
AppTests: TaskTrackTests
WatchTests: TaskTrackWatch Watch AppTests
TaskTrack -> Domain
TaskTrack -> Data
TaskTrack -> Shared
Widgets -> Domain
TaskTrack -> Widgets: embeds
Watch -> Domain
Watch -> Data
Watch -> Shared
AppTests -> TestSupport
AppTests -> Domain
WatchTests -> TestSupport
WatchTests -> Domain
```

## How the project links the package

The project uses the Xcode 27 JSON format (`TaskTrack.xcodeproj/project.xcproj`). The package is declared once and each target lists the products it links.

| Key | Location | Value |
|-----|----------|-------|
| `packages` | Top level | `{ "kind": "local", "path": "Packages/TaskTrackKit" }` |
| `package-product-members` | Each target, after `product-type` | `{ "package": "TaskTrackKit", "product-name": "Domain", "build-phase": { "build-phase": "frameworks" } }` |

## Public surface

| Module | Public | Internal |
|--------|--------|----------|
| Domain | Entities, `DomainError`, `PomodoroError`, repository protocols, ports, `PomodoroEngine`, use case protocols and `Default…` implementations | `PomodoroWorkflow`, `PomodoroSideEffects` |
| Data | `PersistenceController`, `SwiftDataTaskRepository`, `SwiftDataProjectRepository`, `SwiftDataPomodoroRepository`, `SampleData` | `@Model` entities, mappers |
| Shared | `Color(hex:)` | — |
| TestSupport | Tags, `FakeTaskRepository`, `FakeProjectRepository`, `FakePomodoroRepository`, Pomodoro port fakes, `FakeClock`, `PomodoroFixture` | — |

With `MemberImportVisibility` enabled, every file must import the module that defines a member it uses (for example `import Domain` to read `project.name`).

Back to [[02-Development/01-Architecture/_Index|Architecture]].
