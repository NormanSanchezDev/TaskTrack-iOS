---
title: "Presentation layer"
aliases: []
type: architecture
status: active
created: 2026-12-01
updated: 2026-12-02
platform:
  - ios
  - watchos
layer:
  - presentation
feature: []
tags:
  - type/architecture
  - layer/presentation
related:
  - "[[02-Development/01-Architecture/Dependency-Injection]]"
  - "[[02-Development/02-Features/_Index]]"
  - "[[02-Development/02-Features/Projects]]"
---

# Presentation layer

Location: `<Target>/Presentation/Features/<Feature>`. One folder per feature, one type per file.

## Screen anatomy

```d2
direction: right
view: XxxView {shape: rectangle}
vm: XxxViewModel {shape: rectangle}
uc: any XxxUseCase {shape: hexagon}
view -> vm: "@State, actions (await vm.load())"
vm -> view: "private(set) state (Observation)"
vm -> uc: callAsFunction
uc -> vm: entities / DomainError
```

| Rule | Detail |
|------|--------|
| View owns its view model | `@State private var viewModel: XxxViewModel`, set in `init(viewModel:)` |
| Async work | `.task { await viewModel.load() }`, never in `init` or `body` |
| State | `private(set) var`; only bindable inputs (form fields, `isShowingError`) are `var` |
| Errors | `errorMessage` + `isShowingError`, shown with `.alert` |
| Dependencies | Use case protocols (`any FetchTasksUseCase`) injected in `init` |
| Imports | `Domain`, `Foundation`; `SwiftUI` only if a SwiftUI type is needed (for example `LocalizedStringKey`) |
| Previews | Every view has `#Preview` built with `ViewModelFactory.preview()` |
| Tokens | Colours, fonts, spacing and radii from `theme`; no literals |

## View models per platform

| View model | iOS | watchOS | Use cases |
|------------|-----|---------|-----------|
| `HomeViewModel` | Yes | — (Home is a static list) | — (navigation closure) |
| `TaskListViewModel` | Yes | Yes | `FetchTasks`, `FetchProjects`, `DeleteTask` |
| `TaskFormViewModel` | Yes | Yes | `FetchTask`, `FetchProjects`, `EnsureDefaultProject`, `SaveTask`; iOS also `FetchMilestones` |
| `ProjectListViewModel` | Yes | Yes | `FetchProjects`, `CountProjectTasks`, `EnsureDefaultProject`, `DeleteProject` |
| `ProjectDetailViewModel` | Yes | Yes | `FetchProject`, `FetchTasks`, `DeleteTask`; iOS also `FetchProjectStatistics`, `SaveMilestones`, `DeleteMilestone` |
| `ProjectFormViewModel` | Yes | Yes | `FetchProject`, `SaveProject` (iOS also saves the first milestones with the project) |
| `PomodoroViewModel` | Yes | — (Coming soon) | `StartPomodoro`, `PausePomodoro`, `ResumePomodoro`, `StopPomodoro`, `ReconcilePomodoro`, `FetchTasks`, `FetchProjects`, clock closure |

## Form and edit state

| Pattern | Where | Detail |
|---------|-------|--------|
| Field errors after touch | iOS `ProjectFormViewModel` | `isNameTouched` / `isDetailsTouched` gate `nameError` and `detailsError`; `canSave` always uses `ProjectValidation` |
| Stable new ID | `ProjectFormViewModel` (both apps) | `draftID` is generated once, so a retried creation upserts the same project |
| Duplicate tap guard | Project and task form view models | `save()` returns `false` while `isSaving` |
| Preserve hidden fields | Project and task form view models (both apps) | Saving starts from the stored entity, so `details` and `milestoneID` survive a form that doesn't show them |
| Value draft | iOS `MilestoneDraft` | `struct` with the typed milestone; added on Save if valid, blocks Save if invalid |
| Own edit mode | iOS `ProjectDetailView` | `@State EditMode` injected with `.environment(\.editMode, …)`; leaves edit mode when the last milestone is gone |
| Block stale edits | iOS `ProjectDetailViewModel` | `hasCurrentMilestones` is `false` until a reload succeeds; `canEditMilestones` also waits for `isSavingMilestones` |

Feature details: [[02-Development/02-Features/_Index|Features]]. Back to [[02-Development/01-Architecture/_Index|Architecture]].
