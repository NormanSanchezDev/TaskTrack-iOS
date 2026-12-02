//
//  ProjectListViewModelTests.swift
//  TaskTrackTests
//
//  Created by Norman Sánchez on 01/12/26.
//

import Domain
import Foundation
import Testing
import TestSupport
@testable import TaskTrack

@MainActor
@Suite("Project list view model", .tags(.presentation, .viewModel, .projects))
struct ProjectListViewModelTests {
    private let projects = FakeProjectRepository()
    private let tasks = FakeTaskRepository()

    private func makeViewModel() -> ProjectListViewModel {
        ViewModelFactory(container: AppContainer(taskRepository: tasks, projectRepository: projects, milestoneRepository: FakeMilestoneRepository(), pomodoroRepository: FakePomodoroRepository()))
            .makeProjectListViewModel()
    }

    @Test("Loading creates the Inbox and counts each project's tasks")
    func loadCountsTasks() async throws {
        let work = Project(name: "Work")
        try await projects.save(work)
        try await tasks.save(TaskItem(title: "A", projectID: work.id))
        try await tasks.save(TaskItem(title: "B", projectID: work.id))
        let list = makeViewModel()

        await list.load()

        #expect(list.summaries.map(\.project.name) == [Project.inboxName, "Work"])
        #expect(list.summaries.last?.taskCount == 2)
    }

    @Test("Deleting the Inbox shows an error and keeps it")
    func deletingInboxShowsError() async throws {
        let list = makeViewModel()
        await list.load()
        let inbox = try #require(list.summaries.first)

        list.requestDeletion(of: inbox)
        await list.confirmDeletion()

        #expect(list.isShowingError)
        #expect(list.summaries.count == 1)
    }
}
