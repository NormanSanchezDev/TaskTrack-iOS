---
title: "Tasks"
aliases: []
type: feature
status: active
created: 2026-12-01
updated: 2026-12-01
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
---

# Tasks

## Screens

| Screen | View model | Use cases | Interactions |
|--------|------------|-----------|--------------|
| `TaskListView` | `TaskListViewModel` | `FetchTasks`, `FetchProjects`, `DeleteTask` | Pull to refresh, swipe to delete, `+` opens the form, empty state "No tasks yet" |
| `TaskFormView` | `TaskFormViewModel` | `FetchTask`, `FetchProjects`, `EnsureDefaultProject`, `SaveTask` | Title, status, due date, assigned toggle, project picker; Save disabled while `!canSave` |
| `TaskRows` / `TaskRow` | — (values and actions) | — | Shared by the list and the project detail |

## Rules

| Rule | Enforced by |
|------|-------------|
| Title can't be blank; it is trimmed | `canSave` in the view model, `SaveTaskUseCase` |
| Task must belong to an existing project | `SaveTaskUseCase` (`projectNotFound`) |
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
