import Domain
import Foundation

@Observable
final class ProjectFormViewModel {
    var name = ""
    var details = ""
    var colorHex = ProjectColor.all[0]
    var emoji = ProjectEmoji.defaultValue
    var isShowingError = false
    private(set) var isSaving = false
    private(set) var errorMessage = ""

    var isEditing: Bool { projectID != nil }

    var canSave: Bool {
        !isSaving
            && ProjectValidation.nameError(name) == nil
            && ProjectValidation.descriptionError(details, isRequired: !(existing?.isDefault ?? false)) == nil
    }

    private let projectID: UUID?
    /// Generated once, so retrying a failed creation updates the same project instead of adding another.
    private let draftID: UUID
    private let fetchProject: any FetchProjectUseCase
    private let saveProject: any SaveProjectUseCase
    private var existing: Project?
    private var hasLoaded = false

    init(projectID: UUID?, fetchProject: any FetchProjectUseCase, saveProject: any SaveProjectUseCase) {
        self.projectID = projectID
        draftID = projectID ?? UUID()
        self.fetchProject = fetchProject
        self.saveProject = saveProject
    }

    /// Loads once so returning from the color picker keeps edits.
    func load() async {
        guard !hasLoaded, let projectID else { return }
        hasLoaded = true
        do {
            guard let project = try await fetchProject(id: projectID) else {
                throw DomainError.projectNotFound
            }
            existing = project
            name = project.name
            details = project.details
            colorHex = project.colorHex
            emoji = project.emoji
        } catch {
            present(error)
        }
    }

    /// Starts from the stored project, so fields this form doesn't show are kept.
    func save() async -> Bool {
        guard !isSaving else { return false }
        isSaving = true
        defer { isSaving = false }
        do {
            if isEditing && existing == nil {
                throw DomainError.projectNotFound
            }
            var project = existing ?? Project(id: draftID, name: name)
            project.name = name
            project.details = details
            project.colorHex = colorHex
            project.emoji = emoji
            try await saveProject(project)
            return true
        } catch {
            present(error)
            return false
        }
    }

    private func present(_ error: Error) {
        errorMessage = error.localizedDescription
        isShowingError = true
    }
}
