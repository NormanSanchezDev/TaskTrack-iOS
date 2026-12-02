@testable import Data
import Domain
import Foundation
import SwiftData
import Testing
import TestSupport

@Suite("SwiftData milestone repository", .tags(.data, .repository, .persistence, .milestones, .slow))
struct SwiftDataMilestoneRepositoryTests {
    private let container: ModelContainer
    private let projects: SwiftDataProjectRepository
    private let milestones: SwiftDataMilestoneRepository
    private let tasks: SwiftDataTaskRepository
    private let sessions: SwiftDataPomodoroRepository
    private let project = Project(name: "Work", details: "Office work")

    init() throws {
        container = try PersistenceController.makeContainer(inMemory: true)
        projects = SwiftDataProjectRepository(context: container.mainContext)
        milestones = SwiftDataMilestoneRepository(context: container.mainContext)
        tasks = SwiftDataTaskRepository(context: container.mainContext)
        sessions = SwiftDataPomodoroRepository(context: container.mainContext)
    }

    private func milestone(_ name: String, position: Int, projectID: UUID? = nil) -> Milestone {
        Milestone(projectID: projectID ?? project.id, name: name, position: position)
    }

    @Test("A project and its milestones are created together")
    func projectAndMilestonesAreCreatedTogether() async throws {
        try await projects.save(project, milestones: [milestone("Alpha", position: 0), milestone("Beta", position: 1)])

        #expect(try await projects.fetch(id: project.id) != nil)
        #expect(try await milestones.fetchAll(projectID: project.id).map(\.name) == ["Alpha", "Beta"])
    }

    @Test("A milestone owned by another project rolls back the whole creation")
    func failedCreationSavesNothing() async throws {
        let other = Project(name: "Home", details: "Chores")
        let foreign = milestone("Move", position: 0, projectID: other.id)
        try await projects.save(other, milestones: [foreign])

        let stolen = Milestone(id: foreign.id, projectID: project.id, name: foreign.name)
        await #expect(throws: DomainError.milestoneNotInProject) {
            try await projects.save(project, milestones: [milestone("Alpha", position: 0), stolen])
        }

