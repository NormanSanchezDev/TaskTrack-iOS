---
title: "Concurrency"
aliases: []
type: architecture
status: active
created: 2026-12-01
updated: 2026-12-01
platform:
  - ios
  - watchos
layer:
  - domain
  - data
  - presentation
feature: []
tags:
  - type/architecture
related:
  - "[[02-Development/01-Architecture/Overview]]"
---

# Concurrency

| Setting | Value | Where |
|---------|-------|-------|
| Language mode | Swift 6 (`SWIFT_VERSION = 6.0`) | All app and test targets |
| Default isolation | `MainActor` | App targets (`SWIFT_DEFAULT_ACTOR_ISOLATION`) and every package target (`.defaultIsolation(MainActor.self)`) |
| Approachable concurrency | `YES` | App targets |
| Upcoming features | `MemberImportVisibility`, `InferIsolatedConformances`, `NonisolatedNonsendingByDefault` | App targets |

## What runs where

| Code | Isolation | Reason |
|------|-----------|--------|
| Views, view models | MainActor | UI state |
| Use cases, repositories | MainActor | SwiftData `mainContext` is main-actor bound |
| `ProjectEmoji` | `nonisolated` | Used as a default value in the `@Model` declaration |
| Swift Testing tags | `nonisolated` | The `@Suite` macro reads them outside the main actor |
| App test suites | `@MainActor` | They create MainActor view models and fakes |

Async methods keep the UI responsive while SwiftData works, and leave room to move persistence to a `ModelActor` later without changing Domain contracts.

Back to [[02-Development/01-Architecture/_Index|Architecture]].
