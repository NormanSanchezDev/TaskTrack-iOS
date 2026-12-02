import Foundation

/// Builds ``ProjectStatistics`` from stored data, counting each completed focus session once.
///
/// A session counts for the task it was recorded for while that task is in the project, and
/// for the task's current milestone. A session whose task was deleted counts only for the
/// project it was recorded in. A session whose task moved to another project counts there.
public enum ProjectStatisticsCalculator {
    /// - Parameters:
    ///   - tasks: The project's current tasks.
    ///   - sessions: Candidate sessions; the focus rule of ``FocusStatistics`` filters them.
    ///   - deletedTaskIDs: Tasks that no longer exist anywhere.
    public static func statistics(
        projectID: UUID,
        tasks: [TaskItem],
        milestones: [Milestone],
        sessions: [PomodoroSession],
        deletedTaskIDs: Set<UUID>
    ) -> ProjectStatistics {
        let tasksByID = Dictionary(uniqueKeysWithValues: tasks.map { ($0.id, $0) })
        var project = FocusStatistics()
        var byTask: [UUID: FocusStatistics] = [:]
        for session in unique(sessions) {
            if tasksByID[session.taskID] != nil {
                project.record(session)
                byTask[session.taskID, default: FocusStatistics()].record(session)
            } else if session.projectID == projectID, deletedTaskIDs.contains(session.taskID) {
                project.record(session)
            }
        }
        let focusedDurationByTask = byTask.mapValues(\.completedFocusDuration)
        return ProjectStatistics(
            focusedDuration: project.completedFocusDuration,
            completedPomodoros: project.completedSessions,
            totalTasks: tasks.count,
            completedTasks: tasks.filter(isCompleted).count,
            milestones: milestones
                .sorted { $0.position < $1.position }
                .map { milestoneStatistics($0, tasks: tasks, focusedDurationByTask: focusedDurationByTask) },
            focusedDurationByTask: focusedDurationByTask
        )
    }

    private static func milestoneStatistics(
        _ milestone: Milestone,
        tasks: [TaskItem],
        focusedDurationByTask: [UUID: TimeInterval]
    ) -> MilestoneStatistics {
        let milestoneTasks = tasks.filter { $0.milestoneID == milestone.id }
        return MilestoneStatistics(
            milestone: milestone,
            totalTasks: milestoneTasks.count,
            completedTasks: milestoneTasks.filter(isCompleted).count,
            focusedDuration: milestoneTasks.reduce(0) { $0 + (focusedDurationByTask[$1.id] ?? 0) }
        )
    }

    private static func isCompleted(_ task: TaskItem) -> Bool {
        task.status == .done
    }

    private static func unique(_ sessions: [PomodoroSession]) -> [PomodoroSession] {
        var seen = Set<UUID>()
        return sessions.filter { seen.insert($0.id).inserted }
    }
}
