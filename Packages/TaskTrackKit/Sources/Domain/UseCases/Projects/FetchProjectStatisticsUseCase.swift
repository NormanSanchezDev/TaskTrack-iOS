import Foundation

public protocol FetchProjectStatisticsUseCase {
    /// Computes the project's progress and focus totals as described in ``ProjectStatisticsCalculator``.
    func callAsFunction(projectID: UUID) async throws -> ProjectStatistics
}
