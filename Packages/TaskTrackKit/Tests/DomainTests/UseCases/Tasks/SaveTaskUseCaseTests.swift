//
//  SaveTaskUseCaseTests.swift
//  TaskTrackKit
//
//  Created by Norman Sánchez on 01/12/26.
//

import Domain
import Foundation
import Testing
import TestSupport

@Suite("Save task use case", .tags(.domain, .useCase, .tasks))
struct SaveTaskUseCaseTests {
    private let projects = FakeProjectRepository(projects: [Project(name: "Work")])
    private let tasks = FakeTaskRepository()
    private let milestones = FakeMilestoneRepository()

    private var saveTask: DefaultSaveTaskUseCase {
        DefaultSaveTaskUseCase(taskRepository: tasks, projectRepository: projects, milestoneRepository: milestones)
    }

    private var projectID: UUID {
        get throws { try #require(projects.projects.keys.first) }
    }

    @Test("Blank titles throw emptyName and save nothing", arguments: ["", "   ", "\n\t"])
    func blankTitleThrowsEmptyName(title: String) async throws {
        let task = TaskItem(title: title, projectID: try projectID)

        await #expect(throws: DomainError.emptyName) {
            try await saveTask(task)
        }
        #expect(tasks.tasks.isEmpty)
    }

    @Test("Title is trimmed before saving")
    func titleIsTrimmed() async throws {
        try await saveTask(TaskItem(title: "  Ship  ", projectID: try projectID))

        let saved = try #require(tasks.tasks.values.first)
        #expect(saved.title == "Ship")
    }

    @Test("Unknown project throws projectNotFound")
    func unknownProjectThrows() async {
        await #expect(throws: DomainError.projectNotFound) {
            try await saveTask(TaskItem(title: "Orphan", projectID: UUID()))
        }
    }

    @Test("A milestone of the task's project is kept")
    func milestoneOfSameProjectIsKept() async throws {
        let milestone = Milestone(projectID: try projectID, name: "Beta")
        try await milestones.save([milestone])

        try await saveTask(TaskItem(title: "Ship", projectID: try projectID, milestoneID: milestone.id))

        #expect(tasks.tasks.values.first?.milestoneID == milestone.id)
    }

    @Test("A milestone of another project throws milestoneNotInProject and saves nothing")
    func milestoneOfAnotherProjectIsRejected() async throws {
        let other = Project(name: "Home")
        try await projects.save(other)
        let milestone = Milestone(projectID: other.id, name: "Move")
        try await milestones.save([milestone])
        let task = TaskItem(title: "Pack", projectID: try #require(projects.projects.values.first { $0.name == "Work" }).id, milestoneID: milestone.id)

        await #expect(throws: DomainError.milestoneNotInProject) {
            try await saveTask(task)
        }
        #expect(tasks.tasks.isEmpty)
    }
}
