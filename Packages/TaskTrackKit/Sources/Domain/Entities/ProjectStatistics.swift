import Foundation

/// Totals computed from stored tasks, milestones and completed focus sessions. Nothing here is persisted.
public struct ProjectStatistics: Equatable, Sendable {
    public let focusedDuration: TimeInterval
    public let completedPomodoros: Int
    public let totalTasks: Int
    public let completedTasks: Int
    /// Ordered by ``Milestone/position``.
    public let milestones: [MilestoneStatistics]
    public let focusedDurationByTask: [UUID: TimeInterval]

    public var totalMilestones: Int { milestones.count }

    public var completedMilestones: Int {
        milestones.filter { $0.milestone.status == .completed }.count
    }

    /// Completed tasks over all tasks, from `0` to `1`. Focused time never affects it.
    public var taskProgress: Double { Self.fraction(completedTasks, of: totalTasks) }

    /// Completed milestones over milestones that aren't canceled, from `0` to `1`.
    public var milestoneProgress: Double {
        let active = milestones.filter { $0.milestone.status != .canceled }.count
        return Self.fraction(completedMilestones, of: active)
    }

    public init(
        focusedDuration: TimeInterval = 0,
        completedPomodoros: Int = 0,
        totalTasks: Int = 0,
        completedTasks: Int = 0,
        milestones: [MilestoneStatistics] = [],
        focusedDurationByTask: [UUID: TimeInterval] = [:]
    ) {
        self.focusedDuration = focusedDuration
        self.completedPomodoros = completedPomodoros
        self.totalTasks = totalTasks
        self.completedTasks = completedTasks
        self.milestones = milestones
        self.focusedDurationByTask = focusedDurationByTask
    }

    /// - Returns: `0` when `total` is `0`.
    static func fraction(_ part: Int, of total: Int) -> Double {
        total == 0 ? 0 : Double(part) / Double(total)
    }
}
