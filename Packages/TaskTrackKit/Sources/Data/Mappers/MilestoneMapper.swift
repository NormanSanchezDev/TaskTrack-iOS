import Domain
import Foundation

enum MilestoneMapper {
    /// - Returns: `nil` if the entity has no project.
    static func toDomain(_ entity: MilestoneEntity) -> Milestone? {
        guard let projectID = entity.project?.id else { return nil }
        return Milestone(
            id: entity.id,
            projectID: projectID,
            name: entity.name,
            details: entity.details,
            status: MilestoneStatus(rawValue: entity.statusRaw) ?? .pending,
            dueDate: entity.dueDate,
            position: entity.position,
            createdAt: entity.createdAt,
            completedAt: entity.completedAt
        )
    }

    static func makeEntity(from milestone: Milestone, project: ProjectEntity) -> MilestoneEntity {
        let entity = MilestoneEntity(id: milestone.id, project: project)
        apply(milestone, to: entity)
        return entity
    }

    static func apply(_ milestone: Milestone, to entity: MilestoneEntity) {
        entity.name = milestone.name
        entity.details = milestone.details
        entity.statusRaw = milestone.status.rawValue
        entity.dueDate = milestone.dueDate
        entity.position = milestone.position
        entity.createdAt = milestone.createdAt
        entity.completedAt = milestone.completedAt
    }
}
