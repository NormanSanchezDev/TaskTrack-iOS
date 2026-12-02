//
//  DefaultCountProjectTasksUseCase.swift
//  TaskTrackKit
//
//  Created by Norman Sánchez on 01/12/26.
//

import Foundation

public struct DefaultCountProjectTasksUseCase: CountProjectTasksUseCase {
    private let repository: any TaskRepository

    public init(repository: any TaskRepository) {
        self.repository = repository
    }

    public func callAsFunction(projectID: UUID) async throws -> Int {
        try await repository.count(projectID: projectID)
    }
}
