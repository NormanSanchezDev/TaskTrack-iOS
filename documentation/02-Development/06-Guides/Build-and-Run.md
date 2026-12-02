---
title: "Build and run"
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
related: []
---

# Build and run

| Goal | Command |
|------|---------|
| Build iOS | `rtk proxy xcodebuild -scheme TaskTrack -destination 'generic/platform=iOS Simulator' -quiet build` |
| Build watchOS | `rtk proxy xcodebuild -scheme "TaskTrackWatch Watch App" -destination 'generic/platform=watchOS Simulator' -quiet build` |
| List schemes and packages | `xcodebuild -list` |
| List test plans | `xcodebuild -showTestPlans -scheme TaskTrack` |

| Item | Value |
|------|-------|
| Xcode | 27.2 |
| Project format | JSON `TaskTrack.xcodeproj/project.xcproj`, synchronized folders |
| DerivedData | `/Volumes/MacSSD/DerivedData` |
| Package | `Packages/TaskTrackKit`, resolved as a local package |

Check the exit code of every `xcodebuild` call; `-quiet` hides success output.

Back to [[02-Development/06-Guides/_Index|Guides]].
