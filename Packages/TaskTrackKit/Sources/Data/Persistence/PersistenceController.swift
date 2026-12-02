import Domain
import Foundation
import SwiftData

/// Builds the local SwiftData container used by the repositories.
public enum PersistenceController {
    static var schema: Schema {
        Schema([ProjectEntity.self, MilestoneEntity.self, TaskEntity.self, PomodoroSessionEntity.self])
    }

    /// - Parameter inMemory: Pass `true` for previews and tests, so nothing is written to disk.
    /// - Returns: A container with the project, milestone, task and Pomodoro session schema.
    ///   Stores from earlier versions open through lightweight migration: every added attribute has a default.
    public static func makeContainer(inMemory: Bool = false) throws -> ModelContainer {
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: inMemory)
        return try ModelContainer(for: schema, configurations: [configuration])
    }
}
