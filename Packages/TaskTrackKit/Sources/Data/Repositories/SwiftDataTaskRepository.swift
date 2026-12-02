import Domain
import Foundation
import SwiftData

public final class SwiftDataTaskRepository: TaskRepository {
    private let context: ModelContext
    /// Keeps the store alive when a preview outlives the factory that supplied its main context.
    private let container: ModelContainer

    public init(context: ModelContext) {
        self.context = context
        container = context.container
    }

    public func fetchAll(projectID: UUID?) async throws -> [TaskItem] {
        try context.fetch(descriptor(projectID: projectID)).compactMap(TaskMapper.toDomain)
    }

    public func fetch(id: UUID) async throws -> TaskItem? {
        try entity(id: id).flatMap(TaskMapper.toDomain)
    }

    public func save(_ task: TaskItem) async throws {
        guard let project = try projectEntity(id: task.projectID) else {
            throw DomainError.projectNotFound
        }
        let milestone = try milestoneEntity(id: task.milestoneID, projectID: task.projectID)
        if let existing = try entity(id: task.id) {
            TaskMapper.apply(task, project: project, milestone: milestone, to: existing)
        } else {
            context.insert(TaskMapper.makeEntity(from: task, project: project, milestone: milestone))
        }
        try context.save()
    }

    public func delete(id: UUID) async throws {
        guard let existing = try entity(id: id) else { return }
        context.delete(existing)
        try context.save()
    }

    public func count(projectID: UUID) async throws -> Int {
        try context.fetchCount(descriptor(projectID: projectID))
    }

    private func descriptor(projectID: UUID?) -> FetchDescriptor<TaskEntity> {
        guard let projectID else { return FetchDescriptor<TaskEntity>() }
        return FetchDescriptor<TaskEntity>(predicate: #Predicate { $0.project?.id == projectID })
    }

    private func entity(id: UUID) throws -> TaskEntity? {
        var descriptor = FetchDescriptor<TaskEntity>(predicate: #Predicate { $0.id == id })
        descriptor.fetchLimit = 1
        return try context.fetch(descriptor).first
    }

    /// - Returns: `nil` when there's no milestone or it belongs to another project, so moving a
    ///   task to another project drops its milestone.
    private func milestoneEntity(id: UUID?, projectID: UUID) throws -> MilestoneEntity? {
        guard let id else { return nil }
        var descriptor = FetchDescriptor<MilestoneEntity>(predicate: #Predicate { $0.id == id })
        descriptor.fetchLimit = 1
        guard let milestone = try context.fetch(descriptor).first, milestone.project?.id == projectID else {
            return nil
        }
        return milestone
    }

    private func projectEntity(id: UUID) throws -> ProjectEntity? {
        var descriptor = FetchDescriptor<ProjectEntity>(predicate: #Predicate { $0.id == id })
        descriptor.fetchLimit = 1
        return try context.fetch(descriptor).first
    }
}
