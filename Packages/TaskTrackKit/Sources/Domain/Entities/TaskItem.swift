import Foundation

/// Domain representation of a task. Every task belongs to a project.
public struct TaskItem: Identifiable, Equatable, Sendable {
    public let id: UUID
    public var title: String
    public var status: TaskStatus
    public var dueDate: Date
    public var assignee: String?
    public var projectID: UUID
    public let createdAt: Date
    /// Optional milestone of the same project the task works towards.
    public var milestoneID: UUID?

    public init(
        id: UUID = UUID(),
        title: String,
        status: TaskStatus = .todo,
        dueDate: Date = .now,
        assignee: String? = Assignee.defaultName,
        projectID: UUID,
        createdAt: Date = .now,
        milestoneID: UUID? = nil
    ) {
        self.id = id
        self.title = title
        self.status = status
        self.dueDate = dueDate
        self.assignee = assignee
        self.projectID = projectID
        self.createdAt = createdAt
        self.milestoneID = milestoneID
    }
}
