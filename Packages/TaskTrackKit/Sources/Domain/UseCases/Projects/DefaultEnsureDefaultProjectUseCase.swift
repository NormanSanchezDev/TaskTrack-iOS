//
//  DefaultEnsureDefaultProjectUseCase.swift
//  TaskTrackKit
//
//  Created by Norman Sánchez on 01/12/26.
//

import Foundation

public struct DefaultEnsureDefaultProjectUseCase: EnsureDefaultProjectUseCase {
    private let repository: any ProjectRepository

    public init(repository: any ProjectRepository) {
        self.repository = repository
    }

    @discardableResult
    public func callAsFunction() async throws -> Project {
        if let existing = try await repository.fetchDefault() {
            return existing
        }
        let inbox = Project(name: Project.inboxName, isDefault: true)
        try await repository.save(inbox)
        return inbox
    }
}
