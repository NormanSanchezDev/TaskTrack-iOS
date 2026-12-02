---
title: "{{title}}"
aliases: []
type: testing
status: active
created: {{date}}
updated: {{date}}
platform:
  - ios
layer: []
feature: []
tags:
  - type/testing
related: []
---

# {{title}}

| Field | Value |
|-------|-------|
| File | `TestPlans/<Name>.xctestplan` |
| Scheme | <TaskTrack / TaskTrackWatch Watch App> |
| Default | <yes / no> |

## Targets

| Target | Selected tags | Skipped tags | Parallel |
|--------|---------------|--------------|----------|
| `<Target>` | <tags or —> | <tags or —> | <yes / no> |

## Options

| Option | Value |
|--------|-------|
| Code coverage | <on / off> |

## Command

`rtk proxy xcodebuild test -scheme <Scheme> -testPlan <Name> -destination '<destination>'`

Back to [[02-Development/03-Testing/Test-Plans|Test plans]].
