---
title: "Fakes"
aliases: []
type: testing
status: active
created: 2026-12-01
updated: 2026-12-02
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
| `FakeProjectRepository` | `ProjectRepository` | `projects`, `milestones` (written by `save(_:milestones:)`, which replaces the project's set), `saveCount`; `failsOnSave` forces an error | `init(projects: [Project] = [])` |
| `FakeMilestoneRepository` | `MilestoneRepository` | `milestones: [UUID: Milestone]`, `saveCount`; `failsOnSave` forces an error. With a `FakeTaskRepository`, `delete(id:keeping:)` clears `milestoneID` on its tasks like SwiftData's nullify | `init(milestones: [Milestone] = [], tasks: FakeTaskRepository? = nil)` |
| `FakePomodoroRepository` | `PomodoroRepository` | `sessions`, `saveCount`; `failsOnSave` forces an error; `failsOnFetch` makes `fetchSessions(projectID:taskIDs:)` throw; same upsert rules as SwiftData | `init(sessions: [PomodoroSession] = [])` |
| `FakePomodoroNotificationScheduler` | `PomodoroNotificationScheduling` | `pending`, `scheduledIdentifiers`, `authorizationRequestCount` | `init(isAuthorized: Bool = true)` |
| `FakePomodoroLiveActivityController` | `PomodoroLiveActivityControlling` | `current`, `shown`, `endCount`; `mode` simulates unsupported or failing activities | `init(mode: Mode = .supported)` |
| `FakePomodoroWidgetPublisher` | `PomodoroWidgetPublishing` | `published`, `latest` | `init()` |
| `FakeClock` | — | `date`, `advance(by:)`, `now()`; negative intervals move it backwards | `init(date:)` |

| Rule | Reason |
|------|--------|
| Fakes keep state in dictionaries that tests read directly | Tests assert on stored state, not on calls |
| No SwiftData in view model tests | Fast and deterministic |
| Use `AppContainer(taskRepository:projectRepository:milestoneRepository:pomodoroRepository:)` with fakes (watchOS: `AppContainer(taskRepository:projectRepository:milestoneRepository:)`); pass the port fakes and `now: clock.now` when the test needs them | Tests the real factory wiring |
| The project fake does not cascade to tasks; it only drops the project's milestones on delete | Cascade is a Data rule, tested in `SwiftDataProjectRepositoryTests` |

Back to [[02-Development/03-Testing/_Index|Testing]].
