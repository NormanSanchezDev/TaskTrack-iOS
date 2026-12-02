---
title: "US-0001 Home dashboard"
aliases: []
type: user-story
status: done
created: 2026-12-01
updated: 2026-12-01
platform:
  - ios
  - watchos
layer: []
feature:
  - home
tags:
  - type/user-story
  - feature/home
  - status/done
  - priority/high
related:
  - "[[02-Development/02-Features/Home]]"
---

# US-0001 Home dashboard

| Field | Value |
|-------|-------|
| Feature | [[02-Development/02-Features/Home\|Home]] |
| Platform | ios, watchos |
| Priority | high |
| Status | done |

## Story

As a user, I want a home screen with shortcuts to every area, so I can reach tasks, projects and focus mode in one tap.

## Acceptance criteria

| ID | Given | When | Then |
|----|-------|------|------|
| AC1 | the app is open | I look at Home on iOS | I see a header card to add a task and cards for Pomodoro, Tasks, Projects and Settings |
| AC2 | Home is shown | I tap a card | the matching screen opens |
| AC3 | the app is open | I look at Home on watchOS | I see a list of the same destinations |
| AC4 | a setting is not available yet | I open it | a "Coming soon" screen explains it |

Back to [[01-Business/01-UserStories/_Index|User stories]].
