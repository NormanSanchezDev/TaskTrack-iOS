---
title: "Tooling"
aliases: []
type: guide
status: active
created: 2026-12-01
updated: 2026-12-01
platform:
  - ios
  - watchos
layer: []
feature: []
tags:
  - type/guide
related: []
---

# Tooling

| Tool | Purpose | Examples |
|------|---------|----------|
| `rtk` | Token-efficient wrapper for shell commands; prefix every command | `rtk git status`, `rtk grep -rn "ttThemeApp" TaskTrack`, `rtk proxy xcodebuild …` |
| `graphify` | Knowledge graph of the code in `graphify-out/` | `rtk proxy graphify query "how is TaskListViewModel built?"`, `rtk proxy graphify affected "TTTheme"`, `rtk proxy graphify update .` |
| `d2` | Diagram CLI used to validate vault diagrams | `d2 diagram.d2 out.svg` |
| Obsidian D2 plugin | Renders `d2` blocks in the vault | `.obsidian/plugins/d2-obsidian` |

Back to [[02-Development/06-Guides/_Index|Guides]].
