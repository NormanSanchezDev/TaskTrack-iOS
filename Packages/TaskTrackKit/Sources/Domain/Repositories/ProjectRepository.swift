import Foundation

/// Storage abstraction for projects. Deleting a project deletes its tasks and milestones.
public protocol ProjectRepository {
    func fetchAll() async throws -> [Project]
    func fetch(id: UUID) async throws -> Project?
    func fetchDefault() async throws -> Project?
    /// Inserts the project, or updates it when its identifier already exists. Its milestones stay unchanged.
    func save(_ project: Project) async throws
    /// Upserts the project and exactly these milestones in a single write, deleting the
    /// project's stored milestones that aren't in the list. Nothing is written if any part fails.
    func save(_ project: Project, milestones: [Milestone]) async throws
    func delete(id: UUID) async throws
}
