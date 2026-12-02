---
title: "Release 0.1.0"
aliases: []
type: release
status: draft
created: 2026-12-01
updated: 2026-12-01
platform:
  - ios
  - watchos
layer: []
feature: []
tags:
  - type/release
  - status/draft
related: []
---

# Release 0.1.0

| Field | Value |
|-------|-------|
| Status | draft, not shipped |
| Platforms | iOS 27, watchOS 27 |

## Features

| Feature | iOS | watchOS | Story |
|---------|-----|---------|-------|
| Home | Card dashboard | List | [[01-Business/01-UserStories/US-0001 Home dashboard\|US-0001]] |
| Tasks | Yes | Yes | [[01-Business/01-UserStories/US-0002 Manage tasks\|US-0002]] |
| Projects | Yes | Yes | [[01-Business/01-UserStories/US-0003 Manage projects\|US-0003]] |
| Pomodoro | Yes | Coming soon | [[01-Business/01-UserStories/US-0004 Pomodoro focus timer\|US-0004]] |
| Settings | Coming soon | Coming soon | [[01-Business/01-UserStories/US-0005 Settings\|US-0005]] |

## Changes

| Change | Reference |
|--------|-----------|
| MVVM + Clean refactor | [[01-Business/04-ChangeRequest/CR-0001 MVVM Clean refactor\|CR-0001]] |

## Fixed

| Bug | Reference |
|-----|-----------|
| Stale Xcode builds | [[01-Business/03-InternalBugs/IB-0001 Xcode runs stale builds\|IB-0001]] |
| Card does not compile | [[01-Business/03-InternalBugs/IB-0002 Card does not compile\|IB-0002]] |
| Crash at launch | [[01-Business/03-InternalBugs/IB-0003 ModelContainer released at launch\|IB-0003]] |

## Quality

| Suite | Result |
|-------|--------|
| Package (`swift test`) | 18 passed |
| `TaskTrack-Unit` | 13 passed |
| `TaskTrackWatch-Unit` | 3 passed |

Back to [[03-Releases/_Index|Releases]].
