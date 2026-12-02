---
title: "Shared layer"
aliases: []
type: architecture
status: active
created: 2026-12-01
updated: 2026-12-01
platform:
  - ios
  - watchos
layer:
  - shared
feature: []
tags:
  - type/architecture
  - layer/shared
related:
  - "[[02-Development/01-Architecture/Overview]]"
---

# Shared layer

Location: `Packages/TaskTrackKit/Sources/Shared`. Cross-cutting helpers with no business logic and no dependency on Domain or Data.

| File | API | Used by |
|------|-----|---------|
| `Extensions/Color+Hex.swift` | `public extension Color { init(hex: String) }` | Project rows and forms on iOS and watchOS, to draw `Project.colorHex` |

## What belongs here

| Belongs in Shared | Belongs elsewhere |
|-------------------|-------------------|
| Value extensions (`Color`, `Date` formatting helpers) | Anything that knows `TaskItem` or `Project` → Domain or Presentation |
| Pure utilities used by both apps | Design tokens → Design System |
| | SwiftData helpers → Data |

Back to [[02-Development/01-Architecture/_Index|Architecture]].
