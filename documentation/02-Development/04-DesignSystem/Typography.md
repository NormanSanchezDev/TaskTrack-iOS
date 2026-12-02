---
title: "Typography"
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

# Typography

Source: `TaskTrack/DesignSystem/Foundation/Typography.swift`. Every style is a system text style, so Dynamic Type scales it.

| Token | Definition | Use |
|-------|------------|-----|
| `largeTitle` | `.largeTitle`, bold | Hero numbers |
| `title` | `.title`, semibold | Screen titles inside content |
| `title2` | `.title2`, semibold | Section titles |
| `headline` | `.headline`, semibold | Card titles |
| `body` | `.body` | Body text |
| `bodyEmphasized` | `.body`, medium | Emphasis in rows |
| `callout` | `.callout` | Secondary blocks |
| `subheadline` | `.subheadline` | Card body |
| `footnote` | `.footnote` | Metadata |
| `caption` | `.caption`, medium | Badges |
| `monospacedNumber` | `.body`, rounded, medium, monospaced digits | Timers, counters |

watchOS uses its own `TTTypography` and `TTTextStyle` in `TaskTrackWatch Watch App/DesignSystem/Theme`.

Back to [[02-Development/04-DesignSystem/_Index|Design System]].
