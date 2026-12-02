import Domain
import Foundation
import SwiftData

/// Builds the local SwiftData container used by the repositories.
public enum PersistenceController {
    /// - Parameter inMemory: Pass `true` for previews and tests, so nothing is written to disk.
    /// - Returns: A container with the project, task and Pomodoro session schema.
    public static func makeContainer(inMemory: Bool = false) throws -> ModelContainer {
        let schema = Schema([ProjectEntity.self, TaskEntity.self, PomodoroSessionEntity.self])
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: inMemory)
        return try ModelContainer(for: schema, configurations: [configuration])
    }
}
