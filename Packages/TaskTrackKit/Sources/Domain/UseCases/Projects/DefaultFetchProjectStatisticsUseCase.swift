import Foundation

public struct DefaultFetchProjectStatisticsUseCase: FetchProjectStatisticsUseCase {
    private let taskRepository: any TaskRepository
    private let milestoneRepository: any MilestoneRepository
    private let pomodoroRepository: any PomodoroRepository

    public init(
        taskRepository: any TaskRepository,
        milestoneRepository: any MilestoneRepository,
        pomodoroRepository: any PomodoroRepository
    ) {
        self.taskRepository = taskRepository
        self.milestoneRepository = milestoneRepository
        self.pomodoroRepository = pomodoroRepository
    }

    public func callAsFunction(projectID: UUID) async throws -> ProjectStatistics {
        let tasks = try await taskRepository.fetchAll(projectID: projectID)
        let taskIDs = Set(tasks.map(\.id))
        let sessions = try await pomodoroRepository.fetchSessions(projectID: projectID, taskIDs: taskIDs)
        return ProjectStatisticsCalculator.statistics(
            projectID: projectID,
            tasks: tasks,
            milestones: try await milestoneRepository.fetchAll(projectID: projectID),
            sessions: sessions,
            deletedTaskIDs: try await deletedTaskIDs(among: sessions, excluding: taskIDs)
        )
    }

    private func deletedTaskIDs(among sessions: [PomodoroSession], excluding current: Set<UUID>) async throws -> Set<UUID> {
        var deleted = Set<UUID>()
        for taskID in Set(sessions.map(\.taskID)).subtracting(current) {
            if try await taskRepository.fetch(id: taskID) == nil {
                deleted.insert(taskID)
            }
        }
        return deleted
    }
}
