//
//  ProjectFormViewModel.swift
//  TaskTrack
//
//  Created by Norman Sánchez on 01/12/26.
//

import Domain
import Foundation

@Observable
final class ProjectFormViewModel {
    var name = ""
    var colorHex = ProjectColor.all[0]
    var emoji = ProjectEmoji.defaultValue
    var isShowingError = false
    private(set) var isSaving = false
    private(set) var errorMessage = ""

    var isEditing: Bool { projectID != nil }

    var canSave: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !isSaving
    }

    private let projectID: UUID?
    private let fetchProject: any FetchProjectUseCase
    private let saveProject: any SaveProjectUseCase
    private var existing: Project?
    private var hasLoaded = false

    init(projectID: UUID?, fetchProject: any FetchProjectUseCase, saveProject: any SaveProjectUseCase) {
        self.projectID = projectID
        self.fetchProject = fetchProject
        self.saveProject = saveProject
    }

    /// Loads once, so reappearing never resets the user's edits.
    func load() async {
        guard !hasLoaded, let projectID else { return }
        hasLoaded = true
        do {
            guard let project = try await fetchProject(id: projectID) else {
                throw DomainError.projectNotFound
            }
            existing = project
            name = project.name
            colorHex = project.colorHex
            emoji = project.emoji
        } catch {
            present(error)
        }
    }

    /// Saves the project, or shows an error if it can't be saved.
    ///
    /// - Returns: `true` when the project was saved, so the view can close the form.
    func save() async -> Bool {
        isSaving = true
        defer { isSaving = false }
        let project = Project(
            id: existing?.id ?? UUID(),
            name: name,
            colorHex: colorHex,
            emoji: emoji,
            isDefault: existing?.isDefault ?? false,
            createdAt: existing?.createdAt ?? .now
        )
        do {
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
