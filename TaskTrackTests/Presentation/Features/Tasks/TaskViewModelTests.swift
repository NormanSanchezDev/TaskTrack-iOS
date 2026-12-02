//
//  TaskViewModelTests.swift
//  TaskTrackTests
//
//  Created by Norman Sánchez on 01/12/26.
//

import Foundation
import Testing
@testable import TaskTrack

@MainActor
struct TaskViewModelTests {
    private let factory: ViewModelFactory

    init() throws {
        let container = try PersistenceController.makeContainer(inMemory: true)
        factory = ViewModelFactory(dependencies: AppDependencies(container: container))
    }

    @Test func newTaskDefaultsToInbox() async {
        let form = factory.makeTaskFormViewModel(taskID: nil, projectID: nil)
        await form.load()
        #expect(form.projectID != nil)
        #expect(form.projects.map(\.name) == [EnsureDefaultProjectUseCase.defaultName])
        #expect(!form.canSave)
    }

    @Test func savedTaskAppearsInListAndCanBeDeleted() async throws {
        let form = factory.makeTaskFormViewModel(taskID: nil, projectID: nil)
        await form.load()
        form.title = "  Write tests  "
        #expect(await form.save())

        let list = factory.makeTaskListViewModel()
        await list.load()
        let task = try #require(list.tasks.first)
        #expect(task.title == "Write tests")
        #expect(list.projects[task.projectID] != nil)

        await list.delete(task)
        await list.load()
        #expect(list.tasks.isEmpty)
    }
}
