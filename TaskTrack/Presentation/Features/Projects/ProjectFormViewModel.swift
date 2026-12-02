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
    var name = "" {
        didSet { isNameTouched = true }
    }
    var details = "" {
        didSet { isDetailsTouched = true }
    }
    var colorHex = ProjectColor.all[0]
    var emoji = ProjectEmoji.defaultValue
    var isShowingError = false
    var milestoneDraft = MilestoneDraft()
    private(set) var milestones: [Milestone] = []
    private(set) var isSaving = false
    private(set) var errorMessage = ""
    private(set) var isNameTouched = false
    private(set) var isDetailsTouched = false

    var isEditing: Bool { projectID != nil }

    /// Milestones are added while creating; once the project exists they're managed from its detail screen.
    var canAddMilestones: Bool { !isEditing }

    var isDescriptionRequired: Bool { !(existing?.isDefault ?? false) }

    var nameCount: Int { ProjectValidation.trimmed(name).count }
    var detailsCount: Int { ProjectValidation.trimmed(details).count }
    var nameLimit: Int { ProjectValidation.nameLimit }
    var detailsLimit: Int { ProjectValidation.descriptionLimit }

    var nameError: String? {
        guard isNameTouched else { return nil }
        return ProjectValidation.nameError(name)?.localizedDescription
    }

    var detailsError: String? {
        guard isDetailsTouched else { return nil }
        return ProjectValidation.descriptionError(details, isRequired: isDescriptionRequired)?.localizedDescription
    }

    var milestoneDraftError: String? {
        guard canAddMilestones else { return nil }
        return milestoneDraft.error?.localizedDescription
    }

    var canAddMilestoneDraft: Bool {
        !ProjectValidation.trimmed(milestoneDraft.name).isEmpty && milestoneDraftError == nil
    }

    var canSave: Bool {
        !isSaving
            && ProjectValidation.nameError(name) == nil
            && ProjectValidation.descriptionError(details, isRequired: isDescriptionRequired) == nil
            && milestoneDraftError == nil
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
            details = project.details
            colorHex = project.colorHex
            emoji = project.emoji
            isNameTouched = false
            isDetailsTouched = false
        } catch {
            present(error)
        }
    }

    /// - Returns: The validation message, or `nil` when the milestone was added.
    func addMilestone(name: String, details: String, dueDate: Date?) -> String? {
        let milestone = Milestone(
            projectID: draftID,
            name: name,
            details: details,
            dueDate: dueDate,
            position: milestones.count
        )
        do {
            milestones.append(try ProjectValidation.validated(milestone))
            return nil
        } catch {
            return error.localizedDescription
        }
    }

    func addMilestoneDraft() {
        let draft = milestoneDraft
        guard addMilestone(name: draft.name, details: draft.details, dueDate: draft.hasDueDate ? draft.dueDate : nil) == nil else {
            return
        }
        milestoneDraft = MilestoneDraft()
    }

    func removeMilestones(at offsets: IndexSet) {
        milestones = milestones.enumerated()
            .filter { !offsets.contains($0.offset) }
            .map(\.element)
    }

    /// Saves the project, or shows an error and keeps every field if it can't be saved.
    ///
    /// When creating, a typed milestone draft is added first so it isn't lost; an invalid draft blocks saving.
    ///
    /// - Returns: `true` when the project was saved, so the view can close the form.
    func save() async -> Bool {
        guard !isSaving else { return false }
        isSaving = true
        defer { isSaving = false }
        do {
            if let existing {
                try await saveProject(edited(existing))
            } else if isEditing {
                throw DomainError.projectNotFound
            } else {
                try commitMilestoneDraft()
                try await saveProject(edited(newProject()), milestones: milestones)
            }
            return true
        } catch {
            present(error)
            return false
        }
    }

    private func commitMilestoneDraft() throws {
        guard milestoneDraft.hasText else { return }
        if let error = milestoneDraft.error {
            throw error
        }
        addMilestoneDraft()
    }

    private func newProject() -> Project {
        Project(id: draftID, name: name, colorHex: colorHex, emoji: emoji, isDefault: false, createdAt: .now)
    }

    private func edited(_ project: Project) -> Project {
        var project = project
        project.name = name
        project.details = details
        project.colorHex = colorHex
        project.emoji = emoji
        return project
    }

    private func present(_ error: Error) {
        errorMessage = error.localizedDescription
        isShowingError = true
    }
}
