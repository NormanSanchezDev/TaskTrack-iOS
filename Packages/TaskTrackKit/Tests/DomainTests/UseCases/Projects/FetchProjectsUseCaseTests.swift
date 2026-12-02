//
//  FetchProjectsUseCaseTests.swift
//  TaskTrackKit
//
//  Created by Norman Sánchez on 01/12/26.
//

import Domain
import Foundation
import Testing
import TestSupport

@Suite("Fetch projects use case", .tags(.domain, .useCase, .projects))
struct FetchProjectsUseCaseTests {
    @Test("The Inbox comes first and the rest are sorted by name")
    func inboxFirstThenByName() async throws {
        let projects = FakeProjectRepository(projects: [
            Project(name: "beta"),
            Project(name: "Alpha"),
            Project(name: Project.inboxName, isDefault: true)
        ])

        let names = try await DefaultFetchProjectsUseCase(repository: projects)().map(\.name)

        #expect(names == [Project.inboxName, "Alpha", "beta"])
    }
}
