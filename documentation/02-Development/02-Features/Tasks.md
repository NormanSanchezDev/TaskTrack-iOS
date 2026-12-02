---
title: "Tasks"
aliases: []
type: feature
status: active
created: 2026-12-01
updated: 2026-12-02
platform:
  - ios
  - watchos
layer:
  - presentation
  - domain
feature:
  - tasks
tags:
  - type/feature
  - feature/tasks
  - layer/presentation
  - layer/domain
related:
  - "[[02-Development/01-Architecture/Data-Flow]]"
  - "[[02-Development/01-Architecture/Domain-Layer]]"
  - "[[02-Development/02-Features/Projects]]"
---

# Tasks

## Screens

| Screen | View model | Use cases | Interactions |
|--------|------------|-----------|--------------|
| `TaskListView` | `TaskListViewModel` | `FetchTasks`, `FetchProjects`, `DeleteTask` | Pull to refresh, swipe to delete, `+` opens the form, empty state "No tasks yet" |
| `TaskFormView` | `TaskFormViewModel` | `FetchTask`, `FetchProjects`, `EnsureDefaultProject`, `SaveTask`; iOS also `FetchMilestones` | Title, status, due date, assigned toggle, project picker; on iOS an optional Milestone picker under Project ("None" plus the project's milestones by position); Save disabled while `!canSave` |
| `TaskRows` / `TaskRow` | — (values and actions) | — | Shared by the list and the project detail |

## Rules

| Rule | Enforced by |
|------|-------------|
| Title can't be blank; it is trimmed | `canSave` in the view model, `SaveTaskUseCase` |
| Task must belong to an existing project | `SaveTaskUseCase` (`projectNotFound`) |
| A task's milestone must belong to its project | `SaveTaskUseCase` (`milestoneNotInProject`) |
| Changing the project resets the milestone to None | `TaskFormViewModel.projectID` `didSet` (iOS); `save()` clears it on watchOS |
| The milestone picker hides canceled milestones unless the task already has one | `TaskFormViewModel.selectableMilestones` (iOS) |
| Editing keeps fields the form doesn't show, such as `milestoneID` | The view models start from the stored task |
| New task defaults to the Inbox | `TaskFormViewModel.load()` with `EnsureDefaultProject` |
| Form loads once, so returning never resets edits | `hasLoaded` flag |
| List is sorted by due date | `FetchTasksUseCase` |
| The form closes only after saving | `save() -> Bool` |

```d2
direction: right
list: TaskListView
form: TaskFormView
list -> form: "+ / row tap (taskID)"
form -> list: dismiss after save
list -> list: swipe delete
```

Flow detail: [[02-Development/01-Architecture/Data-Flow|Data flow]]. Tests: `TaskFormViewModelTests`, `TaskListViewModelTests`, `SaveTaskUseCaseTests`, `FetchTasksUseCaseTests`.

Back to [[02-Development/02-Features/_Index|Features]].
