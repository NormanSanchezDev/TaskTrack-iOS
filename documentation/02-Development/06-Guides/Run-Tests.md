---
title: "Run tests"
aliases: []
type: guide
status: active
created: 2026-12-01
updated: 2026-12-01
platform:
  - ios
  - watchos
layer: []
feature: []
tags:
  - type/guide
  - type/testing
related:
  - "[[02-Development/03-Testing/Strategy]]"
---

# Run tests

| What changed | Run |
|--------------|-----|
| Domain or Data | `rtk proxy swift test --package-path Packages/TaskTrackKit` |
| iOS view model | `rtk proxy xcodebuild test -scheme TaskTrack -testPlan TaskTrack-Unit -destination 'platform=iOS Simulator,name=iPhone Air'` |
| watchOS view model | `rtk proxy xcodebuild test -scheme "TaskTrackWatch Watch App" -testPlan TaskTrackWatch-Unit -destination 'platform=watchOS Simulator,name=Apple Watch Series 12 (46mm)'` |
| Quick loop | Same commands with the `-Fast` plan |
| One suite | Add `-only-testing:TaskTrackTests/TaskFormViewModelTests` |

| Symptom | Cause | Fix |
|---------|-------|-----|
| `expression is 'async' but is not marked with 'await'` in `@Suite` expansion | A tag is main-actor isolated | Tags must be `nonisolated` |
| "The test runner crashed before establishing connection" | Host app crashes at launch | Launch the app on the simulator and read the crash report |
| `is not available due to missing import of defining module 'Domain'` | `MemberImportVisibility` | Add `import Domain` |

Back to [[02-Development/06-Guides/_Index|Guides]].
