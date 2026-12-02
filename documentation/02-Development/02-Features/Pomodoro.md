---
title: "Pomodoro"
aliases: []
type: feature
status: active
created: 2026-12-01
updated: 2026-12-02
platform:
  - ios
layer:
  - presentation
  - domain
  - data
  - composition
feature:
  - pomodoro
tags:
  - type/feature
  - feature/pomodoro
  - layer/presentation
  - layer/domain
  - layer/data
  - layer/composition
  - platform/ios
related:
  - "[[02-Development/01-Architecture/Navigation-Layer]]"
  - "[[02-Development/01-Architecture/Domain-Layer]]"
  - "[[02-Development/01-Architecture/Data-Layer]]"
  - "[[02-Development/01-Architecture/Dependency-Injection]]"
  - "[[02-Development/05-ADR/ADR-0006 Pomodoro engine with persisted timestamps]]"
  - "[[02-Development/05-ADR/ADR-0007 Local-first Live Activity and widget]]"
  - "[[01-Business/01-UserStories/US-0004 Pomodoro focus timer]]"
  - "[[01-Business/04-ChangeRequest/CR-0002 Pomodoro background engine and Live Activity]]"
---

# Pomodoro

A Pomodoro cycle tied to one task, measured from persisted timestamps so it survives suspension and termination, mirrored in local notifications, a Live Activity with Dynamic Island and a Home Screen widget. iOS only; watchOS keeps `ComingSoonView` and only has to keep compiling.

## Screens

| Screen | View model | Use cases | Interactions |
|--------|------------|-----------|--------------|
| `PomodoroView` | `PomodoroViewModel` | `StartPomodoro`, `PausePomodoro`, `ResumePomodoro`, `StopPomodoro`, `ReconcilePomodoro`, `FetchTasks`, `FetchProjects` | Task picker while idle, Start / Pause / Resume, Stop with `confirmationDialog` ("Stop this Pomodoro?"), one-time notice when notifications are denied |
| Lock Screen Live Activity | — (`PomodoroLiveActivityView`) | — | Tap opens `tasktrack://pomodoro` |
| Dynamic Island | — (`PomodoroLiveActivityWidget`) | — | Compact, expanded and minimal presentations |
| `PomodoroWidget` | — (`PomodoroTimelineProvider`) | — | `systemSmall`, `systemMedium`, `accessoryRectangular`, `accessoryCircular` |

## Platforms

| Item | iOS | watchOS |
|------|-----|---------|
| Timer, notifications, statistics | Yes | — (`ComingSoonView`) |
| Live Activity and Dynamic Island | Yes, when the user allows Live Activities | — |
| Widget | `TaskTrackWidgets` extension | — |

## Cycle

One cycle has eight segments. Each segment is one persisted `PomodoroSession`, unique by `(cycleID, segmentIndex)`.

| `segmentIndex` | Phase | Duration | Focus session | Events when it ends |
|----------------|-------|----------|---------------|---------------------|
| 0, 2, 4 | `focus` | 25 min | 1, 2, 3 | `focusCompleted`, `shortBreakStarted` |
| 1, 3, 5 | `shortBreak` | 5 min | 1, 2, 3 | `shortBreakCompleted`, `nextFocusStarted` |
| 6 | `focus` | 25 min | 4 | `fourthFocusCompleted`, `longBreakStarted` |
| 7 | `longBreak` | 20 min | 4 | `longBreakCompleted`, `cycleCompleted` |

A full cycle is 100 min of focus, 15 min of short breaks and 20 min of long break. `PomodoroCycle` owns the order, the durations and the events; a break shares the number of the focus session before it.

```d2
direction: right
idle: Idle {shape: circle}
f1: "Focus 1 (25)"
s1: "Short break (5)"
f2: "Focus 2 (25)"
s2: "Short break (5)"
f3: "Focus 3 (25)"
s3: "Short break (5)"
f4: "Focus 4 (25)"
lb: "Long break (20)"
done: Cycle completed {shape: circle}
idle -> f1: Start
f1 -> s1: automatic
s1 -> f2: automatic
f2 -> s2: automatic
s2 -> f3: automatic
f3 -> s3: automatic
s3 -> f4: automatic
f4 -> lb: "fourthFocusCompleted"
lb -> done: "cycleCompleted"
done -> idle: ready for a new cycle
```

