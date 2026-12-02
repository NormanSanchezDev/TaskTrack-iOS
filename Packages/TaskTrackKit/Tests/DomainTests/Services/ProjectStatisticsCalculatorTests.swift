import Domain
import Foundation
import Testing
import TestSupport

@Suite("Project statistics calculator", .tags(.domain, .projects, .milestones))
struct ProjectStatisticsCalculatorTests {
    private let projectID = UUID()

    private func tasks(total: Int, done: Int, milestoneID: UUID? = nil) -> [TaskItem] {
        (0..<total).map { index in
            TaskItem(title: "Task \(index)", status: index < done ? .done : .todo, projectID: projectID, milestoneID: milestoneID)
        }
    }

    private func statistics(
        tasks: [TaskItem],
        milestones: [Milestone] = [],
        sessions: [PomodoroSession] = [],
        deletedTaskIDs: Set<UUID> = []
    ) -> ProjectStatistics {
        ProjectStatisticsCalculator.statistics(
            projectID: projectID,
            tasks: tasks,
            milestones: milestones,
            sessions: sessions,
            deletedTaskIDs: deletedTaskIDs
        )
    }

    @Test("Task progress is completed over total", arguments: [(10, 4, 0.4), (5, 3, 0.6), (0, 0, 0.0)])
    func taskProgress(total: Int, done: Int, expected: Double) {
        let result = statistics(tasks: tasks(total: total, done: done))

        #expect(result.totalTasks == total)
        #expect(result.completedTasks == done)
        #expect(abs(result.taskProgress - expected) < 0.0001)
    }

    @Test("Milestone progress counts completed milestones and ignores canceled ones")
    func milestoneProgress() {
        let milestones = [
            Milestone(projectID: projectID, name: "A", status: .completed, position: 0),
            Milestone(projectID: projectID, name: "B", status: .inProgress, position: 1),
            Milestone(projectID: projectID, name: "C", status: .canceled, position: 2)
        ]

        let result = statistics(tasks: [], milestones: milestones)

        #expect(result.totalMilestones == 3)
        #expect(result.completedMilestones == 1)
        #expect(result.milestoneProgress == 0.5)
    }

    @Test("Focus adds up per milestone and per project, including tasks without a milestone")
    func focusAddsUp() {
        let milestone = Milestone(projectID: projectID, name: "Beta")
        let first = TaskItem(title: "One", projectID: projectID, milestoneID: milestone.id)
        let second = TaskItem(title: "Two", status: .done, projectID: projectID, milestoneID: milestone.id)
        let loose = TaskItem(title: "Loose", projectID: projectID)
        let sessions = [
            PomodoroSessionFixture.session(taskID: first.id, projectID: projectID, minutes: 50),
            PomodoroSessionFixture.session(taskID: second.id, projectID: projectID, minutes: 75),
            PomodoroSessionFixture.session(taskID: loose.id, projectID: projectID, minutes: 25)
        ]

        let result = statistics(tasks: [first, second, loose], milestones: [milestone], sessions: sessions)

        let milestoneStatistics = result.milestones.first
        #expect(milestoneStatistics?.focusedDuration == TimeInterval(125 * 60))
        #expect(milestoneStatistics?.totalTasks == 2)
        #expect(milestoneStatistics?.completedTasks == 1)
        #expect(result.focusedDuration == 150 * 60)
        #expect(result.completedPomodoros == 3)
        #expect(result.focusedDurationByTask[loose.id] == TimeInterval(25 * 60))
    }

    @Test("Breaks and interrupted sessions add no focus")
    func breaksAndInterruptionsAreExcluded() {
        let task = TaskItem(title: "One", projectID: projectID)
        let sessions = [
            PomodoroSessionFixture.session(taskID: task.id, projectID: projectID, minutes: 25),
            PomodoroSessionFixture.session(taskID: task.id, projectID: projectID, minutes: 5, isBreak: true),
            PomodoroSessionFixture.session(taskID: task.id, projectID: projectID, minutes: 10, status: .interrupted),
            PomodoroSessionFixture.session(taskID: task.id, projectID: projectID, minutes: 25, status: .canceled)
        ]

        let result = statistics(tasks: [task], sessions: sessions)

        #expect(result.focusedDuration == 25 * 60)
        #expect(result.completedPomodoros == 1)
    }

