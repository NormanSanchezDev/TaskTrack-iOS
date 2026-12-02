---
title: "ADR-0003 Manual dependency injection"
aliases: []
type: adr
status: accepted
created: 2026-12-01
updated: 2026-12-01
platform:
  - ios
  - watchos
layer: []
feature: []
tags:
  - type/adr
  - status/accepted
related:
  - "[[02-Development/01-Architecture/Dependency-Injection]]"
  - "[[02-Development/05-ADR/_Index]]"
---

# ADR-0003 Manual dependency injection

| Field | Value |
|-------|-------|
| Date | 2026-12-01 |
| Status | accepted |

## Context

`ViewModelFactory` created each use case inline, duplicated between iOS and watchOS, and view models received concrete structs.

## Decision

One `AppContainer` per app as the composition root. It owns the `ModelContainer`, the SwiftData repositories and every use case as a `private(set) lazy var` typed `any XxxUseCase`. `ViewModelFactory` receives the container and only assembles view models. `RouteDestination` receives the factory through its initializer instead of `EnvironmentValues`.

## Options considered

| Option | Pros | Cons |
|--------|------|------|
| Hand-written container (chosen) | No dependency, compile-time checked, simple | Manual registration |
| Swinject / Factory / Needle | Less boilerplate at scale | Third-party dependency, runtime resolution |
| `@Entry` factory in the environment | No init parameters | Default value must be built at static-init time on the main actor |

## Consequences

| Consequence | Detail |
|-------------|--------|
| Tests build `AppContainer(taskRepository:projectRepository:)` with fakes | Real factory wiring under test |
| The container must retain the `ModelContainer` | [[01-Business/03-InternalBugs/IB-0003 ModelContainer released at launch\|IB-0003]] |

Back to [[02-Development/05-ADR/_Index|ADR]].
