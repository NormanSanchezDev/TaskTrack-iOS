---
title: "Home"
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
feature:
  - home
tags:
  - type/feature
  - feature/home
  - layer/presentation
related:
  - "[[02-Development/01-Architecture/Navigation-Layer]]"
  - "[[02-Development/04-DesignSystem/_Index]]"
---

# Home

| Item | iOS | watchOS |
|------|-----|---------|
| View | `HomeView` (`Presentation/Features/Home/HomeView.swift`) | Home list with `HomeDestination` |
| View model | `HomeViewModel(navigate:)` exposes `HomeUIState` | — |
| Layout | Header `CardView` + two-column `LazyVGrid`, cells aligned to the top | `List` of destinations |

## Cards (iOS)

| Card id | Title key | Icon | Route |
|---------|-----------|------|-------|
| header | `home_title_card` | — | `.taskForm(taskID: nil, projectID: nil)` |
| `pomodoro` | `home_pomodoro_card_title` | `alarm` | `.pomodoro` |
| `tasks` | `home_todo_card_title` | `pencil.and.list.clipboard` | `.taskList` |
| `projects` | `home_projects_card_title` | `rectangle.stack` | `.projectList` |
| `settings` | `home_settings_title` | `gear` | `.settings` |

`CardModel` is `Identifiable` with a stable `id`, so `ForEach` keeps card identity across updates.

```d2
direction: right
home: HomeView
vm: HomeViewModel
router: AppRouter
home -> vm: reads uiState
vm -> router: "navigate(route) = router.push"
```

Back to [[02-Development/02-Features/_Index|Features]].
