import Foundation

public struct DefaultDeleteMilestoneUseCase: DeleteMilestoneUseCase {
    private let repository: any MilestoneRepository

    public init(repository: any MilestoneRepository) {
        self.repository = repository
    }

    public func callAsFunction(_ milestone: Milestone) async throws -> [Milestone] {
        let remaining = try await repository.fetchAll(projectID: milestone.projectID)
            .filter { $0.id != milestone.id }
            .sorted { $0.position < $1.position }
            .enumerated()
            .map { index, milestone in
                var milestone = milestone
                milestone.position = index
                return milestone
            }
        try await repository.delete(id: milestone.id, keeping: remaining)
        return remaining
    }
}
