---
title: "Testing strategy"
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
  - "[[02-Development/03-Testing/Fakes]]"
---

# Testing strategy

```d2
direction: up
domain: "DomainTests: use cases with fakes"
data: "DataTests: SwiftData in memory (slow)"
vm: "App tests: view models with fakes"
ui: "UI tests"
domain -> data: fewer, slower
data -> vm: fewer, slower
vm -> ui: fewer, slower
```

| Level | Target | Runs with | Dependencies | Count today |
|-------|--------|-----------|--------------|-------------|
| Use cases and services | `DomainTests` | `swift test --package-path Packages/TaskTrackKit` (macOS, no simulator) | `FakeTaskRepository`, `FakeProjectRepository`, `FakeMilestoneRepository`, Pomodoro fakes, `FakeClock` | 103 tests, 16 suites |
| Repositories and store migration | `DataTests` | Same | In-memory `ModelContainer`; temporary on-disk store for reopening and migration suites | 30 tests, 6 suites |
| iOS view models | `TaskTrackTests` | Plan `TaskTrack-Unit` | Fakes through `AppContainer(taskRepository:projectRepository:milestoneRepository:pomodoroRepository:)` | 44 tests, 6 suites |
| watchOS view models | `TaskTrackWatch Watch AppTests` | Plan `TaskTrackWatch-Unit` | Fakes through `AppContainer(taskRepository:projectRepository:milestoneRepository:)` | 6 tests, 2 suites |
| UI | `TaskTrackUITests` | Plan `TaskTrack-UI` | Simulator; the app launches with `-ui-testing` and opens `AppContainer.inMemory()` | Launch smoke tests and `ProjectFlowUITests` (2 tests) |

## What each level proves

| Level | Proves | Does not prove |
|-------|--------|----------------|
| Use cases and services | Business rules: trimming, validation, Inbox rules, sorting, milestone positions and `completedAt`, focus attribution and progress in `ProjectStatisticsCalculator` | SwiftData queries |
| Repositories | Predicates, upsert, cascade and nullify delete, atomic project and milestone writes with rollback, lightweight migration of a legacy store (`ProjectStoreMigrationTests`) | UI state |
| View models | Screen state, error presentation, factory wiring | Layout |
| UI | Navigation and real taps | Edge-case rules |

## Commands

| Goal | Command |
|------|---------|
| Package tests | `rtk proxy swift test --package-path Packages/TaskTrackKit` |
| iOS unit | `rtk proxy xcodebuild test -scheme TaskTrack -testPlan TaskTrack-Unit -destination 'platform=iOS Simulator,name=iPhone Air'` |
| iOS fast | Same with `-testPlan TaskTrack-Fast` |
| watchOS unit | `rtk proxy xcodebuild test -scheme "TaskTrackWatch Watch App" -testPlan TaskTrackWatch-Unit -destination 'platform=watchOS Simulator,name=Apple Watch Series 12 (46mm)'` |

Back to [[02-Development/03-Testing/_Index|Testing]].
