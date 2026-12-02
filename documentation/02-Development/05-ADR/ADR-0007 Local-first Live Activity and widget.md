---
title: "ADR-0007 Local-first Live Activity and widget"
aliases: []
type: adr
status: accepted
created: 2026-12-02
updated: 2026-12-02
platform:
  - ios
layer:
  - composition
feature:
  - pomodoro
tags:
  - type/adr
  - status/accepted
  - feature/pomodoro
  - layer/composition
  - platform/ios
related:
  - "[[02-Development/02-Features/Pomodoro]]"
  - "[[02-Development/05-ADR/ADR-0006 Pomodoro engine with persisted timestamps]]"
  - "[[01-Business/04-ChangeRequest/CR-0002 Pomodoro background engine and Live Activity]]"
  - "[[02-Development/01-Architecture/Overview]]"
  - "[[02-Development/05-ADR/_Index]]"
---

# ADR-0007 Local-first Live Activity and widget

| Field | Value |
|-------|-------|
| Date | 2026-12-02 |
| Status | accepted |
| Deciders | BA and tech manager, reconciled by the orchestrator |
| Change request | [[01-Business/04-ChangeRequest/CR-0002 Pomodoro background engine and Live Activity\|CR-0002]] |

## Context

The Pomodoro must appear on the Lock Screen, in the Dynamic Island and in a Home Screen widget. TaskTrack is local-first: it has no server, and the timer must not depend on a Live Activity or a widget to make transitions. The app does not run at segment boundaries (see [[02-Development/05-ADR/ADR-0006 Pomodoro engine with persisted timestamps|ADR-0006]]), so whatever the system shows between launches has to be prepared in advance. The widget runs in a separate extension process, and the watchOS app shares the package but has no ActivityKit.

## Decision

| Part | Decision |
|------|----------|
| Updates | No APNs. The app starts, updates and ends the Live Activity locally, only on transitions: start, pause, resume, each reconciled boundary, stop and cycle end |
| Countdown | System date-based timer text from `expectedEndAt`; no per-second updates |
| Staleness | `staleDate` is the end of the current segment. A stale activity shows "Phase finished — open TaskTrack" until the next reconciliation updates it |
| Content | `ContentState = PomodoroSnapshot`, a `Codable` Domain value shared by the Live Activity and the widget |
| Widget data | The app writes the snapshot as JSON to the `UserDefaults` of App Group `group.dev.normansanchez.TaskTrack` and calls `WidgetCenter.shared.reloadAllTimelines()` |
| Widget timeline | One entry for now and one per remaining boundary, computed by `PomodoroEngine` in the extension; policy `.never` |
| Store location | The SwiftData store stays in the app container; it is not moved to the App Group |
| `PomodoroActivityAttributes` | Lives in `TaskTrack/App/WidgetBridge` with target membership in both `TaskTrack` and `TaskTrackWidgets`, together with `PomodoroWidgetStore` and `PomodoroDeepLink`. It is not placed in `Shared`, because the watchOS app links `Shared` and has no ActivityKit |
| Extension dependencies | `TaskTrackWidgets` links `Domain` only. It reuses the Design System `Foundation` and `Theme` files, `Localizable.xcstrings` and `PomodoroPhase+Presentation.swift` by target membership, without copies |
| Failure | Disabled or unsupported Live Activities and a missing App Group are no-ops or swallowed errors; the timer keeps working |
| Interactivity | No `LiveActivityIntent` buttons in this version; tapping opens `tasktrack://pomodoro` |

## Options considered

| Option | Pros | Cons |
|--------|------|------|
| Local updates + `staleDate` (chosen) | No server, works offline, matches local-first | The activity cannot move to the next segment while the app is not running |
| APNs push updates | Activity follows every boundary | Needs a server and push infrastructure TaskTrack does not have |
| Snapshot in App Group `UserDefaults` (chosen) | Small, read-only for the extension, no store migration | A second copy of the active state, rewritten on every change |
| Move the SwiftData store to the App Group | Extension reads the real records | Moves user data, adds concurrent access from two processes |
| Attributes in `Shared` | One file in the package | `Shared` is linked by watchOS, which has no ActivityKit |
| Attributes by double target membership (chosen) | Same type in app and extension, watchOS unaffected | Membership has to be kept in the project file |

## Consequences

| Consequence | Mitigation |
|-------------|------------|
| Between launches the Live Activity can show a finished segment | Stale view tells the user to open TaskTrack; notifications still mark each boundary |
| The widget can drift from the store if the app does not publish | Every use case publishes after saving; the timeline is rebuilt from the snapshot on each reload |
| Bundle identifier and App Group must match in app and extension entitlements | Both `.entitlements` files list `group.dev.normansanchez.TaskTrack` |
| The app needs `NSSupportsLiveActivities` | Set as `INFOPLIST_KEY_NSSupportsLiveActivities = YES` on the `TaskTrack` target |

Back to [[02-Development/05-ADR/_Index|ADR]].
