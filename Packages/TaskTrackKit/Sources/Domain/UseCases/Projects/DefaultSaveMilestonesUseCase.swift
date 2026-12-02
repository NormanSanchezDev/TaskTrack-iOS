import Foundation

public struct DefaultSaveMilestonesUseCase: SaveMilestonesUseCase {
    private let milestoneRepository: any MilestoneRepository
    private let projectRepository: any ProjectRepository
    private let now: () -> Date

    public init(
        milestoneRepository: any MilestoneRepository,
        projectRepository: any ProjectRepository,
        now: @escaping () -> Date = Date.init
    ) {
        self.milestoneRepository = milestoneRepository
        self.projectRepository = projectRepository
        self.now = now
    }

    public func callAsFunction(_ milestones: [Milestone], projectID: UUID) async throws -> [Milestone] {
        guard try await projectRepository.fetch(id: projectID) != nil else {
            throw DomainError.projectNotFound
        }
        let stored = Dictionary(
            uniqueKeysWithValues: try await milestoneRepository.fetchAll(projectID: projectID).map { ($0.id, $0) }
        )
        let date = now()
        let prepared = try milestones.enumerated().map { index, milestone in
            guard milestone.projectID == projectID else { throw DomainError.milestoneNotInProject }
            var milestone = try ProjectValidation.validated(milestone)
            milestone.position = index
            return milestone.stampingCompletion(previous: stored[milestone.id], now: date)
        }
        try await milestoneRepository.save(prepared)
        return prepared
    }
}
