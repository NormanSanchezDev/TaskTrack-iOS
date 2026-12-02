import Foundation

public protocol DeleteMilestoneUseCase {
    /// Deletes the milestone and renumbers the project's remaining milestones from `0`.
    ///
    /// Its tasks stay in the project without a milestone, and their focus history is kept.
    /// - Returns: The remaining milestones, ordered by position.
    func callAsFunction(_ milestone: Milestone) async throws -> [Milestone]
}
