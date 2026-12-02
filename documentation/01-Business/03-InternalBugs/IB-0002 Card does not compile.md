---
title: "IB-0002 Card does not compile"
aliases: []
type: bug
status: fixed
created: 2026-12-01
updated: 2026-12-01
platform:
  - ios
layer: []
feature: []
tags:
  - type/bug
  - bug/internal
  - priority/medium
  - status/fixed
related:
  - "[[02-Development/04-DesignSystem/Components]]"
  - "[[01-Business/03-InternalBugs/_Index]]"
---

# IB-0002 Card does not compile

| Field | Value |
|-------|-------|
| Found | 2026-11-30 |
| Severity | medium |
| Status | fixed |

## Symptom

`Card.swift` in the iOS Design System failed to compile.

## Fix

| Change | Detail |
|--------|--------|
| Rewrite | `CardView` with a themed Liquid Glass surface (`ttGlass(in: theme.shapes.large, interactive: true)`) |
| Split | `CardModel` in its own file, `Identifiable` with a stable `id` |
| Preview | Light and dark previews with shapes behind the glass |

See [[02-Development/04-DesignSystem/Components|Components]]. Back to [[01-Business/03-InternalBugs/_Index|Internal bugs]].