## Layers

| Layer | Types | Location |
|-------|-------|----------|
| Domain | `PomodoroPhase`, `PomodoroCycle`, `PomodoroSession`, `PomodoroSessionStatus`, `PomodoroVerification`, `PomodoroState`, `PomodoroTransition`, `PomodoroEvent`, `PomodoroNotificationRequest`, `PomodoroSnapshot`, `PomodoroStartResult`, `FocusStatistics` | `Packages/TaskTrackKit/Sources/Domain/Entities` |
| Domain | `PomodoroError` | `Domain/Errors` |
| Domain | `PomodoroEngine` (pure state machine) | `Domain/Services` |
| Domain | `PomodoroRepository` | `Domain/Repositories` |
| Domain | `PomodoroNotificationScheduling`, `PomodoroLiveActivityControlling`, `PomodoroWidgetPublishing` | `Domain/Ports` |
| Domain | Six use cases, `PomodoroWorkflow`, `PomodoroSideEffects` (internal) | `Domain/UseCases/Pomodoro` |
| Data | `PomodoroSessionEntity`, `PomodoroSessionMapper`, `SwiftDataPomodoroRepository` | `Packages/TaskTrackKit/Sources/Data` |
| App adapters | `UserNotificationsPomodoroScheduler`, `PomodoroNotificationPresenter`, `ActivityKitPomodoroLiveActivityController`, `AppGroupPomodoroWidgetPublisher`, three `NoOp…` adapters | `TaskTrack/App/Adapters` |
| Widget bridge | `PomodoroActivityAttributes`, `PomodoroWidgetStore`, `PomodoroDeepLink` (members of `TaskTrack` and `TaskTrackWidgets`) | `TaskTrack/App/WidgetBridge` |
| Composition | `AppContainer`, `ViewModelFactory.makePomodoroViewModel()` | `TaskTrack/App/DI` |
| Presentation | `PomodoroView`, `PomodoroViewModel`, `PomodoroTaskSection`, `PomodoroPhase+Presentation`, `PomodoroEvent+NotificationContent` | `TaskTrack/Presentation/Features/Pomodoro` |
| Extension | `PomodoroWidget`, `PomodoroTimelineProvider`, `PomodoroLiveActivityWidget` and their views | `TaskTrackWidgets/Presentation/Features/Pomodoro` |

```d2
direction: down
app: TaskTrack app {
  view: PomodoroView
  vm: PomodoroViewModel
  container: AppContainer
  adapters: App/Adapters {
    notif: UserNotificationsPomodoroScheduler
    activity: ActivityKitPomodoroLiveActivityController
    publisher: AppGroupPomodoroWidgetPublisher
  }
  bridge: App/WidgetBridge {
    attrs: PomodoroActivityAttributes
    store: PomodoroWidgetStore
  }
}
ext: TaskTrackWidgets extension {
  widget: PomodoroWidget
  provider: PomodoroTimelineProvider
  live: PomodoroLiveActivityWidget
}
domain: Domain {
  uc: "Start / Pause / Resume / Stop / Reconcile / FetchFocusStatistics"
  engine: PomodoroEngine
  ports: Ports
  repo: PomodoroRepository
}
data: Data {
  swiftdata: SwiftDataPomodoroRepository
  entity: PomodoroSessionEntity {shape: cylinder}
}

app.view -> app.vm: observes
app.vm -> domain.uc: calls
domain.uc -> domain.engine: computes transitions
domain.uc -> domain.repo: persists first
domain.uc -> domain.ports: then mirrors state
app.adapters.notif -> domain.ports: implements
app.adapters.activity -> domain.ports: implements
app.adapters.publisher -> domain.ports: implements
app.adapters.activity -> app.bridge.attrs: requests Activity
app.adapters.publisher -> app.bridge.store: writes snapshot
data.swiftdata -> domain.repo: implements
data.swiftdata -> data.entity: upsert
app.container -> data.swiftdata: creates
app.container -> app.adapters: injects
ext.provider -> app.bridge.store: reads snapshot
ext.provider -> domain.engine: projects boundaries
ext.live -> app.bridge.attrs: draws
```

