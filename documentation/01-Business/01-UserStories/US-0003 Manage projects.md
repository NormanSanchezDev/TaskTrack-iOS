---
title: "US-0003 Manage projects"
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
  - projects
tags:
  - type/user-story
  - feature/projects
  - status/done
  - priority/high
related:
  - "[[02-Development/02-Features/Projects]]"
---

# US-0003 Manage projects

| Field | Value |
|-------|-------|
| Feature | [[02-Development/02-Features/Projects\|Projects]] |
| Platform | ios, watchos |
| Priority | high |
| Status | done |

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

Back to [[01-Business/01-UserStories/_Index|User stories]].
