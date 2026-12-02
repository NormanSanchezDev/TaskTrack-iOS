---
title: "Glossary"
aliases: []
type: meta
status: active
created: 2026-12-01
updated: 2026-12-01
platform: []
layer: []
feature: []
tags:
  - type/meta
  - scope/meta
related: []
---

# Glossary

| Term | Meaning | Where |
|------|---------|-------|
| Inbox | Default project. Created on first launch, can't be deleted, receives tasks without a project | `Project.inboxName`, `EnsureDefaultProjectUseCase` |
| Task | Unit of work with title, status, due date, assignee and project | `TaskItem` |
| Project | Group of tasks with name, colour and emoji | `Project` |
| Status | Stage of a task: Backlog, To do, In progress, Review, Done | `TaskStatus` |
| Use case | One business operation behind a protocol, called with `callAsFunction` | `Domain/UseCases` |
| Repository | Storage contract in Domain, implemented with SwiftData in Data | `TaskRepository`, `ProjectRepository` |
| AppContainer | Composition root of each app; owns repositories and use cases | `App/DI/AppContainer.swift` |
| ViewModelFactory | Builds view models from the container's use cases | `App/DI/ViewModelFactory.swift` |
| Route | Destination in the navigation stack | `AppRoute` |
| Local-first | The on-device store is the source of truth; everything works offline | [[02-Development/01-Architecture/Data-Layer\|Data layer]] |
| Liquid Glass | System material used for cards and controls | `ttGlass` modifier |
| Token | Named design value: colour, font, spacing, radius | `TTTheme` |
| Pomodoro | 25 minute focus sessions with short and long breaks | `PomodoroViewModel` |
| Test plan | Xcode configuration that selects test targets and tags | `TestPlans/*.xctestplan` |
| MOC | Map of content: an `_Index` note that lists and links a folder | Every `_Index.md` |

Back to [[00-Meta/_Index|Meta]].