    @Test("A session counts once even if it is passed twice")
    func duplicateSessionsCountOnce() {
        let task = TaskItem(title: "One", projectID: projectID)
        let session = PomodoroSessionFixture.session(taskID: task.id, projectID: projectID, minutes: 25)

        let result = statistics(tasks: [task], sessions: [session, session])

        #expect(result.focusedDuration == 25 * 60)
    }

    @Test("A task moved here brings its focus and a task moved away takes it")
    func movedTasksCarryTheirFocus() {
        let otherProject = UUID()
        let movedIn = TaskItem(title: "In", projectID: projectID)
        let movedOut = UUID()
        let sessions = [
            PomodoroSessionFixture.session(taskID: movedIn.id, projectID: otherProject, minutes: 25),
            PomodoroSessionFixture.session(taskID: movedOut, projectID: projectID, minutes: 50)
        ]

        let result = statistics(tasks: [movedIn], sessions: sessions)

        #expect(result.focusedDuration == 25 * 60)
    }

    @Test("A deleted task's focus stays in the project but in no milestone")
    func deletedTaskFocusStaysInProject() {
        let milestone = Milestone(projectID: projectID, name: "Beta")
        let deleted = UUID()
        let session = PomodoroSessionFixture.session(taskID: deleted, projectID: projectID, minutes: 25)

        let result = statistics(tasks: [], milestones: [milestone], sessions: [session], deletedTaskIDs: [deleted])

        #expect(result.focusedDuration == 25 * 60)
        #expect(result.milestones.first?.focusedDuration == 0)
    }

    @Test("A milestone with 50, 75 and 25 minutes shows 150 while a loose task's 30 only reaches the project")
    func milestoneAndLooseTaskFocus() {
        let milestone = Milestone(projectID: projectID, name: "Beta")
        let milestoneTasks = tasks(total: 3, done: 0, milestoneID: milestone.id)
        let loose = TaskItem(title: "Loose", projectID: projectID)
        let sessions = zip(milestoneTasks, [50.0, 75, 25]).map { task, minutes in
            PomodoroSessionFixture.session(taskID: task.id, projectID: projectID, minutes: minutes)
        } + [PomodoroSessionFixture.session(taskID: loose.id, projectID: projectID, minutes: 30)]

        let result = statistics(tasks: milestoneTasks + [loose], milestones: [milestone], sessions: sessions)

        #expect(result.focusedDuration == 180 * 60)
        #expect(result.completedPomodoros == 4)
        #expect(result.milestones.first?.focusedDuration == TimeInterval(150 * 60))
    }

    @Test("Milestone progress is its done tasks over its tasks, whatever its status", arguments: [
        (5, 3, MilestoneStatus.pending, 0.6),
        (10, 4, MilestoneStatus.completed, 0.4),
        (0, 0, MilestoneStatus.completed, 0.0)
    ])
    func milestoneTaskProgress(total: Int, done: Int, status: MilestoneStatus, expected: Double) throws {
        let milestone = Milestone(projectID: projectID, name: "Beta", status: status)
        let others = tasks(total: 2, done: 2)

        let result = statistics(tasks: tasks(total: total, done: done, milestoneID: milestone.id) + others, milestones: [milestone])

        let milestoneStatistics = try #require(result.milestones.first)
        #expect(milestoneStatistics.totalTasks == total)
        #expect(milestoneStatistics.completedTasks == done)
        #expect(abs(milestoneStatistics.progress - expected) < 0.0001)
    }

    @Test("Completed focus closed from the schedule counts like observed focus")
    func scheduledFocusCounts() {
        let task = TaskItem(title: "One", projectID: projectID)
        var scheduled = PomodoroSessionFixture.session(taskID: task.id, projectID: projectID, minutes: 25)
        scheduled.verification = .scheduled
        let observed = PomodoroSessionFixture.session(taskID: task.id, projectID: projectID, minutes: 25)

        let result = statistics(tasks: [task], sessions: [scheduled, observed])

        #expect(result.focusedDuration == 50 * 60)
        #expect(result.completedPomodoros == 2)
    }

    @Test("Milestones are returned in position order")
    func milestonesAreOrdered() {
        let milestones = [
            Milestone(projectID: projectID, name: "Second", position: 1),
            Milestone(projectID: projectID, name: "First", position: 0)
        ]

        let result = statistics(tasks: [], milestones: milestones)

        #expect(result.milestones.map(\.milestone.name) == ["First", "Second"])
    }
}
