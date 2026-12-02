//
//  DefaultFetchProjectsUseCase.swift
//  TaskTrackKit
//
//  Created by Norman Sánchez on 01/12/26.
//

import Foundation

public struct DefaultFetchProjectsUseCase: FetchProjectsUseCase {
    private let repository: any ProjectRepository

    public init(repository: any ProjectRepository) {
        self.repository = repository
    }

    public func callAsFunction() async throws -> [Project] {
        try await repository.fetchAll().sorted { lhs, rhs in
            if lhs.isDefault != rhs.isDefault { return lhs.isDefault }
            return lhs.name.localizedCaseInsensitiveCompare(rhs.name) == .orderedAscending
        }
    }
}
