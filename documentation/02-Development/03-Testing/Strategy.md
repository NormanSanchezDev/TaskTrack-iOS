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
| Use cases | `DomainTests` | `swift test --package-path Packages/TaskTrackKit` (macOS, no simulator) | `FakeTaskRepository`, `FakeProjectRepository`, Pomodoro fakes, `FakeClock` | 56 tests, 12 suites |
| Repositories | `DataTests` | Same | In-memory `ModelContainer` | 11 tests, 3 suites |
| iOS view models | `TaskTrackTests` | Plan `TaskTrack-Unit` | Fakes through `AppContainer(taskRepository:projectRepository:pomodoroRepository:)` | 17 tests, 4 suites |
| watchOS view models | `TaskTrackWatch Watch AppTests` | Plan `TaskTrackWatch-Unit` | Same | 3 tests, 1 suite |
| UI | `TaskTrackUITests` | Plan `TaskTrack-UI` | Simulator | Xcode template |

## What each level proves

| Level | Proves | Does not prove |
|-------|--------|----------------|
| Use cases | Business rules: trimming, validation, Inbox rules, sorting | SwiftData queries |
| Repositories | Predicates, upsert, cascade delete | UI state |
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
