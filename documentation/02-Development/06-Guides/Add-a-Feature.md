---
title: "Add a feature"
aliases: []
type: guide
status: active
created: 2026-12-01
updated: 2026-12-01
platform:
  - ios
  - watchos
layer:
  - presentation
feature: []
tags:
  - type/guide
  - layer/presentation
related: []
---

# Add a feature

| Step | Action | Location |
|------|--------|----------|
| 1 | Write or link the user story | `01-Business/01-UserStories` |
| 2 | Add the use cases it needs | [[02-Development/06-Guides/Add-a-Use-Case\|Add a use case]] |
| 3 | Add the route | `Navigation/AppRoute.swift` and a case in `RouteDestination` |
| 4 | Create the view model | `Presentation/Features/<Feature>/XxxViewModel.swift`, `@Observable final class`, use case protocols in `init` |
| 5 | Add the factory method | `App/DI/ViewModelFactory.swift`: `makeXxxViewModel(…)` |
| 6 | Create the view | `Presentation/Features/<Feature>/XxxView.swift`, tokens only, `.task { await viewModel.load() }`, `#Preview` with `ViewModelFactory.preview()` |
| 7 | Test the view model | `<Target>Tests/Presentation/Features/<Feature>/XxxViewModelTests.swift`, `@MainActor @Suite(…, .tags(.presentation, .viewModel, …))` |
| 8 | Document | `02-Development/02-Features/<Feature>.md` from the `Feature` template |

```d2
direction: right
story: User story
uc: Use cases
route: AppRoute
vm: ViewModel
factory: ViewModelFactory
view: View
tests: Tests
doc: Feature note
story -> uc -> vm
route -> view
factory -> vm
vm -> view
vm -> tests
view -> doc
```

Back to [[02-Development/06-Guides/_Index|Guides]].
