---
title: "Data layer"
aliases: []
type: architecture
status: active
created: 2026-12-01
updated: 2026-12-01
platform:
  - ios
  - watchos
layer:
  - data
feature: []
tags:
  - type/architecture
  - layer/data
related:
  - "[[02-Development/01-Architecture/Domain-Layer]]"
  - "[[02-Development/01-Architecture/Dependency-Injection]]"
---

# Data layer

Location: `Packages/TaskTrackKit/Sources/Data`. The only module that imports SwiftData. Local-first: the on-device store is the source of truth and every operation works offline.

## Files

| Folder | Type | Visibility | Responsibility |
|--------|------|------------|----------------|
| `Persistence` | `PersistenceController` | public | `makeContainer(inMemory:)` builds the `ModelContainer` with both entities |
| `Persistence` | `TaskEntity` | internal | `@Model` for tasks |
| `Persistence` | `ProjectEntity` | internal | `@Model` for projects, `tasks` relationship with cascade delete |
| `Persistence` | `SampleData` | public | `seed(into:)` inserts Inbox, Personal and three tasks for previews |
| `Mappers` | `TaskMapper`, `ProjectMapper` | internal | Entity ↔ domain conversion |
| `Repositories` | `SwiftDataTaskRepository` | public | Implements `TaskRepository` on a `ModelContext` |
| `Repositories` | `SwiftDataProjectRepository` | public | Implements `ProjectRepository` on a `ModelContext` |

## Data model

```d2
direction: right
ProjectEntity: {
  shape: sql_table
  id: UUID {constraint: primary_key}
  name: String
  colorHex: String
  emoji: String
  isDefault: Bool
  createdAt: Date
}
TaskEntity: {
  shape: sql_table
  id: UUID {constraint: primary_key}
  title: String
  statusRaw: String
  dueDate: Date
  assignee: String?
  createdAt: Date
  project: ProjectEntity {constraint: foreign_key}
}
TaskEntity.project -> ProjectEntity.id: "many to one (cascade on project delete)"
```

## Repository behaviour

| Operation | Implementation detail |
|-----------|-----------------------|
| `save` | Fetches by `id`; updates the existing entity or inserts a new one; then `context.save()` |
| `delete(id:)` on projects | Deletes the `ProjectEntity`; SwiftData cascades to its `TaskEntity` rows |
| `fetchAll(projectID:)` | Predicate on the related project ID when not `nil` |
| `fetchDefault` | Predicate `isDefault == true` |
| Errors | SwiftData errors propagate to the use case and then to the view model, which shows them |

## Store lifetime

`AppContainer` keeps the `ModelContainer` alive for the whole app. The repositories only hold `mainContext`, and a context stops working once its container is released (see [[01-Business/03-InternalBugs/IB-0003 ModelContainer released at launch|IB-0003]]).

| Factory | Store | Use |
|---------|-------|-----|
| `AppContainer.live()` | On disk | App |
| `AppContainer.inMemory()` | Memory | Integration tests |
| `AppContainer.preview()` | Memory + `SampleData` | `#Preview` |

Tests: `DataTests` (tag `slow`), see [[02-Development/03-Testing/Strategy|Testing strategy]]. Back to [[02-Development/01-Architecture/_Index|Architecture]].
