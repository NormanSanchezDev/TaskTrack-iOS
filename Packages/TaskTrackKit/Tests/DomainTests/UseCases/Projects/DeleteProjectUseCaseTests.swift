//
//  DeleteProjectUseCaseTests.swift
//  TaskTrackKit
//
//  Created by Norman Sánchez on 01/12/26.
//

import Domain
import Foundation
import Testing
import TestSupport

@Suite("Delete project use case", .tags(.domain, .useCase, .projects))
struct DeleteProjectUseCaseTests {
    @Test("The Inbox can't be deleted")
    func inboxCannotBeDeleted() async {
        let inbox = Project(name: Project.inboxName, isDefault: true)
        let projects = FakeProjectRepository(projects: [inbox])
        let deleteProject = DefaultDeleteProjectUseCase(repository: projects)

        await #expect(throws: DomainError.cannotDeleteDefaultProject) {
            try await deleteProject(id: inbox.id)
        }
        #expect(projects.projects[inbox.id] != nil)
    }

    @Test("Unknown project throws projectNotFound")
    func unknownProjectThrows() async {
        let deleteProject = DefaultDeleteProjectUseCase(repository: FakeProjectRepository())

        await #expect(throws: DomainError.projectNotFound) {
            try await deleteProject(id: UUID())
        }
    }

    @Test("A regular project is removed")
    func regularProjectIsRemoved() async throws {
        let work = Project(name: "Work")
        let projects = FakeProjectRepository(projects: [work])

        try await DefaultDeleteProjectUseCase(repository: projects)(id: work.id)

        #expect(projects.projects.isEmpty)
    }
}
