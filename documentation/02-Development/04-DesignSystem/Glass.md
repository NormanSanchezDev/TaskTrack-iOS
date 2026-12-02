---
title: "Glass"
aliases: []
type: design-system
status: active
created: 2026-12-01
updated: 2026-12-01
platform:
  - ios
layer:
  - design-system
feature: []
tags:
  - type/design-system
  - layer/design-system
  - platform/ios
related: []
---

# Glass

Source: `TaskTrack/DesignSystem/Foundation/Glass.swift`.

| API | Parameters | Effect |
|-----|------------|--------|
| `ttGlass(in:interactive:)` | `shape: some Shape`, `interactive: Bool = false` | `glassEffect(.regular.tint(theme.colors.glassTint).interactive(interactive), in: shape)` |

| Rule | Reason |
|------|--------|
| Use `interactive: true` only on tappable surfaces | The glass reacts to touches |
| Pass a theme shape (`theme.shapes.large`) | Same radius as the rest of the UI |
| Put something behind glass in previews | Refraction is invisible on a flat background (`CardPreviewScreen` draws shapes behind) |

```d2
direction: right
content: View content
glass: "glassEffect(.regular)"
tint: "theme.colors.glassTint" {shape: oval}
clip: "theme.shapes.large" {shape: oval}
content -> glass
tint -> glass
clip -> glass
```

Back to [[02-Development/04-DesignSystem/_Index|Design System]].
