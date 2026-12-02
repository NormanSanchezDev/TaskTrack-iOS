//
//  FakeTaskRepository.swift
//  TaskTrackKit
//
//  Created by Norman Sánchez on 01/12/26.
//

import Domain
import Foundation

/// Dictionary-backed ``TaskRepository`` that tests can read and seed directly.
public final class FakeTaskRepository: TaskRepository {
    public var tasks: [UUID: TaskItem] = [:]

    public init(tasks: [TaskItem] = []) {
        self.tasks = Dictionary(uniqueKeysWithValues: tasks.map { ($0.id, $0) })
    }

    public func fetchAll(projectID: UUID?) async throws -> [TaskItem] {
        tasks.values.filter { projectID == nil || $0.projectID == projectID }
    }

    public func fetch(id: UUID) async throws -> TaskItem? { tasks[id] }
    public func save(_ task: TaskItem) async throws { tasks[task.id] = task }
    public func delete(id: UUID) async throws { tasks[id] = nil }

    public func count(projectID: UUID) async throws -> Int {
        tasks.values.filter { $0.projectID == projectID }.count
    }
}
