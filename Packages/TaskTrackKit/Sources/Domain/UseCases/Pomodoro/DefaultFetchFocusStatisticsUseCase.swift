//
//  DefaultFetchFocusStatisticsUseCase.swift
//  TaskTrackKit
//
//  Created by Norman Sánchez on 01/12/26.
//

import Foundation

public struct DefaultFetchFocusStatisticsUseCase: FetchFocusStatisticsUseCase {
    private let repository: any PomodoroRepository

    public init(repository: any PomodoroRepository) {
        self.repository = repository
    }

    public func callAsFunction(in interval: DateInterval?) async throws -> FocusStatistics {
        FocusStatistics(sessions: try await repository.fetchSessions(startedIn: interval))
    }
}
