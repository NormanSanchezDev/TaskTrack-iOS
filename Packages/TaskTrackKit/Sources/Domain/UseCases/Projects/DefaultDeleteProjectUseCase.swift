//
//  DefaultDeleteProjectUseCase.swift
//  TaskTrackKit
//
//  Created by Norman Sánchez on 01/12/26.
//

import Foundation

public struct DefaultDeleteProjectUseCase: DeleteProjectUseCase {
    private let repository: any ProjectRepository

    public init(repository: any ProjectRepository) {
        self.repository = repository
    }

    public func callAsFunction(id: UUID) async throws {
        guard let project = try await repository.fetch(id: id) else {
            throw DomainError.projectNotFound
        }
        guard !project.isDefault else { throw DomainError.cannotDeleteDefaultProject }
        try await repository.delete(id: id)
    }
}
