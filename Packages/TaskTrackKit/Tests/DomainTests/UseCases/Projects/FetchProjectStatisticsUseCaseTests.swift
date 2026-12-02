import Domain
import Foundation
import Testing
import TestSupport

@Suite("Fetch project statistics use case", .tags(.domain, .useCase, .projects))
struct FetchProjectStatisticsUseCaseTests {
    @Test("Focus of a deleted task stays in its project and a task moved away takes its focus")
    func attributionFollowsTasks() async throws {
        let projectID = UUID()
        let otherProjectID = UUID()
        let kept = TaskItem(title: "Kept", projectID: projectID)
        let movedAway = TaskItem(title: "Moved", projectID: otherProjectID)
        let deletedID = UUID()
        let tasks = FakeTaskRepository(tasks: [kept, movedAway])
        let sessions = FakePomodoroRepository(sessions: [
            PomodoroSessionFixture.session(taskID: kept.id, projectID: projectID, minutes: 25),
            PomodoroSessionFixture.session(taskID: movedAway.id, projectID: projectID, minutes: 50),
            PomodoroSessionFixture.session(taskID: deletedID, projectID: projectID, minutes: 10)
        ])
        let fetchStatistics = DefaultFetchProjectStatisticsUseCase(
            taskRepository: tasks,
            milestoneRepository: FakeMilestoneRepository(),
            pomodoroRepository: sessions
        )

        let statistics = try await fetchStatistics(projectID: projectID)
        let other = try await fetchStatistics(projectID: otherProjectID)

        #expect(statistics.focusedDuration == 35 * 60)
        #expect(statistics.completedPomodoros == 2)
        #expect(other.focusedDuration == 50 * 60)
    }
}
