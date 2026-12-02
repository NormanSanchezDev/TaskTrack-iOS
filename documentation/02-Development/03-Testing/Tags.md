---
title: "Testing tags"
aliases: []
type: testing
status: active
created: 2026-12-01
updated: 2026-12-02
platform:
  - ios
  - watchos
layer: []
feature: []
tags:
  - type/testing
related:
  - "[[02-Development/03-Testing/Test-Plans]]"
---

# Testing tags

Declared in `Packages/TaskTrackKit/Tests/TestSupport/Tags/Tag+TaskTrack.swift` as `nonisolated public extension Tag` with `@Tag static var`. `nonisolated` is required because the `@Suite` macro reads tags outside the main actor. Tags on a suite are inherited by all its tests.

| Group | Tag | Apply to |
|-------|-----|----------|
| Layer | `.domain` | `DomainTests` suites |
| | `.data` | `DataTests` suites |
| | `.presentation` | View model suites |
| Kind | `.useCase` | Use case suites |
| | `.repository` | Repository suites |
| | `.viewModel` | View model suites |
| | `.persistence` | Suites that touch SwiftData |
| Feature | `.tasks`, `.projects`, `.pomodoro` | Suites of that feature |
| | `.milestones` | Suites that cover milestones, together with `.projects` or alone (`SwiftDataMilestoneRepositoryTests`) |
| Speed | `.slow` | SwiftData or real timers; skipped by `-Fast` plans |

Renaming a tag breaks the `skippedTags` filters in `TestPlans/`.

Back to [[02-Development/03-Testing/_Index|Testing]].
