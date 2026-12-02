import Domain
import Foundation
import Testing
import TestSupport

@Suite("Milestone use cases", .tags(.domain, .useCase, .projects, .milestones))
struct MilestoneUseCasesTests {
    private let project = Project(name: "Work", details: "Office work")
    private let clock = FakeClock(date: Date(timeIntervalSinceReferenceDate: 1_000))
    private let tasks = FakeTaskRepository()
    private let projects: FakeProjectRepository
    private let milestones: FakeMilestoneRepository

    init() {
        projects = FakeProjectRepository(projects: [project])
        milestones = FakeMilestoneRepository(tasks: tasks)
    }

    private var saveMilestones: DefaultSaveMilestonesUseCase {
        DefaultSaveMilestonesUseCase(milestoneRepository: milestones, projectRepository: projects, now: clock.now)
    }

    private var deleteMilestone: DefaultDeleteMilestoneUseCase {
        DefaultDeleteMilestoneUseCase(repository: milestones)
    }

    private var fetchMilestones: DefaultFetchMilestonesUseCase {
        DefaultFetchMilestonesUseCase(repository: milestones)
    }

    private func named(_ names: String...) -> [Milestone] {
        names.map { Milestone(projectID: project.id, name: $0) }
    }

    @Test("Saving renumbers positions by list order and fetching returns that order")
    func savingRenumbers() async throws {
        let saved = try await saveMilestones(named("A", "B", "C"), projectID: project.id)

        let moved = [saved[2], saved[0], saved[1]]
        _ = try await saveMilestones(moved, projectID: project.id)

        let fetched = try await fetchMilestones(projectID: project.id)
        #expect(fetched.map(\.name) == ["C", "A", "B"])
        #expect(fetched.map(\.position) == [0, 1, 2])
    }

    @Test("Deleting renumbers the remaining milestones and leaves their tasks without milestone")
    func deletingRenumbers() async throws {
        let saved = try await saveMilestones(named("A", "B", "C"), projectID: project.id)
        let task = TaskItem(title: "Ship", projectID: project.id, milestoneID: saved[1].id)
        try await tasks.save(task)

        let remaining = try await deleteMilestone(saved[1])

        #expect(remaining.map(\.name) == ["A", "C"])
        #expect(remaining.map(\.position) == [0, 1])
        #expect(tasks.tasks[task.id]?.milestoneID == nil)
        #expect(tasks.tasks[task.id] != nil)
    }

    @Test("Deleting writes the removal and the renumbering once, or nothing when the write fails")
    func deletingWritesOnce() async throws {
        let saved = try await saveMilestones(named("A", "B", "C"), projectID: project.id)
        let savesBefore = milestones.saveCount

        milestones.failsOnSave = true
        await #expect(throws: FakeMilestoneRepository.SaveFailed.self) {
            try await deleteMilestone(saved[0])
        }
        #expect(milestones.milestones.count == 3)

        milestones.failsOnSave = false
        _ = try await deleteMilestone(saved[0])

        #expect(milestones.saveCount == savesBefore + 1)
        let stored = try await fetchMilestones(projectID: project.id)
        #expect(stored.map(\.name) == ["B", "C"])
        #expect(stored.map(\.position) == [0, 1])
    }

    @Test("Completing stamps completedAt once and leaving completed clears it")
    func completionDate() async throws {
        var milestone = try await saveMilestones(named("A"), projectID: project.id)[0]
        #expect(milestone.completedAt == nil)

        milestone.status = .completed
        milestone = try await saveMilestones([milestone], projectID: project.id)[0]
        let completedAt = try #require(milestone.completedAt)
        #expect(completedAt == clock.date)

        clock.advance(by: 60)
        milestone.name = "Renamed"
        milestone = try await saveMilestones([milestone], projectID: project.id)[0]
        #expect(milestone.completedAt == completedAt)

        milestone.status = .inProgress
        milestone = try await saveMilestones([milestone], projectID: project.id)[0]
        #expect(milestone.completedAt == nil)
    }

    @Test("A milestone of another project is rejected and nothing is saved")
    func otherProjectIsRejected() async {
        let foreign = Milestone(projectID: UUID(), name: "Elsewhere")

        await #expect(throws: DomainError.milestoneNotInProject) {
            try await saveMilestones([foreign], projectID: project.id)
        }
        #expect(milestones.milestones.isEmpty)
    }

    @Test("An unknown project throws projectNotFound")
    func unknownProjectThrows() async {
        await #expect(throws: DomainError.projectNotFound) {
            try await saveMilestones([], projectID: UUID())
        }
    }

    @Test("Milestone names follow the project name rules", arguments: [
        ("", DomainError.emptyName),
        ("   ", DomainError.emptyName),
        (String(repeating: "m", count: 101), DomainError.nameTooLong)
    ])
    func invalidNamesAreRejected(name: String, error: DomainError) async {
        await #expect(throws: error) {
            try await saveMilestones(named(name), projectID: project.id)
        }
        #expect(milestones.milestones.isEmpty)
    }

    @Test("Milestone descriptions are optional but limited to 1000 characters")
    func descriptionLimit() async throws {
        let blank = Milestone(projectID: project.id, name: "A", details: "   ")
        let saved = try await saveMilestones([blank], projectID: project.id)
        #expect(saved[0].details == nil)

        let long = Milestone(projectID: project.id, name: "B", details: String(repeating: "d", count: 1001))
        await #expect(throws: DomainError.descriptionTooLong) {
            try await saveMilestones([long], projectID: project.id)
        }
    }
}
