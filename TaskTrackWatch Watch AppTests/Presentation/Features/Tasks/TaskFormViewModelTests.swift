//
//  TaskFormViewModelTests.swift
//  TaskTrackWatch Watch AppTests
//
//  Created by Norman Sánchez on 01/12/26.
//

import Domain
import Foundation
import Testing
import TestSupport
@testable import TaskTrackWatch_Watch_App

@MainActor
@Suite("Task form view model", .tags(.presentation, .viewModel, .tasks))
struct TaskFormViewModelTests {
    private let projects = FakeProjectRepository()
    private let tasks = FakeTaskRepository()
    private let milestones = FakeMilestoneRepository()

    private var factory: ViewModelFactory {
        ViewModelFactory(container: AppContainer(
            taskRepository: tasks,
            projectRepository: projects,
            milestoneRepository: milestones
        ))
    }

    @Test("A new task defaults to the Inbox and can't be saved without a title")
    func newTaskDefaultsToInbox() async {
        let form = factory.makeTaskFormViewModel(taskID: nil, projectID: nil)

        await form.load()

        #expect(form.projectID != nil)
        #expect(form.projects.map(\.name) == [Project.inboxName])
        #expect(!form.canSave)
    }

    @Test("Saving stores the trimmed title in the selected project")
    func saveStoresTrimmedTitle() async throws {
        let form = factory.makeTaskFormViewModel(taskID: nil, projectID: nil)
        await form.load()
        form.title = "  Write tests  "

        #expect(await form.save())

        let saved = try #require(tasks.tasks.values.first)
        #expect(saved.title == "Write tests")
        #expect(saved.projectID == form.projectID)
    }

    @Test("Editing loads the stored task into the form")
    func editingLoadsTask() async throws {
        let work = Project(name: "Work")
        try await projects.save(work)
        let task = TaskItem(title: "Review", status: .review, projectID: work.id)
        try await tasks.save(task)
        let form = factory.makeTaskFormViewModel(taskID: task.id, projectID: nil)

        await form.load()

        #expect(form.isEditing)
        #expect(form.title == "Review")
        #expect(form.status == .review)
        #expect(form.projectID == work.id)
    }

    @Test("Editing keeps the assigned milestone and the creation date")
    func editingKeepsMilestone() async throws {
        let work = Project(name: "Work", details: "Office work")
        try await projects.save(work)
        let beta = Milestone(projectID: work.id, name: "Beta")
        try await milestones.save([beta])
        let created = Date(timeIntervalSinceReferenceDate: 0)
        let task = TaskItem(title: "Review", projectID: work.id, createdAt: created, milestoneID: beta.id)
        try await tasks.save(task)
        let form = factory.makeTaskFormViewModel(taskID: task.id, projectID: nil)
        await form.load()
        form.title = "Reviewed"

        #expect(await form.save())

        let saved = try #require(tasks.tasks[task.id])
        #expect(saved.title == "Reviewed")
        #expect(saved.milestoneID == beta.id)
        #expect(saved.createdAt == created)
    }
}
