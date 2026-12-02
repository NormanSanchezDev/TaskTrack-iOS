//
//  DefaultFetchTaskUseCase.swift
//  TaskTrackKit
//
//  Created by Norman Sánchez on 01/12/26.
//

import Foundation

public struct DefaultFetchTaskUseCase: FetchTaskUseCase {
    private let repository: any TaskRepository

    public init(repository: any TaskRepository) {
        self.repository = repository
    }

    public func callAsFunction(id: UUID) async throws -> TaskItem? {
        try await repository.fetch(id: id)
    }
}
