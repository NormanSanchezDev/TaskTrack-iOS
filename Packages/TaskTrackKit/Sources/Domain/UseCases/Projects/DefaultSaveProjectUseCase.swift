//
//  DefaultSaveProjectUseCase.swift
//  TaskTrackKit
//
//  Created by Norman Sánchez on 01/12/26.
//

import Foundation

public struct DefaultSaveProjectUseCase: SaveProjectUseCase {
    private let repository: any ProjectRepository
    private let now: () -> Date

    public init(repository: any ProjectRepository, now: @escaping () -> Date = Date.init) {
        self.repository = repository
        self.now = now
    }

    public func callAsFunction(_ project: Project) async throws {
        try await repository.save(prepared(project))
    }

    public func callAsFunction(_ project: Project, milestones: [Milestone]) async throws {
        let project = try prepared(project)
        let date = now()
        let milestones = try milestones.enumerated().map { index, milestone in
            guard milestone.projectID == project.id else { throw DomainError.milestoneNotInProject }
            var milestone = try ProjectValidation.validated(milestone)
            milestone.position = index
            return milestone.stampingCompletion(previous: nil, now: date)
        }
        try await repository.save(project, milestones: milestones)
    }

    private func prepared(_ project: Project) throws -> Project {
        var project = try ProjectValidation.validated(project)
        project.updatedAt = now()
        return project
    }
}
