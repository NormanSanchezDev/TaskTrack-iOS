---
title: "IB-0003 ModelContainer released at launch"
aliases: []
type: bug
status: fixed
created: 2026-12-01
updated: 2026-12-01
platform:
  - ios
  - watchos
layer: []
feature: []
tags:
  - type/bug
  - bug/internal
  - priority/critical
  - status/fixed
related:
  - "[[02-Development/01-Architecture/Dependency-Injection]]"
  - "[[02-Development/01-Architecture/Data-Layer]]"
  - "[[01-Business/03-InternalBugs/_Index]]"
---

# IB-0003 ModelContainer released at launch

| Field | Value |
|-------|-------|
| Found | 2026-12-01, during [[01-Business/04-ChangeRequest/CR-0001 MVVM Clean refactor\|CR-0001]] |
| Severity | critical |
| Status | fixed |

## Symptom

The app crashed at launch (`EXC_BREAKPOINT` in SwiftData), and every Xcode test run failed with "The test runner crashed before establishing connection".

## Stack

| Frame | Module |
|-------|--------|
| SwiftData internals | SwiftData |
| `SwiftDataProjectRepository.fetchDefault()` | Data |
| `DefaultEnsureDefaultProjectUseCase.callAsFunction()` | Domain |
| `ViewModelFactory.ensureDefaultProject()` | App |
| `ContentView.body` `.task` | App |

## Cause

`AppContainer.init(modelContainer:)` built the repositories with `modelContainer.mainContext` but did not keep the `ModelContainer`. It was released after `live()` returned, and the context could no longer fetch.

## Fix

`AppContainer` stores `private let modelContainer: ModelContainer?` and assigns it in `init(modelContainer:)`, in both apps.

## Verification

| Check | Result |
|-------|--------|
| App launches on iPhone Air simulator | OK |
| `TaskTrack-Unit` | 13 passed |
| `TaskTrackWatch-Unit` | 3 passed |

Back to [[01-Business/03-InternalBugs/_Index|Internal bugs]].
