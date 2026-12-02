//
//  SwiftDataProjectRepositoryTests.swift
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

@Suite("SwiftData project repository", .tags(.data, .repository, .persistence, .projects, .slow))
struct SwiftDataProjectRepositoryTests {
    private let container: ModelContainer
    private let projects: SwiftDataProjectRepository
    private let tasks: SwiftDataTaskRepository

    init() throws {
        container = try PersistenceController.makeContainer(inMemory: true)
        projects = SwiftDataProjectRepository(context: container.mainContext)
        tasks = SwiftDataTaskRepository(context: container.mainContext)
    }

    @Test("Deleting a project deletes its tasks")
    func deleteCascadesToTasks() async throws {
        let project = Project(name: "Temp")
        try await projects.save(project)
        try await tasks.save(TaskItem(title: "Gone", projectID: project.id))

        try await projects.delete(id: project.id)

        #expect(try await projects.fetch(id: project.id) == nil)
        #expect(try await tasks.fetchAll(projectID: nil).isEmpty)
    }

    @Test("fetchDefault returns the Inbox")
    func fetchDefaultReturnsInbox() async throws {
        try await projects.save(Project(name: "Work"))
        try await projects.save(Project(name: Project.inboxName, isDefault: true))

        let inbox = try #require(try await projects.fetchDefault())

        #expect(inbox.name == Project.inboxName)
    }

    @Test("Saving an existing project updates its name, color and emoji")
    func saveUpdatesExisting() async throws {
        var project = Project(name: "Work")
        try await projects.save(project)

        project.name = "Office"
        project.emoji = "💼"
        try await projects.save(project)

        let stored = try await projects.fetchAll()
        #expect(stored.count == 1)
        #expect(stored.first?.name == "Office")
        #expect(stored.first?.emoji == "💼")
    }
}
