//
//  DefaultFetchTasksUseCase.swift
//  TaskTrackKit
//
//  Created by Norman Sánchez on 01/12/26.
//

import Foundation

public struct DefaultFetchTasksUseCase: FetchTasksUseCase {
    private let repository: any TaskRepository

    public init(repository: any TaskRepository) {
        self.repository = repository
    }

    public func callAsFunction(projectID: UUID?) async throws -> [TaskItem] {
        try await repository.fetchAll(projectID: projectID)
            .sorted { $0.dueDate < $1.dueDate }
    }
}
