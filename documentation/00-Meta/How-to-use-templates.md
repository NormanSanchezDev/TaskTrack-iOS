---
title: "How to use templates"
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

# How to use templates

Templates live in `99-Templates` and use the core **Templates** plugin. The plugin is configured in `.obsidian/templates.json` with the folder `99-Templates` and the date format `YYYY-MM-DD`.

## Create a note from a template

```d2
direction: right
a: Create note in the right folder
b: "Command palette: Templates: Insert template"
c: Pick the template
d: Rename the file with the ID pattern
e: Fill every table and section
f: Link it from the folder _Index

a -> b -> c -> d -> e -> f
```

| Step | Action | Detail |
|------|--------|--------|
| 1 | Create an empty note in the target folder | `Cmd+N`, then move it, or right click the folder → New note |
| 2 | Insert the template | `Cmd+P` → **Templates: Insert template**. Suggested hotkey: `Cmd+Shift+T` (Settings → Hotkeys) |
| 3 | Pick the template | See the table below |
| 4 | Rename the note | Use the pattern from [[00-Meta/Conventions\|Conventions]], for example `US-0006 Share a project` |
| 5 | Fill it | `{{title}}` and `{{date}}` are replaced automatically; replace every `<…>` placeholder |
| 6 | Link it | Add a row to the folder `_Index` table |

## Which template to use

| I need to document… | Template | Folder |
|---------------------|----------|--------|
| Something the business needs | `User Story` | `01-Business/01-UserStories` |
| A defect reported from outside the team | `External Bug` | `01-Business/02-ExternalBugs` |
| A defect found by the team | `Internal Bug` | `01-Business/03-InternalBugs` |
| A change to existing behaviour or structure | `Change Request` | `01-Business/04-ChangeRequest` |
| A technical decision | `ADR` | `02-Development/05-ADR` |
| A feature (screens, view models, use cases) | `Feature` | `02-Development/02-Features` |
| A layer, module or cross-cutting concern | `Architecture Note` | `02-Development/01-Architecture` |
| A step-by-step procedure | `Guide` | `02-Development/06-Guides` |
| A version that ships | `Release Notes` | `03-Releases` |
| A new test plan | `Test Plan` | `02-Development/03-Testing` |

## Template variables

| Variable | Result |
|----------|--------|
| `{{title}}` | File name of the note |
| `{{date}}` | Today, `YYYY-MM-DD` |
| `{{time}}` | Now, `HH:mm` |

Back to [[00-Meta/_Index|Meta]].
