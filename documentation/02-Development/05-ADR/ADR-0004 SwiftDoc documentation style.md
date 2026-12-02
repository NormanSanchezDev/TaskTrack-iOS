---
title: "ADR-0004 SwiftDoc documentation style"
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
  - "[[02-Development/05-ADR/_Index]]"
---

# ADR-0004 SwiftDoc documentation style

| Field | Value |
|-------|-------|
| Date | 2026-12-01 |
| Status | accepted |

## Context

Code used Android-style `/** */` blocks and comments that repeated names.

## Decision

Swift code uses SwiftDoc `///` only, above the declaration, when the reader needs a contract the signature doesn't express. `- Parameter`, `- Returns`, `- Throws` only when they add information. No `//` comments except Xcode file headers and tool directives.

| Example that stays | Example that goes |
|--------------------|-------------------|
| `/// Deleting a project deletes its tasks.` | `/// The task list view model.` |
| `/// Loads once, so reappearing never resets the user's edits.` | `// Load tasks` |

Back to [[02-Development/05-ADR/_Index|ADR]].
