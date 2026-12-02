---
title: "Design System layer"
aliases: []
type: architecture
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
  - type/architecture
  - layer/design-system
related:
  - "[[02-Development/04-DesignSystem/_Index]]"
---

# Design System layer

Location: `<Target>/DesignSystem`. Each app has its own Design System because the iOS and watchOS type scales and surfaces differ.

| Folder | Content |
|--------|---------|
| `Foundation` | Token structs: `TTColors`, `TTGrayScale`, `TTTypography`, `TTSpacing`, `TTShapes`, glass modifier |
| `Theme` | `TTTheme` (light and dark), `Theme+Environment` (`\.ttThemeApp`, `.ttThemed()`) |
| `Components/<Name>` | Reusable views with `TT` prefix or `…View` suffix and their `#Preview` |

```d2
direction: down
root: "App root: .ttThemed()"
env: "EnvironmentValues.ttThemeApp" {shape: cylinder}
theme: TTTheme {
  colors
  typography
  spacing
  shapes
}
view: Feature view
root -> env: injects theme for colour scheme
env -> view: "@Environment(\\.ttThemeApp)"
view -> theme: reads tokens
```

| Rule | Detail |
|------|--------|
| Read tokens from the environment | `@Environment(\.ttThemeApp) private var theme` |
| No literals in feature views | No `.black`, `Color(red:)`, hex strings, `.system(size:)`, magic paddings or radii |
| Missing token | Add it in `Foundation` and in both light and dark `TTTheme` |
| New component | `DesignSystem/Components/<Name>/`, one type per file, `#Preview` in light and dark |

Token values: [[02-Development/04-DesignSystem/_Index|Design System]]. Back to [[02-Development/01-Architecture/_Index|Architecture]].
