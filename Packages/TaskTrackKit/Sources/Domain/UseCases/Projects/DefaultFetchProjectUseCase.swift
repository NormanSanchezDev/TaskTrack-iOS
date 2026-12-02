//
//  DefaultFetchProjectUseCase.swift
//  TaskTrackKit
//
//  Created by Norman Sánchez on 01/12/26.
//

import Foundation

public struct DefaultFetchProjectUseCase: FetchProjectUseCase {
    private let repository: any ProjectRepository

    public init(repository: any ProjectRepository) {
        self.repository = repository
    }

    public func callAsFunction(id: UUID) async throws -> Project? {
        try await repository.fetch(id: id)
    }
}
