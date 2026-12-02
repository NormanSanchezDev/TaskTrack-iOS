---
title: "Components"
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

# Components

| Component | Platform | Location | API |
|-----------|----------|----------|-----|
| `CardView` | iOS | `DesignSystem/Components/Card/CardView.swift` | `init(model: CardModel)`; glass surface, interactive |
| `CardModel` | iOS | `DesignSystem/Components/Card/CardModel.swift` | `Identifiable`; `id`, `title`, `body`, `leadingIcon`, `action` |
| `TTProgressRing` | iOS | `DesignSystem/Components/ProgressRing/TTProgressRing.swift` | Circular progress used by Pomodoro |
| `TTButton` | watchOS | `DesignSystem/Components/Button/` | `TTButtonModel`, `TTButtonType` (`filled`, `outlined`, `text`) |
| `TTText` | watchOS | `DesignSystem/Components/Text/` | `TTTextModel`, `TTTextType` |

## Rules for a new component

| Rule | Detail |
|------|--------|
| Folder | `DesignSystem/Components/<Name>/` |
| Naming | `TT` prefix or `…View` suffix; model types next to the view |
| One type per file | Only `private` preview helpers share the file |
| Preview | Light and dark `#Preview` |
| Tokens only | No literals |

Back to [[02-Development/04-DesignSystem/_Index|Design System]].
