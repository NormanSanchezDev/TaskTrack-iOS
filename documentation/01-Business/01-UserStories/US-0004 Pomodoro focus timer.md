---
title: "US-0004 Pomodoro focus timer"
aliases: []
type: user-story
status: done
created: 2026-12-01
updated: 2026-12-02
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
  - "[[01-Business/04-ChangeRequest/CR-0002 Pomodoro background engine and Live Activity]]"
---

# US-0004 Pomodoro focus timer

| Field | Value |
|-------|-------|
| Feature | [[02-Development/02-Features/Pomodoro\|Pomodoro]] |
| Platform | ios |
| Priority | high |
| Status | done |
| Changed by | [[01-Business/04-ChangeRequest/CR-0002 Pomodoro background engine and Live Activity\|CR-0002]] |

## Story

As a user, I want a Pomodoro timer, so I can work in focused 25 minute sessions with breaks.

## Acceptance criteria

| ID | Given | When | Then |
|----|-------|------|------|
| AC1 | the timer is idle | I tap Start | a 25:00 focus countdown starts |
| AC2 | the timer is running | I tap Pause | the remaining time freezes |
| AC3 | a focus session ends | — | ~~a 5 minute short break is ready~~ Superseded by CR-0002: the 5 minute break starts automatically |
| AC4 | the fourth focus session ends | — | ~~a 15 minute long break is ready~~ Superseded by CR-0002: a 20 minute long break starts automatically |
| AC5 | the timer is running | I navigate to another screen and back | the countdown kept running |

> [!info] Changed by CR-0002
> AC3 and AC4 describe the behaviour delivered first. [[01-Business/04-ChangeRequest/CR-0002 Pomodoro background engine and Live Activity|CR-0002]] replaces them: each phase starts the next one automatically and the long break lasts 20 minutes. The change request holds the current acceptance criteria, including timing across suspension and termination.

Back to [[01-Business/01-UserStories/_Index|User stories]].
