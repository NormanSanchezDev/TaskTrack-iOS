//
//  TaskListViewModelTests.swift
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
@Suite("Task list view model", .tags(.presentation, .viewModel, .tasks))
struct TaskListViewModelTests {
    private let work = Project(name: "Work")
    private let projects: FakeProjectRepository
    private let tasks = FakeTaskRepository()

    init() {
        projects = FakeProjectRepository(projects: [work])
    }

    private func makeViewModel() -> TaskListViewModel {
        ViewModelFactory(container: AppContainer(taskRepository: tasks, projectRepository: projects, milestoneRepository: FakeMilestoneRepository(), pomodoroRepository: FakePomodoroRepository()))
            .makeTaskListViewModel()
    }

    @Test("Loading lists the tasks with their projects")
    func loadListsTasksWithProjects() async throws {
        try await tasks.save(TaskItem(title: "Ship", projectID: work.id))
        let list = makeViewModel()

        await list.load()

        let task = try #require(list.tasks.first)
        #expect(task.title == "Ship")
        #expect(list.projects[task.projectID] == work)
    }

    @Test("A preview can load its seeded tasks after its factory goes out of scope")
    func loadFromTemporaryPreviewFactory() async throws {
        let list = ViewModelFactory.preview().makeTaskListViewModel()

        await list.load()

        let task = try #require(list.tasks.first)
        #expect(list.projects[task.projectID] != nil)
    }

    @Test("Deleting removes the task from the list and the store")
    func deleteRemovesTask() async throws {
        let task = TaskItem(title: "Gone", projectID: work.id)
        try await tasks.save(task)
        let list = makeViewModel()
        await list.load()

        await list.delete(task)

        #expect(list.tasks.isEmpty)
        #expect(tasks.tasks.isEmpty)
    }
}
