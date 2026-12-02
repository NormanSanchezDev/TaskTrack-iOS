//
//  FakeProjectRepository.swift
//  TaskTrackKit
//
//  Created by Norman Sánchez on 01/12/26.
//

import Domain
import Foundation

/// Dictionary-backed ``ProjectRepository`` that tests can read and seed directly.
public final class FakeProjectRepository: ProjectRepository {
    public var projects: [UUID: Project] = [:]

    public init(projects: [Project] = []) {
        self.projects = Dictionary(uniqueKeysWithValues: projects.map { ($0.id, $0) })
    }

    public func fetchAll() async throws -> [Project] { Array(projects.values) }
    public func fetch(id: UUID) async throws -> Project? { projects[id] }
    public func fetchDefault() async throws -> Project? { projects.values.first { $0.isDefault } }
    public func save(_ project: Project) async throws { projects[project.id] = project }
    public func delete(id: UUID) async throws { projects[id] = nil }
}
