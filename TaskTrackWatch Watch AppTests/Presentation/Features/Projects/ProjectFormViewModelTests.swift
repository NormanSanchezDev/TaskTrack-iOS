import Domain
import Foundation
import Testing
import TestSupport
@testable import TaskTrackWatch_Watch_App

@MainActor
@Suite("Project form view model", .tags(.presentation, .viewModel, .projects))
struct ProjectFormViewModelTests {
    private let projects = FakeProjectRepository()

    private var factory: ViewModelFactory {
        ViewModelFactory(container: AppContainer(
            taskRepository: FakeTaskRepository(),
            projectRepository: projects,
            milestoneRepository: FakeMilestoneRepository()
        ))
    }

    @Test("A new project can't be saved without a description")
    func newProjectRequiresDescription() async throws {
        let form = factory.makeProjectFormViewModel(projectID: nil)
        form.name = "Work"

        #expect(!form.canSave)
        form.details = "Office work"
        #expect(form.canSave)
        #expect(await form.save())

        let saved = try #require(projects.projects.values.first)
        #expect(saved.details == "Office work")
    }

    @Test("Editing the name keeps the description, creation date and milestones")
    func editingKeepsDetailsAndMilestones() async throws {
        let created = Date(timeIntervalSinceReferenceDate: 0)
        let work = Project(name: "Work", details: "Office work", createdAt: created)
        let alpha = Milestone(projectID: work.id, name: "Alpha")
        try await projects.save(work, milestones: [alpha])
        let form = factory.makeProjectFormViewModel(projectID: work.id)
        await form.load()
        form.name = "Office"

        #expect(await form.save())

        let saved = try #require(projects.projects[work.id])
        #expect(saved.name == "Office")
        #expect(saved.details == "Office work")
        #expect(saved.createdAt == created)
        #expect(projects.milestones.values.map(\.id) == [alpha.id])
    }
}
