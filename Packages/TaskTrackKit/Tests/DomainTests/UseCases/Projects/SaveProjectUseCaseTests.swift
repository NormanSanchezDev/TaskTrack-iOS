//
//  SaveProjectUseCaseTests.swift
//  TaskTrackKit
//
//  Created by Norman Sánchez on 01/12/26.
//

import Domain
import Foundation
import Testing
import TestSupport

@Suite("Save project use case", .tags(.domain, .useCase, .projects))
struct SaveProjectUseCaseTests {
    private let projects = FakeProjectRepository()
    private let clock = FakeClock(date: Date(timeIntervalSinceReferenceDate: 1_000))

    private var saveProject: DefaultSaveProjectUseCase {
        DefaultSaveProjectUseCase(repository: projects, now: clock.now)
    }

    private func project(name: String = "Work", details: String = "Office work") -> Project {
        Project(name: name, details: details, createdAt: Date(timeIntervalSinceReferenceDate: 0))
    }

    @Test("Blank names throw emptyName", arguments: ["", "  ", "\n"])
    func blankNameThrows(name: String) async {
        await #expect(throws: DomainError.emptyName) {
            try await saveProject(project(name: name))
        }
        #expect(projects.projects.isEmpty)
    }

    @Test("Names up to 100 characters are accepted, emoji counting as one", arguments: [
        String(repeating: "a", count: 100),
        String(repeating: "🎯", count: 100),
        String(repeating: "👨‍👩‍👧", count: 100),
        "  \(String(repeating: "b", count: 100))  "
    ])
    func namesUpToLimitAreAccepted(name: String) async throws {
        try await saveProject(project(name: name))

        #expect(projects.projects.values.first?.name.count == 100)
    }

    @Test("Names over 100 characters throw nameTooLong", arguments: [
        String(repeating: "a", count: 101),
        String(repeating: "🎯", count: 101)
    ])
    func longNameThrows(name: String) async {
        await #expect(throws: DomainError.nameTooLong) {
            try await saveProject(project(name: name))
        }
        #expect(projects.projects.isEmpty)
    }

    @Test("Blank descriptions throw emptyDescription", arguments: ["", "   ", "\n\n"])
    func blankDescriptionThrows(details: String) async {
        await #expect(throws: DomainError.emptyDescription) {
            try await saveProject(project(details: details))
        }
        #expect(projects.projects.isEmpty)
    }

    @Test("Descriptions of 1000 characters are accepted and 1001 throw descriptionTooLong")
    func descriptionLimit() async throws {
        try await saveProject(project(details: String(repeating: "d", count: 1000)))

        await #expect(throws: DomainError.descriptionTooLong) {
            try await saveProject(project(details: String(repeating: "d", count: 1001)))
        }
        #expect(projects.projects.count == 1)
    }

    @Test("The Inbox can be saved without a description")
    func inboxDescriptionIsOptional() async throws {
        try await saveProject(Project(name: Project.inboxName, isDefault: true))

        #expect(projects.projects.values.first?.details == "")
    }

    @Test("Name and description are trimmed and updatedAt is stamped, keeping createdAt")
    func textIsTrimmedAndUpdatedAtStamped() async throws {
        try await saveProject(project(name: "  Work  ", details: "\n Office work \n"))

        let saved = try #require(projects.projects.values.first)
        #expect(saved.name == "Work")
        #expect(saved.details == "Office work")
        #expect(saved.createdAt == Date(timeIntervalSinceReferenceDate: 0))
        #expect(saved.updatedAt == clock.date)
    }

    @Test("Saving with milestones stores them in list order, trimmed and pending")
    func milestonesAreSavedInOrder() async throws {
        let work = project()
        let milestones = [
            Milestone(projectID: work.id, name: " Alpha ", details: "  ", position: 7),
            Milestone(projectID: work.id, name: "Beta", details: "Public beta", position: 3)
        ]

        try await saveProject(work, milestones: milestones)

        let stored = projects.milestones.values.sorted { $0.position < $1.position }
        #expect(projects.saveCount == 1)
        #expect(stored.map(\.name) == ["Alpha", "Beta"])
        #expect(stored.map(\.position) == [0, 1])
        #expect(stored.map(\.details) == [nil, "Public beta"])
        #expect(stored.allSatisfy { $0.status == .pending && $0.completedAt == nil })
    }

    @Test("Saving without milestones still creates the project")
    func projectWithoutMilestones() async throws {
        try await saveProject(project(), milestones: [])

        #expect(projects.projects.count == 1)
        #expect(projects.milestones.isEmpty)
    }

    @Test("A milestone of another project throws milestoneNotInProject and saves nothing")
    func milestoneOfAnotherProjectIsRejected() async {
        let work = project()

        await #expect(throws: DomainError.milestoneNotInProject) {
            try await saveProject(work, milestones: [Milestone(projectID: UUID(), name: "Elsewhere")])
        }
        #expect(projects.projects.isEmpty)
        #expect(projects.milestones.isEmpty)
    }

    @Test("A blank milestone name throws emptyName and saves nothing")
    func blankMilestoneNameIsRejected() async {
        let work = project()

        await #expect(throws: DomainError.emptyName) {
            try await saveProject(work, milestones: [Milestone(projectID: work.id, name: " ")])
        }
        #expect(projects.projects.isEmpty)
    }

    @Test("Saving the same project twice keeps one project")
    func retryUpdatesTheSameProject() async throws {
        let work = project()

        try await saveProject(work, milestones: [Milestone(projectID: work.id, name: "Alpha")])
        try await saveProject(work, milestones: [Milestone(projectID: work.id, name: "Alpha")])

        #expect(projects.projects.count == 1)
    }
}
