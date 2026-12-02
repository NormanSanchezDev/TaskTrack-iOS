---
title: "TaskTrack Documentation"
aliases:
  - Home
  - Documentation home
type: moc
status: active
created: 2026-12-01
updated: 2026-12-01
platform:
  - ios
  - watchos
layer: []
feature: []
tags:
  - type/moc
  - scope/home
related: []
---

# TaskTrack Documentation

TaskTrack is a local-first task manager for iOS and watchOS built with SwiftUI and SwiftData. This vault is the formal documentation of the product, the code base and the way the team works. Every note is linked, tagged and created from a template, so the graph view works as a map of the project.

## How to navigate this vault

| Goal | Start here | What you find |
|------|------------|---------------|
| Understand the product | [[01-Business/_Index\|Business]] | User stories, bugs and change requests |
| Understand the code | [[02-Development/01-Architecture/_Index\|Architecture]] | Layers, modules, dependency injection, data flow |
| Work on a feature | [[02-Development/02-Features/_Index\|Features]] | Screens, view models, use cases and rules per feature |
| Write or run tests | [[02-Development/03-Testing/_Index\|Testing]] | Swift Testing conventions, tags, test plans, fakes |
| Build UI | [[02-Development/04-DesignSystem/_Index\|Design System]] | Tokens, Liquid Glass surfaces, components |
| Know why something is the way it is | [[02-Development/05-ADR/_Index\|Decisions (ADR)]] | Architecture decision records |
| Do a common task step by step | [[02-Development/06-Guides/_Index\|Guides]] | Add a feature, add a use case, run tests, tooling |
| Ship | [[03-Releases/_Index\|Releases]] | Release notes per version |
| Write a new note | [[00-Meta/How-to-use-templates\|How to use templates]] | Templates and the rules every note follows |

## Vault map

```d2
direction: right
home: README {shape: page}
meta: 00-Meta {shape: package}
business: 01-Business {shape: package}
dev: 02-Development {shape: package}
releases: 03-Releases {shape: package}
templates: 99-Templates {shape: package}

home -> meta: conventions, tags
home -> business: what and why
home -> dev: how
home -> releases: when
templates -> business: user story, bug, change request
templates -> dev: feature, ADR, guide, architecture note
templates -> releases: release notes

business.us: User Stories
business.eb: External Bugs
business.ib: Internal Bugs
business.cr: Change Requests

dev.arch: Architecture
dev.feat: Features
dev.test: Testing
dev.ds: Design System
dev.adr: ADR
dev.guides: Guides

business.us -> dev.feat: implemented by
business.cr -> dev.adr: may produce
dev.adr -> dev.arch: shapes
```

## Folder structure

| Folder | Purpose | Index |
|--------|---------|-------|
| `00-Meta` | Conventions of the vault: frontmatter, tags, templates, glossary | [[00-Meta/_Index\|Meta]] |
| `01-Business/01-UserStories` | What the business needs, written as user stories with acceptance criteria | [[01-Business/01-UserStories/_Index\|User Stories]] |
| `01-Business/02-ExternalBugs` | Defects reported by users or stakeholders | [[01-Business/02-ExternalBugs/_Index\|External Bugs]] |
| `01-Business/03-InternalBugs` | Defects found by the team during development | [[01-Business/03-InternalBugs/_Index\|Internal Bugs]] |
| `01-Business/04-ChangeRequest` | Changes to existing behaviour or structure | [[01-Business/04-ChangeRequest/_Index\|Change Requests]] |
| `02-Development` | Technical documentation | [[02-Development/_Index\|Development]] |
| `03-Releases` | Release notes | [[03-Releases/_Index\|Releases]] |
| `99-Templates` | Templates used by the core Templates plugin | [[00-Meta/How-to-use-templates\|How to use templates]] |
| `assets` | Images and attachments referenced by notes | — |

## Principle

The vault follows **Keep it simple, but significant**: when something needs explaining, explain it clearly, with tables for facts and D2 diagrams for structure and flow. Notes are complete: no summary sections, no placeholders left unfilled.

## Required setup

| Item | Why | How |
|------|-----|-----|
| D2 CLI | Renders the `d2` code blocks | `brew install d2` (expected at `/opt/homebrew/bin/d2`) |
| D2 community plugin | Shows diagrams inside Obsidian | Installed in `.obsidian/plugins/d2-obsidian`; enable community plugins and restart Obsidian |
| Templates core plugin | Creates notes from `99-Templates` | Already configured in `.obsidian/templates.json` |
