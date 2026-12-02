---
title: "Fakes"
aliases: []
type: testing
status: active
created: 2026-12-01
updated: 2026-12-01
platform:
  - ios
  - watchos
layer: []
feature: []
tags:
  - type/testing
related: []
---

# Fakes

Location: `Packages/TaskTrackKit/Tests/TestSupport/Fakes`, product `TestSupport`, linked by both app test targets.

| Fake | Implements | Storage | Init |
|------|------------|---------|------|
| `FakeTaskRepository` | `TaskRepository` | `public var tasks: [UUID: TaskItem]` | `init(tasks: [TaskItem] = [])` |
| `FakeProjectRepository` | `ProjectRepository` | `public var projects: [UUID: Project]` | `init(projects: [Project] = [])` |

| Rule | Reason |
|------|--------|
| Fakes keep state in dictionaries that tests read directly | Tests assert on stored state, not on calls |
| No SwiftData in view model tests | Fast and deterministic |
| Use `AppContainer(taskRepository:projectRepository:)` with fakes | Tests the real factory wiring |
| The project fake does not cascade to tasks | Cascade is a Data rule, tested in `SwiftDataProjectRepositoryTests` |

Back to [[02-Development/03-Testing/_Index|Testing]].
