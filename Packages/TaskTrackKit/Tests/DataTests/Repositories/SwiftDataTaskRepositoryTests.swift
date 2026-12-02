//
//  SwiftDataTaskRepositoryTests.swift
//  TaskTrackKit
//
//  Created by Norman Sánchez on 01/12/26.
//

import Data
import Domain
import Foundation
import SwiftData
import Testing
import TestSupport

@Suite("SwiftData task repository", .tags(.data, .repository, .persistence, .tasks, .slow))
struct SwiftDataTaskRepositoryTests {
    private let container: ModelContainer
    private let projects: SwiftDataProjectRepository
    private let tasks: SwiftDataTaskRepository

    init() throws {
        container = try PersistenceController.makeContainer(inMemory: true)
        projects = SwiftDataProjectRepository(context: container.mainContext)
        tasks = SwiftDataTaskRepository(context: container.mainContext)
    }

    @Test("Saving an existing task updates it instead of inserting a copy")
    func saveIsUpsert() async throws {
        let project = Project(name: "Work")
        try await projects.save(project)
        var task = TaskItem(title: "Draft", status: .backlog, assignee: nil, projectID: project.id)
        try await tasks.save(task)

        task.title = "Final"
        task.status = .done
        try await tasks.save(task)

        let stored = try await tasks.fetchAll(projectID: nil)
        let saved = try #require(stored.first)
        #expect(stored.count == 1)
        #expect(saved.title == "Final")
        #expect(saved.status == .done)
        #expect(saved.assignee == nil)
    }

    @Test("Fetching by project returns only that project's tasks")
    func fetchFiltersByProject() async throws {
        let work = Project(name: "Work")
        let home = Project(name: "Home")
        try await projects.save(work)
        try await projects.save(home)
        try await tasks.save(TaskItem(title: "A", projectID: work.id))
        try await tasks.save(TaskItem(title: "B", projectID: home.id))

        let workTasks = try await tasks.fetchAll(projectID: work.id)

        #expect(workTasks.map(\.title) == ["A"])
        #expect(try await tasks.count(projectID: home.id) == 1)
    }

    @Test("Saving a task for a missing project throws projectNotFound")
    func missingProjectThrows() async {
        await #expect(throws: DomainError.projectNotFound) {
            try await tasks.save(TaskItem(title: "Orphan", projectID: UUID()))
        }
    }
}
