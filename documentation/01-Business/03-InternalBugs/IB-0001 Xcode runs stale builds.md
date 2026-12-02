---
title: "IB-0001 Xcode runs stale builds"
aliases: []
type: bug
status: fixed
created: 2026-12-01
updated: 2026-12-01
platform:
  - ios
  - watchos
layer: []
feature: []
tags:
  - type/bug
  - bug/internal
  - priority/high
  - status/fixed
related:
  - "[[01-Business/03-InternalBugs/_Index]]"
---

# IB-0001 Xcode runs stale builds

| Field | Value |
|-------|-------|
| Found | 2026-11-30 |
| Severity | high |
| Status | fixed |

## Symptom

Edits made in the source files did not appear when running from Xcode until the git changes were stashed and restored.

## Cause

Build products and user-specific files were shared or tracked, so Xcode reused outdated build products instead of the edited sources.

## Fix

| Change | Detail |
|--------|--------|
| DerivedData location | Builds go to `/Volumes/MacSSD/DerivedData` |
| `.gitignore` | Ignores `xcuserdata`, DerivedData and generated files |
| Git index | Generated and user-specific files removed from tracking |

Back to [[01-Business/03-InternalBugs/_Index|Internal bugs]].
