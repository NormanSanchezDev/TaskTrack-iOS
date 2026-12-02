---
title: "Architecture decision records"
aliases: []
type: moc
status: active
created: 2026-12-01
updated: 2026-12-02
platform: []
layer: []
feature: []
tags:
  - type/moc
  - type/adr
related: []
---

# Architecture decision records

| ADR | Decision | Status |
|-----|----------|--------|
| [[02-Development/05-ADR/ADR-0001 MVVM and Clean Architecture\|ADR-0001]] | MVVM + Clean Architecture with six layers | accepted |
| [[02-Development/05-ADR/ADR-0002 Local Swift package for layers\|ADR-0002]] | Domain, Data and Shared in the local package `TaskTrackKit` | accepted |
| [[02-Development/05-ADR/ADR-0003 Manual dependency injection\|ADR-0003]] | Hand-written `AppContainer` per app | accepted |
| [[02-Development/05-ADR/ADR-0004 SwiftDoc documentation style\|ADR-0004]] | SwiftDoc `///` only for non-obvious contracts | accepted |
| [[02-Development/05-ADR/ADR-0005 Swift Testing with tags and test plans\|ADR-0005]] | Swift Testing, shared tags, Xcode test plans | accepted |
| [[02-Development/05-ADR/ADR-0006 Pomodoro engine with persisted timestamps\|ADR-0006]] | Pomodoro engine on persisted timestamps; scheduled focus counts as completed and is labelled apart | accepted |
| [[02-Development/05-ADR/ADR-0007 Local-first Live Activity and widget\|ADR-0007]] | Live Activity and widget without APNs, `staleDate`, App Group snapshot | accepted |

New ADRs use `99-Templates/ADR`. Back to [[02-Development/_Index|Development]].
