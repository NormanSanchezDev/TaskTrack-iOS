import Domain
import Foundation
import SwiftData

/// Store layout shipped before project descriptions and milestones, kept to write legacy stores in tests.
enum LegacyStoreSchema {
    static var schema: Schema {
        Schema([ProjectEntity.self, TaskEntity.self, PomodoroSessionEntity.self])
    }

    @Model
    final class ProjectEntity {
        @Attribute(.unique) var id: UUID
        var name: String
        var colorHex: String
        var emoji: String = ProjectEmoji.defaultValue
        var isDefault: Bool
        var createdAt: Date

        @Relationship(deleteRule: .cascade, inverse: \TaskEntity.project)
        var tasks: [TaskEntity] = []

        init(id: UUID, name: String, colorHex: String, emoji: String, isDefault: Bool, createdAt: Date) {
            self.id = id
            self.name = name
            self.colorHex = colorHex
            self.emoji = emoji
            self.isDefault = isDefault
            self.createdAt = createdAt
        }
    }

    @Model
    final class TaskEntity {
        @Attribute(.unique) var id: UUID
        var title: String
        var statusRaw: String
        var dueDate: Date
        var assignee: String?
        var createdAt: Date
        var project: ProjectEntity?

        init(id: UUID, title: String, statusRaw: String, dueDate: Date, createdAt: Date, project: ProjectEntity?) {
            self.id = id
            self.title = title
            self.statusRaw = statusRaw
            self.dueDate = dueDate
            self.createdAt = createdAt
            self.project = project
        }
    }

    @Model
    final class PomodoroSessionEntity {
        #Unique<PomodoroSessionEntity>([\.cycleID, \.segmentIndex])

        var id: UUID = UUID()
        var cycleID: UUID = UUID()
        var taskID: UUID = UUID()
        var projectID: UUID = UUID()
        var segmentIndex: Int = 0
        var phaseRaw: String = PomodoroPhase.focus.rawValue
        var focusSessionNumber: Int = 1
        var startedAt: Date = Date.distantPast
        var expectedEndAt: Date?
        var completedAt: Date?
        var accumulatedFocusDuration: Double = 0
        var remainingDuration: Double = 0
        var statusRaw: String = PomodoroSessionStatus.active.rawValue
        var verificationRaw: String?

        init(id: UUID, cycleID: UUID, segmentIndex: Int) {
            self.id = id
            self.cycleID = cycleID
            self.segmentIndex = segmentIndex
        }
    }
}
