---
title: "Design System"
aliases: []
type: moc
status: active
created: 2026-12-01
updated: 2026-12-01
platform: []
layer: []
feature: []
tags:
  - type/moc
  - type/design-system
related: []
---

# Design System

Greyscale palette with a black primary, built for Liquid Glass, light and dark only. Tokens are read from `@Environment(\.ttThemeApp)`; the theme is injected at the root with `.ttThemed()`.

| Note | Tokens |
|------|--------|
| [[02-Development/04-DesignSystem/Colors\|Colors]] | `theme.colors.*`, `TTGrayScale` |
| [[02-Development/04-DesignSystem/Typography\|Typography]] | `theme.typography.*` |
| [[02-Development/04-DesignSystem/Spacing\|Spacing]] | `theme.spacing.*` |
| [[02-Development/04-DesignSystem/Shapes\|Shapes]] | `theme.shapes.*` |
| [[02-Development/04-DesignSystem/Glass\|Glass]] | `ttGlass(in:interactive:)` |
| [[02-Development/04-DesignSystem/Components\|Components]] | `CardView`, `TTProgressRing`, watchOS `TTButton`, `TTText` |

Layer rules: [[02-Development/01-Architecture/Design-System-Layer|Design System layer]]. Back to [[02-Development/_Index|Development]].
