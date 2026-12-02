---
title: "ADR-0002 Local Swift package for layers"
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
  - "[[02-Development/01-Architecture/Module-Graph]]"
  - "[[02-Development/05-ADR/_Index]]"
---

# ADR-0002 Local Swift package for layers

| Field | Value |
|-------|-------|
| Date | 2026-12-01 |
| Status | accepted |

## Context

Layer rules written in `CLAUDE.md` were conventions only. Both apps needed the same Domain and Data code.

## Decision

Create `Packages/TaskTrackKit` with library products `Domain`, `Data`, `Shared` and `TestSupport`, and test targets `DomainTests` and `DataTests`. Move files with `git mv` to keep history. Make the types used by the apps `public`. Use `.defaultIsolation(MainActor.self)` to keep the current isolation.

## Options considered

| Option | Pros | Cons |
|--------|------|------|
| Local package (chosen) | Module boundaries enforced by the compiler, `swift test` without simulator | Needs `public`, project-file linking |
| Folders in the app targets | No access control work | No enforcement |
| Xcode framework targets | Enforcement | Heavier project file, no `swift test` |

## Consequences

| Consequence | Detail |
|-------------|--------|
| Domain can't import Data, and no package module can import app code | Module dependencies in `Package.swift`; system frameworks such as SwiftUI are still checked in review |
| `MemberImportVisibility` requires `import Domain` in every file that uses Domain members | Fixed in all view files |
| Package test targets are not available in Xcode test plans | Run with `swift test` (see [[02-Development/03-Testing/Test-Plans\|Test plans]]) |

Back to [[02-Development/05-ADR/_Index|ADR]].
