---
title: "Swift Testing conventions"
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
---

# Swift Testing conventions

Based on Apple's documentation (developer.apple.com/documentation/testing: *Defining test functions*, *Organizing test functions with suite types*, *Adding tags to tests*). No XCTest in unit tests.

| Element | Convention | Example |
|---------|------------|---------|
| Suite | `struct XxxTests` + `@Suite("Readable name", .tags(...))` | `@Suite("Save task use case", .tags(.domain, .useCase, .tasks))` |
| Test | lowerCamelCase function describing behaviour + display name | `@Test("Unknown project throws projectNotFound")` |
| File | One suite per file, mirror folder of the code under test | `DomainTests/UseCases/Tasks/SaveTaskUseCaseTests.swift` |
| Setup | Stored properties and `init()` of the suite; Swift Testing creates a new instance per test | `private let tasks = FakeTaskRepository()` |
| Isolation | App suites are `@MainActor`; package targets default to MainActor | `@MainActor @Suite(...)` |
| Body | Arrange, blank line, act, blank line, assert | — |

## Assertions

| Need | API |
|------|-----|
| Check a condition | `#expect(value == expected)` |
| Unwrap or stop | `let task = try #require(list.tasks.first)` |
| Expect an error | `await #expect(throws: DomainError.emptyName) { try await save(task) }` |
| Same rule, many inputs | `@Test("…", arguments: ["", "   ", "\n\t"])` |

## Example

```swift
@Suite("Save task use case", .tags(.domain, .useCase, .tasks))
struct SaveTaskUseCaseTests {
    private let projects = FakeProjectRepository()
    private let tasks = FakeTaskRepository()

    @Test("Blank titles throw emptyName and save nothing", arguments: ["", "   ", "\n\t"])
    func blankTitleThrows(title: String) async throws {
        let save = DefaultSaveTaskUseCase(taskRepository: tasks, projectRepository: projects)

        await #expect(throws: DomainError.emptyName) {
            try await save(TaskItem(title: title, projectID: UUID()))
        }
        #expect(tasks.tasks.isEmpty)
    }
}
```

Back to [[02-Development/03-Testing/_Index|Testing]].
