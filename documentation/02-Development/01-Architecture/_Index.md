---
title: "Architecture"
aliases: []
type: moc
status: active
created: 2026-12-01
updated: 2026-12-02
platform: []
layer: []
feature: []
tags:
  - type/moc
  - type/architecture
related: []
---

# Architecture

TaskTrack follows **MVVM + Clean Architecture** with six layers. Domain, Data and Shared are modules of the local package `Packages/TaskTrackKit`, so the compiler rejects forbidden imports. Presentation, Navigation and the Design System live in each app target.

| Note | Question it answers |
|------|---------------------|
| [[02-Development/01-Architecture/Overview\|Overview]] | What are the layers and how do they depend on each other? |
| [[02-Development/01-Architecture/Module-Graph\|Module graph]] | Which Swift module imports which, and how are products linked? |
| [[02-Development/01-Architecture/Domain-Layer\|Domain layer]] | Entities, errors, repository contracts and use cases |
| [[02-Development/01-Architecture/Data-Layer\|Data layer]] | SwiftData models, mappers, repositories, sample data |
| [[02-Development/01-Architecture/Shared-Layer\|Shared layer]] | Cross-cutting extensions without business logic |
| [[02-Development/01-Architecture/Presentation-Layer\|Presentation layer]] | Views, view models, screen state, errors |
| [[02-Development/01-Architecture/Navigation-Layer\|Navigation layer]] | Routes, router, destination mapping |
| [[02-Development/01-Architecture/Design-System-Layer\|Design System layer]] | Theme injection and tokens as a layer |
| [[02-Development/01-Architecture/Dependency-Injection\|Dependency injection]] | `AppContainer`, `ViewModelFactory`, how to wire a use case |
| [[02-Development/01-Architecture/Concurrency\|Concurrency]] | Isolation, Swift 6 mode, what runs where |
| [[02-Development/01-Architecture/Data-Flow\|Data flow]] | A user action from tap to disk and back |

Related decisions: [[02-Development/05-ADR/ADR-0001 MVVM and Clean Architecture|ADR-0001]], [[02-Development/05-ADR/ADR-0002 Local Swift package for layers|ADR-0002]], [[02-Development/05-ADR/ADR-0003 Manual dependency injection|ADR-0003]], [[02-Development/05-ADR/ADR-0006 Pomodoro engine with persisted timestamps|ADR-0006]], [[02-Development/05-ADR/ADR-0007 Local-first Live Activity and widget|ADR-0007]].

Back to [[02-Development/_Index|Development]].
