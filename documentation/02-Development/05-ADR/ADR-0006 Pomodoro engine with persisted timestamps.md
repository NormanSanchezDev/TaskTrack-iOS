---
title: "ADR-0006 Pomodoro engine with persisted timestamps"
aliases: []
type: adr
status: accepted
created: 2026-12-02
updated: 2026-12-02
platform:
  - ios
layer:
  - domain
  - data
feature:
  - pomodoro
tags:
  - type/adr
  - status/accepted
  - feature/pomodoro
  - layer/domain
  - layer/data
  - platform/ios
related:
  - "[[02-Development/02-Features/Pomodoro]]"
  - "[[02-Development/05-ADR/ADR-0007 Local-first Live Activity and widget]]"
  - "[[01-Business/04-ChangeRequest/CR-0002 Pomodoro background engine and Live Activity]]"
  - "[[02-Development/01-Architecture/Domain-Layer]]"
  - "[[02-Development/05-ADR/_Index]]"
---

# ADR-0006 Pomodoro engine with persisted timestamps

| Field | Value |
|-------|-------|
| Date | 2026-12-02 |
| Status | accepted |
| Deciders | BA and tech manager, reconciled by the orchestrator |
| Change request | [[01-Business/04-ChangeRequest/CR-0002 Pomodoro background engine and Live Activity\|CR-0002]] |

## Context

The first Pomodoro kept its countdown in `PomodoroViewModel` memory. The new cycle must stay correct when the app is in the background, suspended, terminated, reopened or used with the device locked. iOS does not keep a timer running for the app, and the spec rules out a permanent background timer, unrelated background modes and `BGTaskScheduler` for exact completion. Notifications do not run app code either.

That leaves a gap: when a focus segment ends while TaskTrack is not running, nothing in the app sees it end. The spec asks for an explicit, consistent policy on whether that scheduled focus counts, and forbids claiming that iOS verified the user was working.

## Decision

| Part | Decision |
|------|----------|
| Source of truth | Each segment is a persisted `PomodoroSession` with `startedAt`, `expectedEndAt`, `remainingDuration`, `accumulatedFocusDuration` and `status`. Remaining and focused time are derived from these timestamps and `now` |
| Engine | `PomodoroEngine` in `Domain/Services` is a pure `Sendable` struct. Every operation takes `at now: Date` and returns a `PomodoroTransition` (changed sessions, events, new state). Invalid transitions throw `PomodoroError` |
| States | `idle`, `running(session)`, `paused(session)`; one session per segment, eight segments per cycle |
| Reconciliation | `reconcile(_:at:observing:)` closes every boundary that `now` has passed in one pass and opens the next segment. It runs when the scene becomes active, on the foreground tick at `remaining == 0`, and before every command |
| Idempotency | Records are upserted by `(cycleID, segmentIndex)`; a terminal record is never changed again. Reconciling twice with the same `now` changes nothing |
| Clock changes | Remaining time is clamped to `[0, remainingDuration]`, so a clock moved backwards adds nothing |
| Ordering | Persist first, then notifications, Live Activity and widget; port failures never undo a saved transition |
| Scheduled focus policy | A focus segment whose `expectedEndAt` passed without pause or stop **counts as completed** |
| Verification label | `verification = .observed` when a foreground reconciliation closes the boundary within 5 s (`observationTolerance`); `.scheduled` when it is closed later from the persisted schedule. Neither value states that the user was working |
| Metrics | `FocusStatistics` keeps `completedSessions` and `completedFocusDuration` (observed and scheduled together), `scheduledFocusDuration` (the scheduled part) and `interruptedFocusDuration` apart. Breaks and paused time never count |
| Stop | A focus with at least 1 s of focused work becomes `interrupted` with its real duration, never a completed Pomodoro; a break or untouched focus becomes `canceled` |

## Options considered

| Option | Pros | Cons |
|--------|------|------|
| Persisted timestamps + pure engine + reconciliation (chosen) | Correct after suspension and termination, deterministic, testable with an injected clock | Records of unseen boundaries are written only at the next reconciliation |
| In-memory countdown in the view model | Simple | Lost on termination; drifts while suspended |
| Background execution to close boundaries on time | Records written at the boundary | Not allowed by the spec; iOS gives no exact wake-up |
| Count scheduled focus as completed, labelled `scheduled` (chosen) | A cycle the user did not reopen still counts; metrics can separate it | The count trusts the schedule, not observed work |
| Count only observed focus | Counts only what the app saw | The same focus counts or not depending on whether the app was open at the boundary |

## Consequences

| Consequence | Mitigation |
|-------------|------------|
| `completedFocusDuration` includes focus TaskTrack did not observe | `scheduledFocusDuration` reports that part separately; UI and docs never present it as verified work |
| The store shows the last known segment until the app runs again | Reconciliation on `.active` closes every missed boundary at once |
| A save can fail after a command | The workflow throws before touching any port, so notifications, Live Activity and widget never show an unsaved state |
| Durations are fixed (25 / 5 / 20) in `PomodoroPhase` | A configurable duration needs a new decision |

Back to [[02-Development/05-ADR/_Index|ADR]].
