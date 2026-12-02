---
title: "Development"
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
related: []
---

# Development

Technical documentation of TaskTrack: how the code is organised, how each feature works, how it is tested and why it is built this way.

| Section | Content |
|---------|---------|
| [[02-Development/01-Architecture/_Index\|Architecture]] | Six layers, local Swift package, dependency injection, concurrency, data flow |
| [[02-Development/02-Features/_Index\|Features]] | Home, Tasks, Projects, Pomodoro, Settings on iOS and watchOS |
| [[02-Development/03-Testing/_Index\|Testing]] | Swift Testing conventions, tags, test plans, fakes |
| [[02-Development/04-DesignSystem/_Index\|Design System]] | Tokens, glass, components |
| [[02-Development/05-ADR/_Index\|ADR]] | Architecture decision records |
| [[02-Development/06-Guides/_Index\|Guides]] | Step-by-step procedures |

## Technology stack

| Concern | Choice | Version |
|---------|--------|---------|
| UI | SwiftUI only, no UIKit or WatchKit in views | iOS 27, watchOS 27 |
| Language | Swift 6 language mode, Swift 6.2 toolchain features | `SWIFT_VERSION = 6.0` |
| Concurrency | `async/await`, `MainActor` default isolation | App targets and package targets |
| Persistence | SwiftData | `Packages/TaskTrackKit/Sources/Data` |
| System surfaces | ActivityKit, WidgetKit, UserNotifications | `TaskTrack/App/Adapters`, `TaskTrackWidgets` |
| Modules | Local Swift package `TaskTrackKit` | swift-tools-version 6.2 |
| Tests | Swift Testing | `@Suite`, `@Test`, tags, test plans |
| Colour modes | Light and dark only | `TTTheme` |

Back to [[README|Home]].
