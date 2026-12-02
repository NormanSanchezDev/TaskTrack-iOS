import Foundation

public struct DefaultFetchMilestonesUseCase: FetchMilestonesUseCase {
    private let repository: any MilestoneRepository

    public init(repository: any MilestoneRepository) {
        self.repository = repository
    }

    public func callAsFunction(projectID: UUID) async throws -> [Milestone] {
        try await repository.fetchAll(projectID: projectID).sorted { $0.position < $1.position }
    }
}
