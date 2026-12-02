import Foundation

public protocol SaveMilestonesUseCase {
    /// Saves the project's complete, ordered list of milestones in one write, renumbering
    /// positions from `0` and stamping or clearing `completedAt` as each status requires.
    ///
    /// Pass every milestone of the project: one left out keeps its old position.
    /// - Returns: The milestones as stored.
    /// - Throws: ``DomainError/projectNotFound``, ``DomainError/milestoneNotInProject``
    ///   if a milestone names another project, or a name or description error.
    func callAsFunction(_ milestones: [Milestone], projectID: UUID) async throws -> [Milestone]
}
