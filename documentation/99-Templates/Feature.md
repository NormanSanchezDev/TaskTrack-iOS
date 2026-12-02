---
title: "{{title}}"
aliases: []
type: feature
status: active
created: {{date}}
updated: {{date}}
platform:
  - ios
layer: []
feature: []
tags:
  - type/feature
  - feature/<feature>
  - layer/presentation
related: []
---

# {{title}}

## Screens

| Screen | View model | Use cases | Interactions |
|--------|------------|-----------|--------------|
| `<XxxView>` | `<XxxViewModel>` | `<UseCase>` | <taps, swipes, states> |

## Platforms

| Item | iOS | watchOS |
|------|-----|---------|
| <item> | <value> | <value> |

## Rules

| Rule | Enforced by |
|------|-------------|
| <rule> | `<type>` |

## Navigation

```d2
direction: right
a: <Screen A>
b: <Screen B>
a -> b: <action>
```

## Tests

| Suite | Tags |
|-------|------|
| `<XxxViewModelTests>` | `.presentation`, `.viewModel`, `.<feature>` |

Story: <link>. Back to [[02-Development/02-Features/_Index|Features]].
