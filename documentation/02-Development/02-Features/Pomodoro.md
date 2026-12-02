---
title: "Pomodoro"
aliases: []
type: feature
status: active
created: 2026-12-01
updated: 2026-12-01
platform:
  - ios
layer:
  - presentation
feature:
  - pomodoro
tags:
  - type/feature
  - feature/pomodoro
  - layer/presentation
  - platform/ios
related:
  - "[[02-Development/01-Architecture/Navigation-Layer]]"
---

# Pomodoro

iOS only; watchOS shows `ComingSoonView`.

| Phase | Duration | Icon |
|-------|----------|------|
| `focus` | 25 min | `brain.head.profile` |
| `shortBreak` | 5 min | `cup.and.saucer` |
| `longBreak` | 15 min, after 4 focus sessions | `figure.walk` |

| Action | Effect |
|--------|--------|
| Start | Sets `endDate = now + remaining` |
| Pause | Freezes `remaining` |
| Reset | Restores the phase duration, stops |
| Skip | Moves to the next phase; counts a completed focus session |
| `tick()` | Recomputes `remaining` from the injected clock; finishing a phase advances it and stops |

```d2
direction: right
focus -> shortBreak: "session 1-3 done"
focus -> longBreak: "session 4 done"
shortBreak -> focus
longBreak -> focus
```

The clock is injected (`PomodoroViewModel(now:)`), so `PomodoroViewModelTests` advance time without waiting. `ContentView` keeps one instance alive so the timer survives navigation.

Back to [[02-Development/02-Features/_Index|Features]].
