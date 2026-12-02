---
title: "CR-0001 MVVM Clean refactor"
aliases: []
type: change-request
status: done
created: 2026-12-01
updated: 2026-12-01
platform:
  - ios
  - watchos
layer: []
feature: []
tags:
  - type/change-request
  - status/done
  - priority/high
related:
  - "[[02-Development/01-Architecture/Overview]]"
---

# CR-0001 MVVM Clean refactor

| Field | Value |
|-------|-------|
| Requested | 2026-12-01 |
| Status | done |
| Platforms | iOS, watchOS |

## Request

Use dependency injection for use cases and repositories; apply MVVM + Clean with Data, Domain, Presentation, Design System, Shared and Navigation layers; follow Apple's Swift Testing guidance with test plans, tags and naming; apply the `swiftui-pro` and `swiftui-patterns` reviews; document the project in this vault with templates, tables and D2 diagrams.

## Scope

| Area | Change | Decision |
|------|--------|----------|
| Layers | `Shared/` replaced by package `TaskTrackKit` (Domain, Data, Shared) | [[02-Development/05-ADR/ADR-0001 MVVM and Clean Architecture\|ADR-0001]], [[02-Development/05-ADR/ADR-0002 Local Swift package for layers\|ADR-0002]] |
| DI | `AppContainer` + `ViewModelFactory`, use case protocols | [[02-Development/05-ADR/ADR-0003 Manual dependency injection\|ADR-0003]] |
| Navigation | `Navigation/` layer with `RouteDestination` | [[02-Development/01-Architecture/Navigation-Layer\|Navigation layer]] |
| SwiftUI | Stable IDs in Home, top-aligned grid, one type per file, unused `ContainerView` removed | — |
| Swift | Swift 6 language mode | [[02-Development/01-Architecture/Concurrency\|Concurrency]] |
| Tests | Tags, names, five test plans, package tests | [[02-Development/05-ADR/ADR-0005 Swift Testing with tags and test plans\|ADR-0005]] |
| Docs | This vault | [[00-Meta/Conventions\|Conventions]] |

## Impact

| Item | Before | After |
|------|--------|-------|
| Use cases | Concrete structs | Protocol + `Default…` |
| Tests | 1 Watch suite, no tags | 34 tests, tagged, in package and apps |
| Layer enforcement | Convention | Module boundaries |

## Defects found

[[01-Business/03-InternalBugs/IB-0003 ModelContainer released at launch|IB-0003]].

Back to [[01-Business/04-ChangeRequest/_Index|Change requests]].
