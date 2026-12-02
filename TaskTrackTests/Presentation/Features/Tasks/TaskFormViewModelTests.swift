//
//  TaskFormViewModelTests.swift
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
@Suite("Task form view model", .tags(.presentation, .viewModel, .tasks))
struct TaskFormViewModelTests {
    private let projects = FakeProjectRepository()
    private let tasks = FakeTaskRepository()
    private let milestones = FakeMilestoneRepository()

    private var factory: ViewModelFactory {
        ViewModelFactory(container: AppContainer(
            taskRepository: tasks,
            projectRepository: projects,
            milestoneRepository: milestones,
            pomodoroRepository: FakePomodoroRepository()
        ))
    }

    private func storeWorkWithMilestones() async throws -> (Project, [Milestone]) {
        let work = Project(name: "Work")
        try await projects.save(work)
        let stored = [
            Milestone(projectID: work.id, name: "Beta", position: 1),
            Milestone(projectID: work.id, name: "Alpha", position: 0),
            Milestone(projectID: work.id, name: "Dropped", status: .canceled, position: 2)
        ]
        try await milestones.save(stored)
        return (work, stored)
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

    @Test("The milestone picker lists the project's milestones by position without canceled ones")
    func selectableMilestonesAreOrdered() async throws {
        let (work, _) = try await storeWorkWithMilestones()
        let form = factory.makeTaskFormViewModel(taskID: nil, projectID: work.id)
        await form.load()

        await form.loadMilestones()

        #expect(form.selectableMilestones.map(\.name) == ["Alpha", "Beta"])
        #expect(form.milestoneID == nil)
    }

    @Test("Saving stores the selected milestone")
    func savingStoresMilestone() async throws {
        let (work, stored) = try await storeWorkWithMilestones()
        let form = factory.makeTaskFormViewModel(taskID: nil, projectID: work.id)
        await form.load()
        await form.loadMilestones()
        form.title = "Ship"
        form.milestoneID = stored[0].id

        #expect(await form.save())

        #expect(tasks.tasks.values.first?.milestoneID == stored[0].id)
    }

    @Test("Changing the project resets the milestone to none")
    func changingProjectResetsMilestone() async throws {
        let (work, stored) = try await storeWorkWithMilestones()
        let home = Project(name: "Home")
        try await projects.save(home)
        let form = factory.makeTaskFormViewModel(taskID: nil, projectID: work.id)
        await form.load()
        await form.loadMilestones()
        form.milestoneID = stored[0].id

        form.projectID = home.id

        #expect(form.milestoneID == nil)
        #expect(form.milestones.isEmpty)
    }

    @Test("Editing keeps the assigned milestone, even if canceled, and the creation date")
    func editingKeepsMilestoneAndFields() async throws {
        let (work, stored) = try await storeWorkWithMilestones()
        let created = Date(timeIntervalSinceReferenceDate: 0)
        let task = TaskItem(title: "Review", projectID: work.id, createdAt: created, milestoneID: stored[2].id)
        try await tasks.save(task)
        let form = factory.makeTaskFormViewModel(taskID: task.id, projectID: nil)
        await form.load()
        await form.loadMilestones()

        #expect(form.selectableMilestones.map(\.name) == ["Alpha", "Beta", "Dropped"])
        form.title = "Reviewed"
        #expect(await form.save())

        let saved = try #require(tasks.tasks[task.id])
        #expect(saved.milestoneID == stored[2].id)
        #expect(saved.createdAt == created)
        #expect(saved.title == "Reviewed")
    }
}
