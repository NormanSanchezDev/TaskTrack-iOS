import Domain
import Foundation
import Testing
import TestSupport
@testable import TaskTrack

@MainActor
@Suite("Project form view model", .tags(.presentation, .viewModel, .projects))
struct ProjectFormViewModelTests {
    private let projects = FakeProjectRepository()

    private var factory: ViewModelFactory {
        ViewModelFactory(container: AppContainer(
            taskRepository: FakeTaskRepository(),
            projectRepository: projects,
            milestoneRepository: FakeMilestoneRepository(),
            pomodoroRepository: FakePomodoroRepository()
        ))
    }

    private func filledForm() -> ProjectFormViewModel {
        let form = factory.makeProjectFormViewModel(projectID: nil)
        form.name = "Work"
        form.details = "Office work"
        return form
    }

    @Test("A new form can't be saved and shows no errors until a field is touched")
    func untouchedFormHasNoErrors() {
        let form = factory.makeProjectFormViewModel(projectID: nil)

        #expect(!form.canSave)
        #expect(form.nameError == nil)
        #expect(form.detailsError == nil)
    }

    @Test("Each field reports its own error once touched")
    func fieldErrors() {
        let form = factory.makeProjectFormViewModel(projectID: nil)

        form.name = String(repeating: "a", count: 101)
        form.details = "  "

        #expect(form.nameError == DomainError.nameTooLong.localizedDescription)
        #expect(form.detailsError == DomainError.emptyDescription.localizedDescription)
        #expect(form.nameCount == 101)
        #expect(!form.canSave)
    }

    @Test("A valid name and description enable saving")
    func validFormCanSave() {
        let form = filledForm()

        #expect(form.canSave)
        #expect(form.nameError == nil)
        #expect(form.detailsError == nil)
    }

    @Test("Saving twice at once creates a single project")
    func doubleSaveCreatesOneProject() async {
        let form = filledForm()

        let first = Task { await form.save() }
        let second = Task { await form.save() }
        _ = await (first.value, second.value)

        #expect(projects.projects.count == 1)
    }

    @Test("Retrying after a failure updates the same project and keeps the input")
    func failedSaveKeepsInput() async throws {
        let form = filledForm()
        _ = form.addMilestone(name: "Beta", details: "", dueDate: nil)
        projects.failsOnSave = true

        #expect(await form.save() == false)

        #expect(form.isShowingError)
        #expect(form.name == "Work")
        #expect(form.details == "Office work")
        #expect(form.milestones.map(\.name) == ["Beta"])
        #expect(projects.projects.isEmpty)

        projects.failsOnSave = false
        #expect(await form.save())
        #expect(await form.save())
        #expect(projects.projects.count == 1)
        #expect(projects.milestones.values.map(\.name) == ["Beta"])
    }

    @Test("Milestones are added in order, validated and removable before creating")
    func milestoneDrafts() {
        let form = filledForm()

        #expect(form.addMilestone(name: "Alpha", details: "", dueDate: nil) == nil)
        #expect(form.addMilestone(name: "Beta", details: "Public", dueDate: .now) == nil)
        #expect(form.addMilestone(name: "  ", details: "", dueDate: nil) == DomainError.emptyName.localizedDescription)
        form.removeMilestones(at: [0])

        #expect(form.milestones.map(\.name) == ["Beta"])
    }

    @Test("Editing keeps the creation date, default flag and milestones of the project")
    func editingKeepsUneditedFields() async throws {
        let created = Date(timeIntervalSinceReferenceDate: 0)
        let inbox = Project(name: Project.inboxName, isDefault: true, createdAt: created)
        try await projects.save(inbox, milestones: [Milestone(projectID: inbox.id, name: "Zero")])
        let form = factory.makeProjectFormViewModel(projectID: inbox.id)
        await form.load()

        #expect(form.nameError == nil)
        #expect(!form.canAddMilestones)
        form.emoji = "📥"
        #expect(form.canSave)
        #expect(await form.save())

        let saved = try #require(projects.projects[inbox.id])
        #expect(saved.isDefault)
        #expect(saved.createdAt == created)
        #expect(saved.emoji == "📥")
        #expect(projects.milestones.values.map(\.name) == ["Zero"])
    }
}