## State machine

`PomodoroState` is the single source of truth: `idle`, `running(PomodoroSession)` or `paused(PomodoroSession)`. It is rebuilt from the stored active or paused session on every command, so the view model never keeps its own timer state. The segment inside the session gives the phase and the focus session number.

```d2
direction: right
idle: idle {shape: circle}
running: "running(session)"
paused: "paused(session)"
idle -> running: "start(task)"
running -> paused: pause
paused -> running: resume
running -> running: "reconcile: segment ends, next one opens"
running -> idle: "reconcile: long break ends"
running -> idle: "stop: interrupted or canceled"
paused -> idle: "stop: interrupted or canceled"
```

| Command | From | Result | Rejected with |
|---------|------|--------|---------------|
| `start(from:taskID:projectID:at:)` | `idle` | New `cycleID`, segment 0 `active`, `expectedEndAt = now + 25 min` | `cycleAlreadyActive` |
| `pause(_:at:)` | `running` with time left | `paused`, `expectedEndAt = nil`, `remainingDuration` and `accumulatedFocusDuration` frozen | `noActiveCycle`, `notRunning` |
| `resume(_:at:)` | `paused` | `active`, `expectedEndAt = now + remainingDuration` | `noActiveCycle`, `notPaused` |
| `stop(_:at:)` | `running` or `paused` | Focus with at least 1 s of focused work becomes `interrupted` with its real duration; a break or untouched focus becomes `canceled`; state `idle` | `noActiveCycle` |
| `reconcile(_:at:observing:)` | any | Closes every boundary `now` has passed, opens the next segment, emits its two events; `idle` after the long break | Never throws |
| — | — | Starting for a task that is no longer stored | `taskNotFound` (use case) |

Time is always derived, never counted. `remaining(at:)` is kept between `0` and the time left at the last start or resume, so a clock moved backwards never adds time; a clock moved forwards closes every passed boundary in one pass.

```swift
public func remaining(at now: Date) -> TimeInterval {
    min(max(0, expectedEndAt.timeIntervalSince(now)), remainingDuration)
}
```

The fragment above is reduced to the running case of `PomodoroSession.remaining(at:)`; the paused case returns the frozen `remainingDuration` and terminal statuses return `0`.

## Persistence

| Rule | Enforced by |
|------|-------------|
| One record per segment, keyed by `(cycleID, segmentIndex)` | `#Unique` on `PomodoroSessionEntity`, upsert in `SwiftDataPomodoroRepository.save` |
| A `completed`, `interrupted` or `canceled` record is final; later saves leave it unchanged | `SwiftDataPomodoroRepository.upsert`, mirrored by `FakePomodoroRepository` |
| Every changed session of one command is saved in one write; failure rolls back | `save(_:)` with `context.rollback()` |
| Records keep `taskID` and `projectID` as plain UUIDs, without SwiftData relationships and without copied titles | `PomodoroSessionEntity`; history survives deleting the task or project |
| Breaks always store `accumulatedFocusDuration = 0` | `PomodoroEngine.complete`, `PomodoroSession.focusedDuration(at:)` |
| Paused time never counts as focus | Pause freezes `accumulatedFocusDuration`; resume moves `expectedEndAt` forward |
| Store stays in the app container; only the schema grew | `PersistenceController.makeContainer` adds `PomodoroSessionEntity` |

## Reconciliation

