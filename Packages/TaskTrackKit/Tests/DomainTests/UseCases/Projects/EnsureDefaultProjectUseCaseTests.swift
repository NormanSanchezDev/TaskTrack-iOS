//
//  EnsureDefaultProjectUseCaseTests.swift
//  TaskTrackKit
//
//  Created by Norman Sánchez on 01/12/26.
//

import Domain
import Foundation
import Testing
import TestSupport

@Suite("Ensure default project use case", .tags(.domain, .useCase, .projects))
struct EnsureDefaultProjectUseCaseTests {
    private let projects = FakeProjectRepository()

    @Test("Creates the Inbox once and reuses it afterwards")
    func isIdempotent() async throws {
        let ensureDefaultProject = DefaultEnsureDefaultProjectUseCase(repository: projects)

        let first = try await ensureDefaultProject()
        let second = try await ensureDefaultProject()

        #expect(first.id == second.id)
        #expect(first.isDefault)
        #expect(first.name == Project.inboxName)
        #expect(projects.projects.count == 1)
    }
}
