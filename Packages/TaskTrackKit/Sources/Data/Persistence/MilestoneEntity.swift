import Domain
import Foundation
import SwiftData

/// SwiftData storage model for a milestone. Deleting it keeps its tasks, without a milestone.
@Model
final class MilestoneEntity {
    @Attribute(.unique) var id: UUID = UUID()
    var name: String = ""
    var details: String?
    var statusRaw: String = MilestoneStatus.pending.rawValue
    var dueDate: Date?
    var position: Int = 0
    var createdAt: Date = Date.distantPast
    var completedAt: Date?
    var project: ProjectEntity?

    @Relationship(deleteRule: .nullify, inverse: \TaskEntity.milestone)
    var tasks: [TaskEntity] = []

    init(id: UUID, project: ProjectEntity) {
        self.id = id
        self.project = project
    }
}
