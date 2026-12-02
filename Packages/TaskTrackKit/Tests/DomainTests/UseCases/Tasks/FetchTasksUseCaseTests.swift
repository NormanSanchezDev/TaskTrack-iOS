//
//  FetchTasksUseCaseTests.swift
//  TaskTrackKit
//
//  Created by Norman Sánchez on 01/12/26.
//

import Domain
import Foundation
import Testing
import TestSupport

@Suite("Fetch tasks use case", .tags(.domain, .useCase, .tasks))
struct FetchTasksUseCaseTests {
    private let workID = UUID()
    private let homeID = UUID()

    private func makeRepository() -> FakeTaskRepository {
        let now = Date(timeIntervalSinceReferenceDate: 0)
        return FakeTaskRepository(tasks: [
            TaskItem(title: "Later", dueDate: now.addingTimeInterval(200), projectID: workID),
            TaskItem(title: "Sooner", dueDate: now.addingTimeInterval(100), projectID: workID),
            TaskItem(title: "Home", dueDate: now, projectID: homeID)
        ])
    }

    @Test("Tasks come back earliest due date first")
    func sortsByDueDate() async throws {
        let fetchTasks = DefaultFetchTasksUseCase(repository: makeRepository())

        let titles = try await fetchTasks().map(\.title)

        #expect(titles == ["Home", "Sooner", "Later"])
    }

    @Test("Filtering by project returns only that project's tasks")
    func filtersByProject() async throws {
        let fetchTasks = DefaultFetchTasksUseCase(repository: makeRepository())

        let titles = try await fetchTasks(projectID: workID).map(\.title)

        #expect(titles == ["Sooner", "Later"])
    }
}
