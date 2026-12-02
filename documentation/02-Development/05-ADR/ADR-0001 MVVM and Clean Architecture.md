---
title: "ADR-0001 MVVM and Clean Architecture"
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
  - "[[02-Development/01-Architecture/Overview]]"
  - "[[02-Development/05-ADR/_Index]]"
---

# ADR-0001 MVVM and Clean Architecture

| Field | Value |
|-------|-------|
| Date | 2026-12-01 |
| Status | accepted |
| Change request | [[01-Business/04-ChangeRequest/CR-0001 MVVM Clean refactor\|CR-0001]] |

## Context

Domain, Data and DI lived in a `Shared/` folder compiled by both apps. Nothing stopped a view model from using SwiftData or Domain from importing SwiftUI, and view models depended on concrete use case structs, so they could not be tested with fakes.

## Decision

Six layers: Data, Domain, Presentation, Design System, Shared and Navigation, plus a composition root in `App/DI`. Views draw state; `@Observable` view models hold screen state and call use case protocols; use cases depend on repository protocols; Data implements them with SwiftData.

## Options considered

| Option | Pros | Cons |
|--------|------|------|
| MVVM + Clean (chosen) | Testable rules, clear dependencies, matches team experience | More files per feature |
| Plain MVVM, view models call repositories | Fewer files | Business rules duplicated in iOS and watchOS view models |
| The Composable Architecture | Strong conventions | Third-party dependency, steep learning curve |

## Consequences

| Consequence | Mitigation |
|-------------|------------|
| A new rule needs protocol + implementation + registration | [[02-Development/06-Guides/Add-a-Use-Case\|Add a use case]] guide |
| Rules are shared by both apps | Single `Domain` module |
| View models are testable with fakes | `TestSupport` |

Back to [[02-Development/05-ADR/_Index|ADR]].