        #expect(try await projects.fetch(id: project.id) == nil)
        #expect(try await milestones.fetchAll(projectID: other.id).map(\.name) == ["Move"])
    }

    @Test("Reordering is persisted")
    func reorderIsPersisted() async throws {
        let alpha = milestone("Alpha", position: 0)
        let beta = milestone("Beta", position: 1)
        try await projects.save(project, milestones: [alpha, beta])

        var movedAlpha = alpha
        movedAlpha.position = 1
        var movedBeta = beta
        movedBeta.position = 0
        try await milestones.save([movedAlpha, movedBeta])

        #expect(try await milestones.fetchAll(projectID: project.id).map(\.name) == ["Beta", "Alpha"])
    }

    @Test("Deleting a milestone keeps its tasks without milestone")
    func deletingMilestoneKeepsTasks() async throws {
        let alpha = milestone("Alpha", position: 0)
        try await projects.save(project, milestones: [alpha])
        let task = TaskItem(title: "Ship", projectID: project.id, milestoneID: alpha.id)
        try await tasks.save(task)
        #expect(try await tasks.fetch(id: task.id)?.milestoneID == alpha.id)

        try await milestones.delete(id: alpha.id, keeping: [])

        let stored = try #require(try await tasks.fetch(id: task.id))
        #expect(stored.milestoneID == nil)
    }

    @Test("Deleting a milestone stores the renumbered remaining ones in the same write")
    func deletingRenumbersRemaining() async throws {
        let alpha = milestone("Alpha", position: 0)
        let beta = milestone("Beta", position: 1)
        try await projects.save(project, milestones: [alpha, beta])

        var renumbered = beta
        renumbered.position = 0
        try await milestones.delete(id: alpha.id, keeping: [renumbered])

        let stored = try await milestones.fetchAll(projectID: project.id)
        #expect(stored.map(\.id) == [beta.id])
        #expect(stored.map(\.position) == [0])
    }

    @Test("A failed delete keeps the milestone and the original positions")
    func failedDeleteLeavesNoGap() async throws {
        let other = Project(name: "Home", details: "Chores")
        let foreign = milestone("Move", position: 0, projectID: other.id)
        try await projects.save(other, milestones: [foreign])
        let alpha = milestone("Alpha", position: 0)
        let beta = milestone("Beta", position: 1)
        try await projects.save(project, milestones: [alpha, beta])

        var renumbered = beta
        renumbered.position = 0
        let stolen = Milestone(id: foreign.id, projectID: project.id, name: foreign.name, position: 1)
        await #expect(throws: DomainError.milestoneNotInProject) {
            try await milestones.delete(id: alpha.id, keeping: [renumbered, stolen])
        }

        let stored = try await milestones.fetchAll(projectID: project.id)
        #expect(stored.map(\.id) == [alpha.id, beta.id])
        #expect(stored.map(\.position) == [0, 1])
    }

    @Test("Deleting a milestone keeps the Pomodoro sessions of its tasks")
    func deletingMilestoneKeepsSessions() async throws {
        let alpha = milestone("Alpha", position: 0)
        try await projects.save(project, milestones: [alpha])
        let task = TaskItem(title: "Ship", projectID: project.id, milestoneID: alpha.id)
        try await tasks.save(task)
        try await sessions.save([PomodoroSessionFixture.session(taskID: task.id, projectID: project.id, minutes: 25)])

        try await milestones.delete(id: alpha.id, keeping: [])

        let stored = try await sessions.fetchSessions(projectID: project.id, taskIDs: [task.id])
        #expect(stored.map(\.taskID) == [task.id])
        #expect(stored.first?.accumulatedFocusDuration == TimeInterval(25 * 60))
    }

    @Test("Editing a milestone persists its name, description, status and dates")
    func editingMilestoneIsPersisted() async throws {
        let alpha = milestone("Alpha", position: 0)
        try await projects.save(project, milestones: [alpha])
        let due = Date(timeIntervalSinceReferenceDate: 9_000)
        let completed = Date(timeIntervalSinceReferenceDate: 8_000)

        var edited = alpha
        edited.name = "Alpha 2"
        edited.details = "Public beta"
        edited.status = .completed
        edited.dueDate = due
        edited.completedAt = completed
        try await milestones.save([edited])

        let stored = try #require(try await milestones.fetchAll(projectID: project.id).first)
        #expect(stored.id == alpha.id)
        #expect(stored.name == "Alpha 2")
        #expect(stored.details == "Public beta")
        #expect(stored.status == .completed)
        #expect(stored.dueDate == due)
        #expect(stored.completedAt == completed)
        #expect(try container.mainContext.fetchCount(FetchDescriptor<MilestoneEntity>()) == 1)
    }

    @Test("Saving a project with milestones twice keeps one project and drops removed milestones")
    func savingTwiceKeepsOneRecord() async throws {
        let alpha = milestone("Alpha", position: 0)
        let beta = milestone("Beta", position: 1)
        try await projects.save(project, milestones: [alpha, beta])
        try await projects.save(project, milestones: [alpha, beta])
        try await projects.save(project, milestones: [beta])

        #expect(try container.mainContext.fetchCount(FetchDescriptor<ProjectEntity>()) == 1)
        #expect(try container.mainContext.fetchCount(FetchDescriptor<MilestoneEntity>()) == 1)
        #expect(try await milestones.fetchAll(projectID: project.id).map(\.id) == [beta.id])
    }

    @Test("Project sessions include those recorded in the project and those of its current tasks only")
    func projectSessionsQuery() async throws {
        let other = UUID()
        let movedIn = UUID()
        let unrelated = PomodoroSessionFixture.session(taskID: UUID(), projectID: other, minutes: 5)
        try await sessions.save([
            PomodoroSessionFixture.session(taskID: UUID(), projectID: project.id, minutes: 10),
            PomodoroSessionFixture.session(taskID: movedIn, projectID: other, minutes: 20),
            unrelated
        ])

        let stored = try await sessions.fetchSessions(projectID: project.id, taskIDs: [movedIn])

        #expect(stored.count == 2)
        #expect(!stored.map(\.id).contains(unrelated.id))
    }

    @Test("Deleting a project deletes its milestones")
    func deletingProjectDeletesMilestones() async throws {
        try await projects.save(project, milestones: [milestone("Alpha", position: 0)])

        try await projects.delete(id: project.id)

        #expect(try await milestones.fetchAll(projectID: project.id).isEmpty)
        let orphans = try container.mainContext.fetchCount(FetchDescriptor<MilestoneEntity>())
        #expect(orphans == 0)
    }

    @Test("Editing a project keeps its milestones, tasks and Pomodoro sessions")
    func editingProjectKeepsRelatedData() async throws {
        let alpha = milestone("Alpha", position: 0)
        try await projects.save(project, milestones: [alpha])
        let task = TaskItem(title: "Ship", projectID: project.id, milestoneID: alpha.id)
        try await tasks.save(task)
        try await sessions.save([PomodoroSessionFixture.session(taskID: task.id, projectID: project.id, minutes: 25)])

        var edited = project
        edited.name = "Office"
        edited.details = "New purpose"
        try await projects.save(edited)

        #expect(try await projects.fetch(id: project.id)?.details == "New purpose")
        #expect(try await milestones.fetchAll(projectID: project.id).map(\.id) == [alpha.id])
        #expect(try await tasks.fetch(id: task.id)?.milestoneID == alpha.id)
        #expect(try await sessions.fetchSessions(projectID: project.id, taskIDs: [task.id]).count == 1)
    }

    @Test("Moving a task to another project clears its milestone")
    func movingTaskClearsMilestone() async throws {
        let other = Project(name: "Home", details: "Chores")
        let alpha = milestone("Alpha", position: 0)
        try await projects.save(project, milestones: [alpha])
        try await projects.save(other)
        var task = TaskItem(title: "Ship", projectID: project.id, milestoneID: alpha.id)
        try await tasks.save(task)

        task.projectID = other.id
        try await tasks.save(task)

        let stored = try #require(try await tasks.fetch(id: task.id))
        #expect(stored.projectID == other.id)
        #expect(stored.milestoneID == nil)
    }
}
