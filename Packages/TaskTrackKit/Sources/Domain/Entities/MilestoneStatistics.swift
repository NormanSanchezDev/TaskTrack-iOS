import Foundation

public struct MilestoneStatistics: Identifiable, Equatable, Sendable {
    public let milestone: Milestone
    public let totalTasks: Int
    public let completedTasks: Int
    public let focusedDuration: TimeInterval

    public var id: UUID { milestone.id }

    /// Completed tasks over the milestone's tasks, from `0` to `1`. Independent of ``Milestone/status``.
    public var progress: Double { ProjectStatistics.fraction(completedTasks, of: totalTasks) }

    public init(milestone: Milestone, totalTasks: Int, completedTasks: Int, focusedDuration: TimeInterval) {
        self.milestone = milestone
        self.totalTasks = totalTasks
        self.completedTasks = completedTasks
        self.focusedDuration = focusedDuration
    }
}
