---
title: "ADR-0005 Swift Testing with tags and test plans"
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
  - "[[02-Development/03-Testing/Strategy]]"
  - "[[02-Development/05-ADR/_Index]]"
---

# ADR-0005 Swift Testing with tags and test plans

| Field | Value |
|-------|-------|
| Date | 2026-12-01 |
| Status | accepted |

## Context

Tests had no tags, no display names and no test plans; a template test with an empty `example()` existed.

## Decision

Follow Apple's Swift Testing guidance: `@Suite` and `@Test` with display names, shared tags in `TestSupport`, parameterized tests, `#require`. Xcode test plans `-Unit`, `-Fast` (skips `slow`) and `-UI` attached to the schemes.

| Option | Pros | Cons |
|--------|------|------|
| Swift Testing (chosen) | Tags, parameterized tests, parallel by default, Apple direction | UI tests still need XCTest |
| XCTest | Familiar | No tags, verbose assertions |

## Consequences

| Consequence | Detail |
|-------------|--------|
| Tags must be `nonisolated` | `@Suite` reads them outside the main actor |
| Package tests run with `swift test` | See [[02-Development/03-Testing/Test-Plans\|Test plans]] |

Back to [[02-Development/05-ADR/_Index|ADR]].