Every use case runs the same `PomodoroWorkflow`: read the stored session, reconcile it to `now`, apply the command, save, and only then update the ports. Port failures are swallowed by `PomodoroSideEffects`, so a denied permission, disabled Live Activities or a missing App Group never undo or block a saved transition. If the command is rejected, the boundaries already reconciled are still saved before the error is rethrown.

| Trigger | Call | `observing` |
|---------|------|-------------|
| Scene becomes `.active` (launch or return from background) | `ContentView` `.task(id: scenePhase)` → `PomodoroViewModel.reconcile()` | `false` |
| Foreground tick reaches `remaining == 0` | `trackTime()` every second → `tick()` | `true` |
| Start, Pause, Resume, Stop | The use case reconciles before applying the command | `true` |

```d2
direction: right
trigger: "scenePhase .active / tick / command"
fetch: "repository.fetchActive()"
reconcile: "engine.reconcile(at: now)"
action: "engine.start / pause / resume / stop"
save: "repository.save(changes)" {shape: cylinder}
effects: PomodoroSideEffects {
  notif: "replacePending(pendingNotifications)"
  live: "show(snapshot) or end()"
  widget: "publish(snapshot)"
}
trigger -> fetch
fetch -> reconcile: PomodoroState
reconcile -> action: reconciled state
action -> save: PomodoroTransition
save -> effects: only after the write succeeds
```

The one-second ticker in the view model only refreshes the displayed time; it is not the source of truth. Reconciling the result again with the same `now` changes nothing.

## Focus accounting

Policy and reasons: [[02-Development/05-ADR/ADR-0006 Pomodoro engine with persisted timestamps|ADR-0006]].

| Case | Status | `verification` | Counts in |
|------|--------|----------------|-----------|
| Focus closed by a foreground tick within `observationTolerance` (5 s) of its end | `completed` | `observed` | `completedSessions`, `completedFocusDuration` |
| Focus whose end passed while the app was not in the foreground, closed later from the schedule | `completed` | `scheduled` | `completedSessions`, `completedFocusDuration` and `scheduledFocusDuration` |
| Focus stopped after at least 1 s of focused work | `interrupted` | — | `interruptedFocusDuration` only |
| Focus stopped with 0 s, or any break stopped | `canceled` | — | Nothing |
| Any break | any | any | Never |

`FetchFocusStatisticsUseCase` returns `FocusStatistics` for an optional `DateInterval` on `startedAt`. `scheduledFocusDuration` is the part of `completedFocusDuration` closed from the schedule, so the two sources stay separable without claiming iOS verified the user was working.

On iOS, `PomodoroView` shows today's totals under the session dots: focused time (`completedFocusDuration`) and completed Pomodoros (`completedSessions`), for the calendar day of `now`. `PomodoroViewModel` loads them in `loadTasks()` and refreshes them after every command or reconcile; a failed refresh keeps the previous totals.

## Notifications

| Rule | Detail |
|------|--------|
| Events | Two per boundary, eight boundaries: at most 16 pending per cycle, below the iOS limit of 64 |
| Identifier | `pomodoro.<cycleID>.<segmentIndex>.<event>`; scheduling the same request again replaces it |
| Order | The second event of a boundary fires 1 s after the first |
| Thread | `threadIdentifier = pomodoro.<cycleID>` |
| Scheduling | `PomodoroEngine.pendingNotifications(after:at:)` lists the future boundaries of a running cycle plus the still-due events of the boundaries the transition just closed; `replacePending(with:)` removes every pending `pomodoro.` request first |
| Pause, Stop | The list is empty, so every pending Pomodoro notification is removed |
| Boundary reached in the foreground | The second event of the boundary (for example `shortBreakStarted` or `cycleCompleted`, 1 s later) stays scheduled |
| Resume, restore | Pending ones are removed and only the future ones are scheduled again |
| Delivered | Delivered notifications of the current cycle stay in Notification Center; those of older cycles are removed |
| Permission | Asked on the first Start, after the cycle is saved. Denied: the timer runs the same and the view shows a non-blocking notice once |
| Foreground | `PomodoroNotificationPresenter` (`UNUserNotificationCenterDelegate`, `nonisolated`) shows banner, list and sound |
| Text | `PomodoroEvent+NotificationContent.swift`, English strings from the spec through `String(localized:)` |

