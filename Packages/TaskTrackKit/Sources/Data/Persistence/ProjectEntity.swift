import Domain
import Foundation
import SwiftData

/// SwiftData storage model for a project. Deleting it cascades to its tasks and milestones.
@Model
final class ProjectEntity {
    @Attribute(.unique) var id: UUID
    var name: String
    var details: String = ""
    var colorHex: String
    var emoji: String = ProjectEmoji.defaultValue
    var isDefault: Bool
    var createdAt: Date
    /// `nil` for projects stored before this attribute existed.
    var updatedAt: Date?

    @Relationship(deleteRule: .cascade, inverse: \TaskEntity.project)
    var tasks: [TaskEntity] = []

    @Relationship(deleteRule: .cascade, inverse: \MilestoneEntity.project)
    var milestones: [MilestoneEntity] = []

    init(
        id: UUID,
        name: String,
        details: String = "",
        colorHex: String,
        emoji: String,
        isDefault: Bool,
        createdAt: Date,
        updatedAt: Date? = nil
    ) {
        self.id = id
        self.name = name
        self.details = details
        self.colorHex = colorHex
        self.emoji = emoji
        self.isDefault = isDefault
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}
