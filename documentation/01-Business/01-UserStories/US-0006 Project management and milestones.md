---
title: "US-0006 Project management and milestones"
aliases:
  - Project Management & Milestones
type: user-story
status: done
created: 2026-12-02
updated: 2026-12-02
platform:
  - ios
  - watchos
layer: []
feature:
  - projects
  - pomodoro
tags:
  - type/user-story
  - feature/projects
  - feature/pomodoro
  - status/done
  - priority/high
related:
  - "[[02-Development/02-Features/Projects]]"
  - "[[02-Development/05-ADR/ADR-0008 Milestones as SwiftData relationship and computed project statistics]]"
  - "[[01-Business/01-UserStories/US-0003 Manage projects]]"
  - "[[01-Business/01-UserStories/US-0004 Pomodoro focus timer]]"
  - "[[01-Business/01-UserStories/_Index]]"
---

# US-0006 Project management and milestones

| Field | Value |
|-------|-------|
| Feature | [[02-Development/02-Features/Projects\|Projects]] |
| Platform | iOS (full); watchOS (description field and data preservation only) |
| Priority | high |
| Requested by | Norman Sánchez |
| Status | done |
| Extends | [[01-Business/01-UserStories/US-0003 Manage projects\|US-0003]] |
| Decision | [[02-Development/05-ADR/ADR-0008 Milestones as SwiftData relationship and computed project statistics\|ADR-0008]] |

## Story

As a user, I want to create projects with a name, description, colour, emoji and optional milestones, so that I can organise my work, define objectives and track progress through tasks and focused Pomodoro time.

A milestone is a meaningful outcome of a project, not a task: tasks are the actions that reach it. A task belongs to one project and, optionally, to one milestone of that project.

## Field rules

Text is trimmed of spaces and line breaks and counted in characters as the user sees them (`String.count`).

| Field | Required | Limit | Notes |
|-------|----------|-------|-------|
| Project name | Yes | 1–100 | Editable |
| Project description | Yes for new projects | 1–1000 | Multiline. Optional for the Inbox. Projects created before this story keep `""` until edited |
| Colour | Yes | `ProjectColor.all` | Light and dark |
| Emoji | Yes | `ProjectEmoji.all` | Shown next to the name |
| Milestone name | Yes | 1–100 | |
| Milestone description | No | 0–1000 | Empty is stored as no description |
| Milestone due date | No | — | Past dates are accepted |
| Milestone status | Yes | `pending`, `inProgress`, `completed`, `canceled` | New milestones start `pending` |

## Acceptance criteria

| ID | Given | When | Then |
|----|-------|------|------|
| AC-01 | I open New project | I enter a valid name and description, pick a colour and an emoji, and tap Save | The project is stored with those values, the form closes and the list shows it. Save stays disabled while a field is invalid or a save is running, and a second tap is ignored |
| AC-02 | The new project form has no milestones | I tap Save | The project is created with no milestones |
| AC-03 | I add several milestones (name, optional description, optional due date) and have a valid milestone still typed | I tap Save | The typed milestone is added, and the project and every milestone are stored in one write, each with the project's ID, status `pending` and the insertion order as position. An invalid typed milestone blocks Save |
| AC-04 | A store created before this story | The app opens it | Every project keeps its ID, name, colour, emoji, tasks and Pomodoro history; its description is empty, `updatedAt` equals `createdAt` and it has no milestones. Editing it then requires a description, except for the Inbox |
| AC-05 | A task is linked to a milestone | I open or save the task | It stays in the milestone's project. Saving a milestone of another project fails with "The milestone belongs to another project.", and changing the project in the task form resets the milestone to None |
| AC-06 | A completed focus session was recorded for a task | I open its project's detail | The session adds its focused time and one completed Pomodoro to the project the task is in now. A session whose task was deleted counts only for the project it was recorded in |
| AC-07 | The task of AC-06 belongs to a milestone | I open the project detail | The session adds its focused time to that milestone, once, and the milestone status does not change |
| AC-08 | Breaks and interrupted, canceled, active or paused focus sessions exist | I open the project detail | They add nothing to focused time or to completed Pomodoros |
| AC-09 | A project has 10 tasks and 4 are done | I open its detail | Task progress shows 40%. With no tasks it shows 0%. A milestone with 5 tasks and 3 done shows 60%, independently of its status |
| AC-10 | A project has tasks, milestones and focus history | I edit its name, description, colour or emoji and save | The changes are stored and shown app-wide; tasks, milestones and focus history are unchanged |
| AC-11 | A project has milestones | In its detail I edit, change the status of, reorder or delete a milestone | The change is stored. Positions are renumbered from 0 in one write. Deleting a milestone keeps its tasks in the project without a milestone and keeps their focus history. Completing a milestone stamps `completedAt`; leaving `completed` clears it |
| AC-12 | Projects, milestones, tasks and sessions are related | I save or delete any of them | Relationships stay consistent: deleting a project deletes its tasks and milestones, deleting a milestone only unlinks its tasks, sessions are never deleted, and a failed save of a project with milestones writes nothing. Milestone editing is disabled while the stored milestones are not loaded |

## Offline behaviour

| Operation | Works offline | Notes |
|-----------|---------------|-------|
| Create or edit a project with milestones | Yes | SwiftData store is the source of truth; the form closes only after the save succeeds, otherwise it stays open with the data and an alert |
| Add, edit, reorder, delete milestones | Yes | Each operation is one local write |
| Statistics | Yes | Computed from the local store on each load |

## Out of scope

| Item | Reason |
|------|--------|
| Milestones and statistics on watchOS | The watch only adds the description field and preserves `details` and `milestoneID` when editing |
| Widget and Live Activity changes | Not part of this story |
| New task statuses | A task is completed when its status is `done`; the status model is unchanged |
| Reassigning tasks to milestones from the project detail | Done only from the task form |
| Validating past due dates | Not required |

Back to [[01-Business/01-UserStories/_Index|User stories]].
