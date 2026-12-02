import Domain
import Foundation
import SwiftData

public final class SwiftDataMilestoneRepository: MilestoneRepository {
    private let context: ModelContext
    /// Keeps the store alive when a preview outlives the factory that supplied its main context.
    private let container: ModelContainer

    public init(context: ModelContext) {
        self.context = context
        container = context.container
    }

    public func fetchAll(projectID: UUID) async throws -> [Milestone] {
        let descriptor = FetchDescriptor<MilestoneEntity>(
            predicate: #Predicate { $0.project?.id == projectID },
            sortBy: [SortDescriptor(\.position)]
        )
        return try context.fetch(descriptor).compactMap(MilestoneMapper.toDomain)
    }

    public func save(_ milestones: [Milestone]) async throws {
        try saveAtomically {
            try upsertAll(milestones)
        }
    }

    public func delete(id: UUID, keeping remaining: [Milestone]) async throws {
        try saveAtomically {
            if let existing = try entity(id: id) {
                context.delete(existing)
            }
            try upsertAll(remaining)
        }
    }

    private func saveAtomically(_ changes: () throws -> Void) throws {
        do {
            try changes()
            try context.save()
        } catch {
            context.rollback()
            throw error
        }
    }

    private func upsertAll(_ milestones: [Milestone]) throws {
        var projects: [UUID: ProjectEntity] = [:]
        for milestone in milestones {
            let project = try projects[milestone.projectID] ?? projectEntity(id: milestone.projectID)
            projects[milestone.projectID] = project
            try upsert(milestone, in: project)
        }
    }

    private func upsert(_ milestone: Milestone, in project: ProjectEntity) throws {
        guard let existing = try entity(id: milestone.id) else {
            context.insert(MilestoneMapper.makeEntity(from: milestone, project: project))
            return
        }
        guard existing.project?.id == project.id else { throw DomainError.milestoneNotInProject }
        MilestoneMapper.apply(milestone, to: existing)
    }

    private func entity(id: UUID) throws -> MilestoneEntity? {
        var descriptor = FetchDescriptor<MilestoneEntity>(predicate: #Predicate { $0.id == id })
        descriptor.fetchLimit = 1
        return try context.fetch(descriptor).first
    }

    private func projectEntity(id: UUID) throws -> ProjectEntity {
        var descriptor = FetchDescriptor<ProjectEntity>(predicate: #Predicate { $0.id == id })
        descriptor.fetchLimit = 1
        guard let project = try context.fetch(descriptor).first else { throw DomainError.projectNotFound }
        return project
    }
}