| Event | Title |
|-------|-------|
| `focusCompleted` | Focus Session Completed |
| `shortBreakStarted` | Time for a Break |
| `shortBreakCompleted` | Break Completed |
| `nextFocusStarted` | Next Focus Started |
| `fourthFocusCompleted` | Four Focus Sessions Completed |
| `longBreakStarted` | Long Break Started |
| `longBreakCompleted` | Long Break Completed |
| `cycleCompleted` | Pomodoro Cycle Completed |

## Live Activity and Dynamic Island

Decision and alternatives: [[02-Development/05-ADR/ADR-0007 Local-first Live Activity and widget|ADR-0007]].

| Rule | Detail |
|------|--------|
| Content | `PomodoroActivityAttributes` (`cycleID`) with `ContentState = PomodoroSnapshot`: segment, `expectedEndAt` or `pausedRemaining`, task and project titles |
| When it changes | Only when a use case runs: start, pause, resume, each reconciled boundary, stop, cycle end. No per-second updates |
| Countdown | `Text(timerInterval:countsDown:)` rendered by the system; a fixed value while paused |
| `staleDate` | End of the current segment. After it, `context.isStale` shows "Phase finished — open TaskTrack" until the next reconciliation updates the activity |
| One activity | Activities left by an earlier launch are reused for the same cycle and ended for any other one |
| End | `end()` with dismissal `.immediate` on stop and cycle end |
| Unsupported or disabled | `areActivitiesEnabled == false` makes `show` a no-op; any failure is swallowed, the timer is unaffected |
| Push updates | None, no APNs. No interactive buttons in this version |

| Presentation | Content |
|--------------|---------|
| Lock Screen | `PomodoroLiveActivityView`: phase, task, timer, progress, focus session number |
| Expanded | Leading phase label, trailing timer, bottom `PomodoroLiveActivityExpandedDetail` (or the stale label) |
| Compact | Phase symbol and timer (checkmark when stale) |
| Minimal | Phase symbol |

## Widget

| Rule | Detail |
|------|--------|
| Shared state | `PomodoroWidgetStore` keeps a JSON `PomodoroSnapshot` under `pomodoro.snapshot` in the `UserDefaults` of App Group `group.dev.normansanchez.TaskTrack` |
| Publishing | `AppGroupPomodoroWidgetPublisher` saves the snapshot (or removes it when idle) and calls `WidgetCenter.shared.reloadAllTimelines()` |
| Timeline | `PomodoroTimelineProvider` projects the stored snapshot to now with `PomodoroEngine.projected(_:at:)`, then adds one entry per remaining boundary from `boundaries(of:)`; policy `.never` because the app reloads on every change |
| Paused | The snapshot has no `expectedEndAt`, so the entry shows the frozen time |
| Tap | `widgetURL` `tasktrack://pomodoro` |
| Shared files | The extension links `Domain` only and reuses the app's `DesignSystem/Foundation` and `Theme` files, `Localizable.xcstrings` and `PomodoroPhase+Presentation.swift` by target membership, without copies |

## Navigation

`tasktrack://pomodoro` is declared in `CFBundleURLTypes`. `ContentView.onOpenURL` checks `PomodoroDeepLink.matches(_:)`, pops to root and pushes `.pomodoro`, unless the Pomodoro screen is already on top.

```d2
direction: right
home: HomeView
pomodoro: PomodoroView
system: "Widget / Live Activity / Dynamic Island"
home -> pomodoro: "Pomodoro card (.pomodoro)"
system -> pomodoro: "tasktrack://pomodoro (popToRoot + push)"
```

## Rules

