import Domain
import Foundation
import Testing
import TestSupport
@testable import TaskTrack

@MainActor
@Suite("Project detail view model", .tags(.presentation, .viewModel, .projects, .milestones))
struct ProjectDetailViewModelTests {
    private let project = Project(name: "Work", details: "Office work")
    private let projects: FakeProjectRepository
    private let tasks = FakeTaskRepository()
    private let milestones: FakeMilestoneRepository
    private let sessions = FakePomodoroRepository()

    init() {
        projects = FakeProjectRepository(projects: [project])
        milestones = FakeMilestoneRepository(tasks: tasks)
    }

    private func makeViewModel() -> ProjectDetailViewModel {
        ViewModelFactory(container: AppContainer(
            taskRepository: tasks,
            projectRepository: projects,
            milestoneRepository: milestones,
            pomodoroRepository: sessions
        ))
        .makeProjectDetailViewModel(projectID: project.id)
    }

    @Test("Loading shows task progress, focus and milestone statistics")
    func loadShowsStatistics() async throws {
        let beta = Milestone(projectID: project.id, name: "Beta")
        try await milestones.save([beta])
        let done = TaskItem(title: "Done", status: .done, projectID: project.id, milestoneID: beta.id)
        let open = TaskItem(title: "Open", projectID: project.id)
        try await tasks.save(done)
        try await tasks.save(open)
        try await sessions.save([PomodoroSessionFixture.session(taskID: done.id, projectID: project.id, minutes: 25)])
        let viewModel = makeViewModel()

        await viewModel.load()

        let statistics = try #require(viewModel.statistics)
        #expect(statistics.totalTasks == 2)
        #expect(statistics.taskProgress == 0.5)
        #expect(statistics.focusedDuration == TimeInterval(25 * 60))
        #expect(viewModel.focusDuration(of: done) == TimeInterval(25 * 60))
        #expect(viewModel.milestones.first?.progress == 1)
    }

    @Test("Adding, moving and deleting milestones keeps positions consecutive")
    func milestoneActions() async throws {
        let viewModel = makeViewModel()
        await viewModel.load()

        for name in ["A", "B", "C"] {
            var milestone = viewModel.newMilestone()
            milestone.name = name
            #expect(await viewModel.save(milestone) == nil)
        }
        await viewModel.moveMilestones(from: [2], to: 0)
        #expect(viewModel.milestones.map(\.milestone.name) == ["C", "A", "B"])

        await viewModel.deleteMilestones(at: [1])
        #expect(viewModel.milestones.map(\.milestone.name) == ["C", "B"])
        #expect(viewModel.milestones.map(\.milestone.position) == [0, 1])
    }

    @Test("Changing the status stamps completion without touching task progress")
    func statusChange() async throws {
        let viewModel = makeViewModel()
        await viewModel.load()
        var milestone = viewModel.newMilestone()
        milestone.name = "Beta"
        _ = await viewModel.save(milestone)

        await viewModel.setStatus(.completed, of: try #require(viewModel.milestones.first).milestone)

        let stored = try #require(viewModel.milestones.first)
        #expect(stored.milestone.status == .completed)
        #expect(stored.milestone.completedAt != nil)
        #expect(viewModel.statistics?.milestoneProgress == 1)
    }

    @Test("Deleting the last milestone keeps the edit toggle available to leave edit mode")
    func editToggleAfterDeletingLastMilestone() async throws {
        let viewModel = makeViewModel()
        await viewModel.load()
        var milestone = viewModel.newMilestone()
        milestone.name = "Beta"
        _ = await viewModel.save(milestone)

        await viewModel.deleteMilestones(at: [0])

        #expect(viewModel.milestones.isEmpty)
        #expect(viewModel.allowsEditing(whileEditing: true))
        #expect(!viewModel.allowsEditing(whileEditing: false))
    }

    @Test("Milestones can't be added while statistics failed to load, so no position is duplicated")
    func addingNeedsLoadedMilestones() async throws {
        let alpha = Milestone(projectID: project.id, name: "Alpha", position: 0)
        try await milestones.save([alpha])
        sessions.failsOnFetch = true
        let viewModel = makeViewModel()
        await viewModel.load()

        var beta = viewModel.newMilestone()
        beta.name = "Beta"

        #expect(!viewModel.canEditMilestones)
        #expect(await viewModel.save(beta) != nil)
        #expect(milestones.milestones.values.map(\.id) == [alpha.id])

        sessions.failsOnFetch = false
        await viewModel.load()
        beta = viewModel.newMilestone()
        beta.name = "Beta"
        #expect(await viewModel.save(beta) == nil)
        #expect(viewModel.milestones.map(\.milestone.position) == [0, 1])
    }

    @Test("A failed milestone delete shows the error and keeps the stored list")
    func failedDeleteShowsStoredList() async throws {
        let viewModel = makeViewModel()
        await viewModel.load()
        for name in ["A", "B"] {
            var milestone = viewModel.newMilestone()
            milestone.name = name
            _ = await viewModel.save(milestone)
        }
        milestones.failsOnSave = true

        await viewModel.deleteMilestones(at: [0])

        #expect(viewModel.isShowingError)
        #expect(viewModel.canEditMilestones)
        #expect(viewModel.milestones.map(\.milestone.name) == ["A", "B"])
        #expect(viewModel.milestones.map(\.milestone.position) == [0, 1])
    }

    @Test("A failed milestone save returns the error and changes nothing")
    func failedSave() async {
        let viewModel = makeViewModel()
        await viewModel.load()
        milestones.failsOnSave = true
        var milestone = viewModel.newMilestone()
        milestone.name = "Beta"

        #expect(await viewModel.save(milestone) != nil)
        #expect(viewModel.milestones.isEmpty)
    }
}
