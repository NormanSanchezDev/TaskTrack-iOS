---
title: "Projects"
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
  - projects
tags:
  - type/feature
  - feature/projects
  - layer/presentation
  - layer/domain
related:
  - "[[02-Development/01-Architecture/Domain-Layer]]"
---

# Projects

| Screen | View model | Use cases | Interactions |
|--------|------------|-----------|--------------|
| `ProjectListView` | `ProjectListViewModel` | `FetchProjects`, `CountProjectTasks`, `EnsureDefaultProject`, `DeleteProject` | Leading swipe Edit, trailing swipe Delete with confirmation dialog, `+` adds a project |
| `ProjectDetailView` | `ProjectDetailViewModel` | `FetchProject`, `FetchTasks`, `DeleteTask` | Task rows of the project, Edit project, Add task with `projectID` preset |
| `ProjectFormView` | `ProjectFormViewModel` | `FetchProject`, `SaveProject` | Name, colour from `ProjectColor.all`, emoji from `ProjectEmoji.all` |

## Rules

| Rule | Enforced by |
|------|-------------|
| Inbox always exists and is listed first | `EnsureDefaultProjectUseCase`, `FetchProjectsUseCase` |
| Inbox can't be deleted | `DeleteProjectUseCase` (`cannotDeleteDefaultProject`), shown as an alert |
| Deleting a project deletes its tasks | Cascade relationship in `ProjectEntity` |
| Name can't be blank; it is trimmed | `SaveProjectUseCase` |
| Each row shows the task count | `CountProjectTasksUseCase` → `ProjectSummary` |

```d2
direction: right
list: ProjectListView
detail: ProjectDetailView
form: ProjectFormView
taskform: TaskFormView
list -> detail: row tap
list -> form: + / Edit
detail -> form: Edit project
detail -> taskform: Add task (projectID)
```

Tests: `ProjectListViewModelTests`, `DeleteProjectUseCaseTests`, `SaveProjectUseCaseTests`, `SwiftDataProjectRepositoryTests`.

Back to [[02-Development/02-Features/_Index|Features]].
