---
title: "Test plans"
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
related:
  - "[[02-Development/03-Testing/Tags]]"
  - "[[02-Development/03-Testing/Strategy]]"
---

# Test plans

Files in `TestPlans/`, referenced by the shared schemes (`TestAction` → `TestPlans`).

| Plan | Scheme | Default | Targets | Filter | Coverage |
|------|--------|---------|---------|--------|----------|
| `TaskTrack-Unit` | TaskTrack | Yes | `TaskTrackTests` | — | On |
| `TaskTrack-Fast` | TaskTrack | No | `TaskTrackTests` | `skippedTags: slow` | Off |
| `TaskTrack-UI` | TaskTrack | No | `TaskTrackUITests` | — | Off |
| `TaskTrackWatch-Unit` | TaskTrackWatch Watch App | Yes | `TaskTrackWatch Watch AppTests` | — | On |
| `TaskTrackWatch-Fast` | TaskTrackWatch Watch App | No | `TaskTrackWatch Watch AppTests` | `skippedTags: slow` | Off |

## Format

```json
{
  "configurations": [{ "id": "…", "name": "Default", "options": {} }],
  "defaultOptions": { "codeCoverage": true },
  "testTargets": [
    {
      "parallelizable": true,
      "skippedTags": { "tags": ["slow"] },
      "target": {
        "containerPath": "container:TaskTrack.xcodeproj",
        "identifier": "D2E94B2330B7995800CDB69A",
        "name": "TaskTrackTests"
      }
    }
  ],
  "version": 1
}
```

## Limitation

Test plans in this project ignore the test targets of the local package, so `DomainTests` and `DataTests` run with `swift test`. The `-Fast` plans therefore skip nothing today: the only `slow` suites are in `DataTests`. The filter stays so app tests tagged `slow` later are skipped automatically.

| Check | Command |
|-------|---------|
| Plans of a scheme | `xcodebuild -showTestPlans -scheme TaskTrack` |

Template: `99-Templates/Test Plan`. Back to [[02-Development/03-Testing/_Index|Testing]].
