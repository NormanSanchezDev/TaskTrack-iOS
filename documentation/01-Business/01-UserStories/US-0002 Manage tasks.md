---
title: "US-0002 Manage tasks"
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
  - tasks
tags:
  - type/user-story
  - feature/tasks
  - status/done
  - priority/high
related:
  - "[[02-Development/02-Features/Tasks]]"
---

# US-0002 Manage tasks

| Field | Value |
|-------|-------|
| Feature | [[02-Development/02-Features/Tasks\|Tasks]] |
| Platform | ios, watchos |
| Priority | high |
| Status | done |

## Story

As a user, I want to create, edit and delete tasks with a status, due date and project, so I can track my work offline.

## Acceptance criteria

| ID | Given | When | Then |
|----|-------|------|------|
| AC1 | I am on the task list | I tap + | an empty form opens with the Inbox selected |
| AC2 | the title is blank or spaces | I look at Save | Save is disabled |
| AC3 | I typed "  Write tests  " | I save | the task is stored as "Write tests" and the form closes |
| AC4 | a task exists | I tap it | the form opens with its values |
| AC5 | a task exists | I swipe and delete it | it disappears from the list and the store |
| AC6 | there is no network | I do any of the above | it works the same |

Back to [[01-Business/01-UserStories/_Index|User stories]].
