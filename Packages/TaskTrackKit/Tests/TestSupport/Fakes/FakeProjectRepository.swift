//
//  FakeProjectRepository.swift
//  TaskTrackKit
//
//  Created by Norman Sánchez on 01/12/26.
//

import Domain
import Foundation

/// Dictionary-backed ``ProjectRepository`` that tests can read and seed directly.
///
/// Milestones saved together with a project are kept in ``milestones``.
public final class FakeProjectRepository: ProjectRepository {
    public struct SaveFailed: Error {}

    public var projects: [UUID: Project] = [:]
    public var milestones: [UUID: Milestone] = [:]
    public var failsOnSave = false
    public private(set) var saveCount = 0

    public init(projects: [Project] = []) {
        self.projects = Dictionary(uniqueKeysWithValues: projects.map { ($0.id, $0) })
    }

    public func fetchAll() async throws -> [Project] { Array(projects.values) }
    public func fetch(id: UUID) async throws -> Project? { projects[id] }
    public func fetchDefault() async throws -> Project? { projects.values.first { $0.isDefault } }

    public func save(_ project: Project) async throws {
        guard !failsOnSave else { throw SaveFailed() }
        saveCount += 1
        projects[project.id] = project
    }

    public func save(_ project: Project, milestones newMilestones: [Milestone]) async throws {
        guard !failsOnSave else { throw SaveFailed() }
        saveCount += 1
        projects[project.id] = project
        milestones = milestones.filter { $0.value.projectID != project.id }
        for milestone in newMilestones {
            milestones[milestone.id] = milestone
        }
    }

    public func delete(id: UUID) async throws {
        projects[id] = nil
        milestones = milestones.filter { $0.value.projectID != id }
    }
}