| Rule | Enforced by |
|------|-------------|
| A task is required before Start; the picker lists tasks that are not `done`, grouped by project | `canStart`, `loadTasks()` in `PomodoroViewModel` |
| The task is fixed for the whole cycle; changing it needs Stop | Picker only while idle |
| Without open tasks the view shows an empty state | `hasSelectableTasks` |
| The cycle continues if its task is deleted; the title is shown only while the task exists | `taskTitle` returns `nil` |
| Skip and Reset no longer exist; Stop asks for confirmation | `requestStop()`, `confirmStop()` |
| After the long break the app returns to idle (Focus 1/4); it never starts another cycle by itself | `PomodoroEngine.reconcile` |
| Errors show through `errorMessage` and `isShowingError` | `PomodoroViewModel.present(_:)` |
| Commands, ticks and scene reconciliation run one after another, so their side effects never interleave | `PomodoroViewModel.perform(_:)` queue |
| A command the cycle already outran (Stop or Pause right after the cycle ended) refreshes the state without an error | `PomodoroViewModel.run(_:)` |
| A failed save at a boundary shows one alert; the tick does not retry while it is shown | `tick()` |

## Background limitations

TaskTrack runs no background timer, enables no background mode for the Pomodoro and uses no `BGTaskScheduler`. What the user sees while the app is not running comes from work scheduled while it was.

| Situation | What happens | What does not happen |
|-----------|--------------|----------------------|
| Boundary passes while suspended or terminated | The scheduled notifications fire; the widget moves to its precomputed entry | No record is written until the next reconciliation, which closes it as `scheduled` |
| Live Activity at the end of a segment | The system countdown reaches zero and the activity turns stale | It does not move to the next segment until the app runs again |
| App reopened after several boundaries | One reconciliation closes them all, without duplicates, and reschedules only future notifications | Nothing restarts from the original duration |
| Notifications denied, Focus mode, summary | The timer, records, Live Activity and widget behave the same | Delivery is decided by iOS |
| Live Activities disabled or unsupported | Start, pause, resume and stop work | No Lock Screen or Dynamic Island content |
| Device clock moved | Backwards: no time is added and no boundary closes. Forwards: passed boundaries close | — |

## Tests

| Suite | Target | Tags |
|-------|--------|------|
| `PomodoroEngineTests` | `DomainTests` | `.domain`, `.pomodoro` |
| `StartPomodoroUseCaseTests` | `DomainTests` | `.domain`, `.useCase`, `.pomodoro` |
| `PauseResumePomodoroUseCaseTests` | `DomainTests` | `.domain`, `.useCase`, `.pomodoro` |
| `StopPomodoroUseCaseTests` | `DomainTests` | `.domain`, `.useCase`, `.pomodoro` |
| `ReconcilePomodoroUseCaseTests` | `DomainTests` | `.domain`, `.useCase`, `.pomodoro` |
| `FetchFocusStatisticsUseCaseTests` | `DomainTests` | `.domain`, `.useCase`, `.pomodoro` |
| `SwiftDataPomodoroRepositoryTests` | `DataTests` | `.data`, `.repository`, `.persistence`, `.pomodoro`, `.slow` |
| `PomodoroViewModelTests` | `TaskTrackTests` | `.presentation`, `.viewModel`, `.pomodoro` |

Time is injected: the use cases and `AppContainer` take `now: () -> Date`, and tests drive it with `FakeClock`. The ports are replaced by `FakePomodoroNotificationScheduler`, `FakePomodoroLiveActivityController` and `FakePomodoroWidgetPublisher`; `PomodoroFixture` builds sessions. See [[02-Development/03-Testing/Fakes|Fakes]].

> [!todo] Manual validation on a physical iPhone
> The Lock Screen Live Activity, the Dynamic Island, notification delivery and background behaviour are validated by hand on a device. No result of that validation is recorded yet.

Story: [[01-Business/01-UserStories/US-0004 Pomodoro focus timer|US-0004]], changed by [[01-Business/04-ChangeRequest/CR-0002 Pomodoro background engine and Live Activity|CR-0002]]. Back to [[02-Development/02-Features/_Index|Features]].
