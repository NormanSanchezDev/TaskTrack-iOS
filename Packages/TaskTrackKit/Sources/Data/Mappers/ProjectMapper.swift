import Domain
import Foundation

enum ProjectMapper {
    static func toDomain(_ entity: ProjectEntity) -> Project {
        Project(
            id: entity.id,
            name: entity.name,
            details: entity.details,
            colorHex: entity.colorHex,
            emoji: entity.emoji,
            isDefault: entity.isDefault,
            createdAt: entity.createdAt,
            updatedAt: entity.updatedAt ?? entity.createdAt
        )
    }

    static func makeEntity(from project: Project) -> ProjectEntity {
        ProjectEntity(
            id: project.id,
            name: project.name,
            details: project.details,
            colorHex: project.colorHex,
            emoji: project.emoji,
            isDefault: project.isDefault,
            createdAt: project.createdAt,
            updatedAt: project.updatedAt
        )
    }

    static func apply(_ project: Project, to entity: ProjectEntity) {
        entity.name = project.name
        entity.details = project.details
        entity.colorHex = project.colorHex
        entity.emoji = project.emoji
        entity.updatedAt = project.updatedAt
    }
}
