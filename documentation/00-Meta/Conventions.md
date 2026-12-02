---
title: "Vault conventions"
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
  - "[[00-Meta/Tags]]"
  - "[[00-Meta/How-to-use-templates]]"
---

# Vault conventions

## File names

| Note kind | Pattern | Example |
|-----------|---------|---------|
| Index (map of content) | `_Index.md` in each folder | `02-Development/03-Testing/_Index.md` |
| User story | `US-NNNN Title.md` | `US-0002 Manage tasks.md` |
| External bug | `EB-NNNN Title.md` | `EB-0001 Task disappears after editing.md` |
| Internal bug | `IB-NNNN Title.md` | `IB-0003 ModelContainer released at launch.md` |
| Change request | `CR-NNNN Title.md` | `CR-0001 MVVM Clean refactor.md` |
| ADR | `ADR-NNNN Title.md` | `ADR-0002 Local Swift package for layers.md` |
| Release | `Release-X.Y.Z.md` | `Release-0.1.0.md` |
| Everything else | `Title-With-Dashes.md` | `Dependency-Injection.md` |

Numbers are never reused. A rejected or obsolete note keeps its number and changes its `status`.

## Frontmatter

Every note starts with the same properties, so Obsidian Properties and Bases can filter them.

| Property | Type | Values | Required |
|----------|------|--------|----------|
| `title` | text | Human readable title | Yes |
| `aliases` | list | Other names used in links | No |
| `type` | text | `moc`, `meta`, `user-story`, `bug`, `change-request`, `architecture`, `feature`, `testing`, `design-system`, `adr`, `guide`, `release`, `template` | Yes |
| `status` | text | See status table | Yes |
| `created` | date | `YYYY-MM-DD` | Yes |
| `updated` | date | `YYYY-MM-DD`, changed on every edit | Yes |
| `platform` | list | `ios`, `watchos` | Yes, empty for meta notes |
| `layer` | list | `domain`, `data`, `shared`, `presentation`, `navigation`, `design-system`, `composition` | When technical |
| `feature` | list | `home`, `tasks`, `projects`, `pomodoro`, `settings` | When it belongs to a feature |
| `tags` | list | Hierarchical tags, see [[00-Meta/Tags\|Tags]] | Yes |
| `related` | list | Wikilinks to related notes | Yes when relations exist |

### Status values

| Type | Allowed status flow |
|------|---------------------|
| User story | `draft` → `ready` → `in-progress` → `done` (or `rejected`) |
| Bug | `reported` → `triaged` → `in-progress` → `fixed` → `verified` (or `wont-fix`) |
| Change request | `proposed` → `approved` → `in-progress` → `done` (or `rejected`) |
| ADR | `proposed` → `accepted` → `superseded` / `deprecated` |
| Technical notes | `active` or `outdated` |

## Linking

| Rule | Reason |
|------|--------|
| Link with the full path from the vault root: `[[02-Development/05-ADR/ADR-0003 Manual dependency injection\|ADR-0003]]` | Several notes are called `_Index`; full paths never resolve to the wrong note |
| Every note links back to its folder `_Index` | Keeps the graph connected and gives readers a way back |
| Every note lists related notes in `related` | Properties panel and graph show the relation even without reading the body |
| Code is referenced by repository path in backticks: `Packages/TaskTrackKit/Sources/Domain` | Paths can be searched with `rtk grep` and opened in Xcode |

## Writing style

| Do | Avoid |
|----|-------|
| Tables for facts: inputs, outputs, errors, tokens, files | Long paragraphs that hide facts |
| D2 diagrams for structure and flow | Images of diagrams that can't be edited |
| One idea per section, headings that say what the section answers | "Summary", "Overview of the overview" or "TL;DR" sections |
| Present tense and active voice | Future plans written as if they were done |
| English for notes, matching code identifiers | Mixing languages inside a note |

## Diagrams

Diagrams are fenced code blocks with the `d2` language. The D2 plugin renders them; the D2 CLI validates them.

| Rule | Example |
|------|---------|
| Use `direction: right` for flows, `down` for layers | Layer diagrams read top to bottom |
| Name shapes after real types or folders | `vm: TaskListViewModel` |
| Label every edge with the relation | `vm -> uc: calls` |
| Validate before committing | `d2 fmt` / `d2 file.d2 out.svg` on the extracted block |

Back to [[00-Meta/_Index|Meta]].
