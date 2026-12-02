import Domain
import Foundation
import SwiftData

public final class SwiftDataProjectRepository: ProjectRepository {
    private let context: ModelContext
    /// Keeps the store alive when a preview outlives the factory that supplied its main context.
    private let container: ModelContainer

    public init(context: ModelContext) {
        self.context = context
        container = context.container
    }

    public func fetchAll() async throws -> [Project] {
        try context.fetch(FetchDescriptor<ProjectEntity>()).map(ProjectMapper.toDomain)
    }

    public func fetch(id: UUID) async throws -> Project? {
        try entity(id: id).map(ProjectMapper.toDomain)
    }

    public func fetchDefault() async throws -> Project? {
        var descriptor = FetchDescriptor<ProjectEntity>(predicate: #Predicate { $0.isDefault })
        descriptor.fetchLimit = 1
        return try context.fetch(descriptor).first.map(ProjectMapper.toDomain)
    }

    public func save(_ project: Project) async throws {
        if let existing = try entity(id: project.id) {
            ProjectMapper.apply(project, to: existing)
        } else {
            context.insert(ProjectMapper.makeEntity(from: project))
        }
        try context.save()
    }

    public func save(_ project: Project, milestones: [Milestone]) async throws {
        do {
            let projectEntity = try upsert(project)
            let kept = Set(milestones.map(\.id))
            for stale in projectEntity.milestones where !kept.contains(stale.id) {
                context.delete(stale)
            }
            for milestone in milestones {
                try upsert(milestone, in: projectEntity)
            }
            try context.save()
        } catch {
            context.rollback()
            throw error
        }
    }

    public func delete(id: UUID) async throws {
        guard let existing = try entity(id: id) else { return }
        context.delete(existing)
        try context.save()
    }

    private func upsert(_ project: Project) throws -> ProjectEntity {
        if let existing = try entity(id: project.id) {
            ProjectMapper.apply(project, to: existing)
            return existing
        }
        let inserted = ProjectMapper.makeEntity(from: project)
        context.insert(inserted)
        return inserted
    }

    private func upsert(_ milestone: Milestone, in project: ProjectEntity) throws {
        guard milestone.projectID == project.id else { throw DomainError.milestoneNotInProject }
        let id = milestone.id
        var descriptor = FetchDescriptor<MilestoneEntity>(predicate: #Predicate { $0.id == id })
        descriptor.fetchLimit = 1
        guard let existing = try context.fetch(descriptor).first else {
            context.insert(MilestoneMapper.makeEntity(from: milestone, project: project))
            return
        }
        guard existing.project?.id == project.id else { throw DomainError.milestoneNotInProject }
        MilestoneMapper.apply(milestone, to: existing)
    }

    private func entity(id: UUID) throws -> ProjectEntity? {
        var descriptor = FetchDescriptor<ProjectEntity>(predicate: #Predicate { $0.id == id })
        descriptor.fetchLimit = 1
        return try context.fetch(descriptor).first
    }
}
