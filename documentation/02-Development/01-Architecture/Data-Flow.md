---
title: "Data flow"
aliases: []
type: architecture
status: active
created: 2026-12-01
updated: 2026-12-01
platform:
  - ios
  - watchos
layer:
  - presentation
  - domain
  - data
feature:
  - tasks
tags:
  - type/architecture
  - layer/presentation
  - layer/domain
  - layer/data
related:
  - "[[02-Development/02-Features/Tasks]]"
---

# Data flow

Example: the user saves a new task.

```d2
shape: sequence_diagram
user: User
view: TaskFormView
vm: TaskFormViewModel
uc: DefaultSaveTaskUseCase
pr: ProjectRepository
tr: TaskRepository
store: SwiftData store

user -> view: tap Save
view -> vm: "await save()"
vm -> uc: "saveTask(task)"
uc -> uc: trim title, reject empty
uc -> pr: "fetch(id: projectID)"
pr -> store: fetch ProjectEntity
store -> pr: entity
pr -> uc: Project
uc -> tr: "save(task)"
tr -> store: insert TaskEntity, save()
store -> tr: ok
tr -> uc: ok
uc -> vm: ok
vm -> view: "true: dismiss"
```

| Step | Layer | Failure | What the user sees |
|------|-------|---------|--------------------|
| Validate title | Domain | `DomainError.emptyName` | Save button disabled; if bypassed, alert "Couldn't save" |
| Check project | Domain → Data | `DomainError.projectNotFound` | Alert, form stays open with the input |
| Persist | Data | SwiftData error | Alert, form stays open with the input |
| Confirm | Presentation | — | Form closes only after the store saved |

This is the local-first rule: confirm in the UI only after persisting, and keep the input recoverable on failure.

Back to [[02-Development/01-Architecture/_Index|Architecture]].
