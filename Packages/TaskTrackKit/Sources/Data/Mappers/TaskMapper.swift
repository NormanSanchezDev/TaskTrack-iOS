import Domain
import Foundation

enum TaskMapper {
    /// - Parameter entity: The stored task.
    /// - Returns: The domain task, or `nil` if the entity has no project.
    static func toDomain(_ entity: TaskEntity) -> TaskItem? {
        guard let projectID = entity.project?.id else { return nil }
        return TaskItem(
            id: entity.id,
            title: entity.title,
            status: TaskStatus(rawValue: entity.statusRaw) ?? .todo,
            dueDate: entity.dueDate,
            assignee: entity.assignee,
            projectID: projectID,
            createdAt: entity.createdAt,
            milestoneID: entity.milestone?.id
        )
    }

    static func makeEntity(from task: TaskItem, project: ProjectEntity, milestone: MilestoneEntity?) -> TaskEntity {
        let entity = TaskEntity(
            id: task.id,
            title: task.title,
            statusRaw: task.status.rawValue,
            dueDate: task.dueDate,
            assignee: task.assignee,
            createdAt: task.createdAt,
            project: project
        )
        entity.milestone = milestone
        return entity
    }

    static func apply(_ task: TaskItem, project: ProjectEntity, milestone: MilestoneEntity?, to entity: TaskEntity) {
        entity.title = task.title
        entity.statusRaw = task.status.rawValue
        entity.dueDate = task.dueDate
        entity.assignee = task.assignee
        entity.project = project
        entity.milestone = milestone
    }
}
