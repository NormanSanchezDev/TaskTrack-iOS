import Foundation

/// A meaningful outcome of a project. Tasks reach it; deleting it keeps those tasks.
public struct Milestone: Identifiable, Equatable, Hashable, Sendable {
    public let id: UUID
    public let projectID: UUID
    public var name: String
    public var details: String?
    public var status: MilestoneStatus
    public var dueDate: Date?
    /// Zero-based order inside the project.
    public var position: Int
    public let createdAt: Date
    /// Set when the status becomes ``MilestoneStatus/completed`` and cleared when it leaves it.
    public var completedAt: Date?

    public init(
        id: UUID = UUID(),
        projectID: UUID,
        name: String,
        details: String? = nil,
        status: MilestoneStatus = .pending,
        dueDate: Date? = nil,
        position: Int = 0,
        createdAt: Date = .now,
        completedAt: Date? = nil
    ) {
        self.id = id
        self.projectID = projectID
        self.name = name
        self.details = details
        self.status = status
        self.dueDate = dueDate
        self.position = position
        self.createdAt = createdAt
        self.completedAt = completedAt
    }

    /// Keeps the stored completion date while still completed, stamps `now` on entering
    /// ``MilestoneStatus/completed`` and clears it on leaving.
    func stampingCompletion(previous: Milestone?, now: Date) -> Milestone {
        var milestone = self
        guard status == .completed else {
            milestone.completedAt = nil
            return milestone
        }
        milestone.completedAt = previous?.status == .completed ? previous?.completedAt ?? now : now
        return milestone
    }
}
