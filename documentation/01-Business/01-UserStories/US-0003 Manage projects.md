---
title: "US-0003 Manage projects"
aliases: []
type: user-story
status: done
created: 2026-12-01
updated: 2026-12-02
platform:
  - ios
  - watchos
layer: []
feature:
  - projects
tags:
  - type/user-story
  - feature/projects
  - status/done
  - priority/high
related:
  - "[[02-Development/02-Features/Projects]]"
  - "[[01-Business/01-UserStories/US-0006 Project management and milestones]]"
---

# US-0003 Manage projects

| Field | Value |
|-------|-------|
| Feature | [[02-Development/02-Features/Projects\|Projects]] |
| Platform | ios, watchos |
| Priority | high |
| Status | done |
| Extended by | [[01-Business/01-UserStories/US-0006 Project management and milestones\|US-0006]] |

## Story

As a user, I want to group tasks into projects with a colour and emoji, so I can separate areas of my life.

## Acceptance criteria

| ID | Given | When | Then |
|----|-------|------|------|
| AC1 | the app launches for the first time | I open Projects | the Inbox exists and is listed first |
| AC2 | I create a project | I pick a name, colour and emoji | it appears in the list with its task count |
| AC3 | a project has tasks | I delete it and confirm | the project and its tasks are deleted |
| AC4 | I try to delete the Inbox | I confirm | an alert says "Inbox can't be deleted." and it stays |
| AC5 | I open a project | I tap Add task | the form opens with that project selected |

> [!info] Extended by US-0006
> [[01-Business/01-UserStories/US-0006 Project management and milestones|US-0006]] adds a required description to AC2 (except for the Inbox), milestones, and progress and focus statistics in the project detail. Deleting a project (AC3) now also deletes its milestones; its Pomodoro history is kept.

Back to [[01-Business/01-UserStories/_Index|User stories]].
