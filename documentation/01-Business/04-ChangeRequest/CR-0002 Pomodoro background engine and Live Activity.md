---
title: "CR-0002 Pomodoro background engine and Live Activity"
aliases: []
type: change-request
status: in-progress
created: 2026-12-02
updated: 2026-12-02
platform:
  - ios
layer:
  - domain
  - data
  - presentation
  - composition
feature:
  - pomodoro
tags:
  - type/change-request
  - status/in-progress
  - priority/high
  - feature/pomodoro
  - platform/ios
related:
  - "[[01-Business/01-UserStories/US-0004 Pomodoro focus timer]]"
  - "[[02-Development/02-Features/Pomodoro]]"
  - "[[02-Development/05-ADR/ADR-0006 Pomodoro engine with persisted timestamps]]"
  - "[[02-Development/05-ADR/ADR-0007 Local-first Live Activity and widget]]"
  - "[[02-Development/01-Architecture/Dependency-Injection]]"
---

# CR-0002 Pomodoro background engine and Live Activity

| Field | Value |
|-------|-------|
| Requested | 2026-12-02 |
| Status | in-progress |
| Platforms | iOS (watchOS keeps "coming soon") |
| Story changed | [[01-Business/01-UserStories/US-0004 Pomodoro focus timer\|US-0004]] |

## Request

Track focused time on tasks with a full Pomodoro cycle that stays correct in the foreground, in the background, suspended, terminated, reopened and with the device locked. Include Live Activities, Dynamic Island, a widget, local notifications and persisted focus history tied to a task and its project, following Apple's practices for SwiftUI, ActivityKit, WidgetKit, UserNotifications and app lifecycle. Keep the existing `PomodoroView` design unless the new behaviour needs a change.

## Reason

US-0004 delivered an in-memory timer. It loses time on termination, waits for the user after each phase, uses a 15-minute long break, and its Skip action counted unfinished focus as completed. This request changes that delivered behaviour, so it is recorded as a change request linked to the story instead of rewriting the story's acceptance criteria.

## Scope

| Area | Change | Decision |
|------|--------|----------|
| Cycle | 4 × 25 min focus, 3 × 5 min short breaks, 1 × 20 min long break; each phase starts the next automatically; after the long break the app returns to idle | [[02-Development/05-ADR/ADR-0006 Pomodoro engine with persisted timestamps\|ADR-0006]] |
| Engine | Pure `PomodoroEngine` in Domain driven by persisted timestamps and reconciliation | [[02-Development/05-ADR/ADR-0006 Pomodoro engine with persisted timestamps\|ADR-0006]] |
| Focus accounting | Scheduled focus counts as completed and is labelled `scheduled`; interrupted focus reported apart | [[02-Development/05-ADR/ADR-0006 Pomodoro engine with persisted timestamps\|ADR-0006]] |
| Persistence | `PomodoroSessionEntity` in the existing SwiftData store, upsert by `(cycleID, segmentIndex)` | [[02-Development/01-Architecture/Data-Layer\|Data layer]] |
| Notifications | Eight events, two per boundary, at most 16 per cycle | [[02-Development/02-Features/Pomodoro#Notifications\|Pomodoro]] |
| Live Activity, Dynamic Island, widget | New `TaskTrackWidgets` extension, local updates without APNs, App Group snapshot | [[02-Development/05-ADR/ADR-0007 Local-first Live Activity and widget\|ADR-0007]] |
| Controls | Skip removed; Reset replaced by Stop with confirmation | — |
| Task association | Task picker required before Start; task fixed for the cycle | — |
| Composition | `AppContainer` wires the Pomodoro repository, adapters and six use cases | [[02-Development/01-Architecture/Dependency-Injection\|Dependency injection]] |
| watchOS | Out of scope; must keep compiling | — |

## Acceptance criteria

| ID | Criterion |
|----|-----------|
| AC-01 | The countdown stays accurate while the app is active |
| AC-02 | Starting a focus and locking the device for 10 minutes leaves about 15 minutes on return |
| AC-03 | After termination the session is restored from persisted timestamps |
| AC-04 | When the first focus ends, its record is saved and a 5-minute break starts |
| AC-05 | When the fourth focus ends, a 20-minute long break starts |
| AC-06 | When the long break ends, the cycle is finished |
| AC-07 | Four completed focus sessions record exactly 100 minutes; breaks are excluded |
| AC-08 | The Lock Screen shows the Live Activity |
| AC-09 | The Dynamic Island shows the countdown and status |
| AC-10 | Notifications are eligible at each boundary, without duplicates |
| AC-11 | Pausing at 12 minutes and resuming continues from 12; the paused interval is not counted |
| AC-12 | A completed session is not reinserted on restore or reconcile |
| AC-13 | Each record references the correct task and project |
| AC-14 | Unsupported Live Activities or Dynamic Island do not block the timer |

## Impact

| Item | Before | After |
|------|--------|-------|
| Source of time | In-memory countdown in `PomodoroViewModel` | Persisted `PomodoroSession` timestamps |
| Long break | 15 min | 20 min |
| Phase end | Next phase ready, waits for Start | Next phase starts automatically |
| Controls | Start, Pause, Reset, Skip | Start, Pause, Resume, Stop with confirmation |
| Task | None | Required, picked from open tasks grouped by project |
| Statistics | None | `FocusStatistics`: completed, scheduled, interrupted |
| Notifications | None | Up to 16 per cycle, ids `pomodoro.<cycleID>.<segmentIndex>.<event>` |
| System surfaces | None | Live Activity, Dynamic Island, widget, `tasktrack://pomodoro` |
| Targets | `TaskTrack`, watch app, tests | Plus `TaskTrackWidgets` app extension embedded in `TaskTrack` |
| SwiftData schema | `ProjectEntity`, `TaskEntity` | Plus `PomodoroSessionEntity` |
| Test wiring | `AppContainer(taskRepository:projectRepository:)` | `AppContainer(taskRepository:projectRepository:pomodoroRepository:)` |

## Risks

| Risk | Likelihood | Mitigation |
|------|------------|------------|
| Focus counted although the user was not working | medium | `verification` and `scheduledFocusDuration` keep it separable ([[02-Development/05-ADR/ADR-0006 Pomodoro engine with persisted timestamps\|ADR-0006]]) |
| Live Activity shows a finished segment until the app runs again | high | `staleDate` and stale view ([[02-Development/05-ADR/ADR-0007 Local-first Live Activity and widget\|ADR-0007]]) |
| Notifications denied or silenced by a Focus mode | medium | Timer, records and system surfaces work the same; one-time notice |
| Behaviour on a physical device differs from the simulator | medium | Manual validation on an iPhone for Lock Screen, Dynamic Island, notifications and background |

> [!todo] Pending to close this request
> Record the manual validation on a physical iPhone (AC-02, AC-08, AC-09, AC-10) and then move `status` to `done`.

Back to [[01-Business/04-ChangeRequest/_Index|Change requests]].
