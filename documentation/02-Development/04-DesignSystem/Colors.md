---
title: "Colors"
aliases: []
type: design-system
status: active
created: 2026-12-01
updated: 2026-12-01
platform:
  - ios
  - watchos
layer:
  - design-system
feature: []
tags:
  - type/design-system
  - layer/design-system
related: []
---

# Colors

Source: `TaskTrack/DesignSystem/Foundation/TTColors.swift`, `TTGrayScale.swift`.

## Grey scale

| Token | White value |
|-------|-------------|
| `white` | 1.00 |
| `gray50` | 0.97 |
| `gray100` | 0.94 |
| `gray200` | 0.88 |
| `gray300` | 0.78 |
| `gray400` | 0.62 |
| `gray500` | 0.45 |
| `gray600` | 0.34 |
| `gray700` | 0.22 |
| `gray800` | 0.14 |
| `gray900` | 0.08 |
| `black` | 0.00 |

## Semantic colours

| Token | Light | Dark | Use |
|-------|-------|------|-----|
| `primary` | black | white | Main actions, icons |
| `onPrimary` | white | black | Content on primary |
| `secondary` | gray500 | gray400 | Secondary actions |
| `onSecondary` | white | black | Content on secondary |
| `background` | gray50 | black | Screen background |
| `surface` | white | gray900 | Cards without glass |
| `surfaceElevated` | gray100 | gray800 | Raised surfaces |
| `textPrimary` | gray900 | gray50 | Titles, body |
| `textSecondary` | gray500 | gray400 | Supporting text |
| `textTertiary` | gray400 | gray600 | Hints |
| `border` | black 8% | white 10% | Hairlines |
| `divider` | black 6% | white 8% | Separators |
| `glassTint` | white 12% | black 12% | Liquid Glass tint |
| `shadow` | black 8% | black 40% | Shadows |

Project colours (`ProjectColor.all`) are user data, not tokens; they are drawn with `Color(hex:)` from Shared.

Back to [[02-Development/04-DesignSystem/_Index|Design System]].
