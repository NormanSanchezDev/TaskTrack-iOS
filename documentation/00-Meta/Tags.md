---
title: "Tag taxonomy"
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
related:
  - "[[00-Meta/Conventions]]"
---

# Tag taxonomy

Tags are hierarchical (`group/value`). The tag pane shows them as a tree, and `.obsidian/graph.json` colours the graph by group.

| Group | Values | Used on |
|-------|--------|---------|
| `type/` | `moc`, `meta`, `user-story`, `bug`, `change-request`, `architecture`, `feature`, `testing`, `design-system`, `adr`, `guide`, `release`, `template` | Every note, matches the `type` property |
| `layer/` | `domain`, `data`, `shared`, `presentation`, `navigation`, `design-system`, `composition` | Technical notes |
| `feature/` | `home`, `tasks`, `projects`, `pomodoro`, `settings` | Feature notes, stories, bugs |
| `platform/` | `ios`, `watchos` | Notes that apply to one platform only |
| `status/` | Same values as the `status` property | Stories, bugs, change requests, ADRs |
| `priority/` | `critical`, `high`, `medium`, `low` | Stories, bugs, change requests |
| `bug/` | `external`, `internal` | Bugs |
| `scope/` | `home`, `meta` | Navigation notes |

## Graph colours

| Query | Colour meaning |
|-------|----------------|
| `tag:#type/adr` | Decisions |
| `tag:#type/user-story` | Business needs |
| `tag:#type/bug` | Defects |
| `tag:#layer/domain` | Domain layer |
| `tag:#layer/data` | Data layer |
| `tag:#layer/presentation` | Presentation layer |
| `tag:#type/feature` | Features |
| `tag:#type/testing` | Testing |
| `tag:#type/design-system` | Design System |
| `path:99-Templates` | Templates (hidden from the graph by default filter) |

## Swift Testing tags

Code tags are a different thing: they live in `Tag+TaskTrack.swift` and are documented in [[02-Development/03-Testing/Tags|Testing tags]].

Back to [[00-Meta/_Index|Meta]].
