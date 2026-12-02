---
title: "US-0004 Pomodoro focus timer"
aliases: []
type: user-story
status: done
created: 2026-12-01
updated: 2026-12-01
platform:
  - ios
layer: []
feature:
  - pomodoro
tags:
  - type/user-story
  - feature/pomodoro
  - status/done
  - priority/high
related:
  - "[[02-Development/02-Features/Pomodoro]]"
---

# US-0004 Pomodoro focus timer

| Field | Value |
|-------|-------|
| Feature | [[02-Development/02-Features/Pomodoro\|Pomodoro]] |
| Platform | ios |
| Priority | high |
| Status | done |

## Story

As a user, I want a Pomodoro timer, so I can work in focused 25 minute sessions with breaks.

## Acceptance criteria

| ID | Given | When | Then |
|----|-------|------|------|
| AC1 | the timer is idle | I tap Start | a 25:00 focus countdown starts |
| AC2 | the timer is running | I tap Pause | the remaining time freezes |
| AC3 | a focus session ends | — | a 5 minute short break is ready |
| AC4 | the fourth focus session ends | — | a 15 minute long break is ready |
| AC5 | the timer is running | I navigate to another screen and back | the countdown kept running |

Back to [[01-Business/01-UserStories/_Index|User stories]].
