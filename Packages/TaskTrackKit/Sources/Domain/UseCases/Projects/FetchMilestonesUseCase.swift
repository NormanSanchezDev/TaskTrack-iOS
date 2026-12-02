import Foundation

public protocol FetchMilestonesUseCase {
    /// - Returns: The project's milestones ordered by position.
    func callAsFunction(projectID: UUID) async throws -> [Milestone]
}
