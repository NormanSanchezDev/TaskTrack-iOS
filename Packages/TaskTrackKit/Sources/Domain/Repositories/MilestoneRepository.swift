import Foundation

/// Storage abstraction for milestones. Deleting a milestone keeps its tasks, without a milestone.
public protocol MilestoneRepository {
    /// - Returns: The project's milestones, in no particular order.
    func fetchAll(projectID: UUID) async throws -> [Milestone]
    /// Inserts or updates every milestone in a single write. Nothing is written if any part fails.
    func save(_ milestones: [Milestone]) async throws
    /// Deletes the milestone and saves `remaining` in the same write. Nothing is written if any part fails.
    func delete(id: UUID, keeping remaining: [Milestone]) async throws
}
