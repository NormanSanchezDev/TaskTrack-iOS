import Foundation

/// Returns tasks, optionally filtered by project, sorted by due date.
struct FetchTasksUseCase {
    let repository: any TaskRepository

    /// - Parameter projectID: The project to filter by, or `nil` for every task.
    /// - Returns: The matching tasks, earliest due date first.
    func callAsFunction(projectID: UUID? = nil) async throws -> [TaskItem] {
        try await repository.fetchAll(projectID: projectID)
            .sorted { $0.dueDate < $1.dueDate }
    }

    /// - Parameter id: The identifier of the task.
    /// - Returns: The task, or `nil` if none matches.
    func one(id: UUID) async throws -> TaskItem? {
        try await repository.fetch(id: id)
    }
}
