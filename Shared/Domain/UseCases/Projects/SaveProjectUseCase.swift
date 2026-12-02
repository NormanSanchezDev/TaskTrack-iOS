import Foundation

/// Validates and stores a project (insert or update).
struct SaveProjectUseCase {
    let repository: any ProjectRepository

    /// Trims the project name and saves the project.
    ///
    /// - Parameter project: The project to insert, or to update when its identifier already exists.
    /// - Throws: ``DomainError/emptyName`` if the trimmed name is empty.
    func callAsFunction(_ project: Project) async throws {
        var project = project
        project.name = project.name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !project.name.isEmpty else { throw DomainError.emptyName }
        try await repository.save(project)
    }
}
