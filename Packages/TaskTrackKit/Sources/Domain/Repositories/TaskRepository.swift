import Foundation

public protocol TaskRepository {
    /// - Parameter projectID: The project to filter by, or `nil` for every task.
    /// - Returns: The matching tasks, in no particular order.
    func fetchAll(projectID: UUID?) async throws -> [TaskItem]
    func fetch(id: UUID) async throws -> TaskItem?
    /// Inserts the task, or updates it when its identifier already exists.
    func save(_ task: TaskItem) async throws
    func delete(id: UUID) async throws
    func count(projectID: UUID) async throws -> Int
}
