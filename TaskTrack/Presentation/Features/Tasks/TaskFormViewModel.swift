//
//  TaskFormViewModel.swift
//  TaskTrack
//
//  Created by Norman Sánchez on 01/12/26.
//

import Domain
import Foundation

@Observable
final class TaskFormViewModel {
    var title = ""
    var status: TaskStatus = .todo
    var dueDate: Date = .now
    var isAssigned = true
    var projectID: UUID? {
        didSet {
            guard projectID != oldValue else { return }
            milestoneID = nil
            milestones = []
        }
    }
    var milestoneID: UUID?
    var isShowingError = false
    private(set) var projects: [Project] = []
    private(set) var milestones: [Milestone] = []
    private(set) var isSaving = false
    private(set) var errorMessage = ""

    let assigneeName = Assignee.defaultName

    var isEditing: Bool { taskID != nil }

    /// The project's milestones by position, leaving out canceled ones unless the task already has it.
    var selectableMilestones: [Milestone] {
        milestones.filter { $0.status != .canceled || $0.id == milestoneID }
    }

    var canSave: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && projectID != nil && !isSaving
    }

    private let taskID: UUID?
    private let initialProjectID: UUID?
    private let fetchTask: any FetchTaskUseCase
    private let fetchProjects: any FetchProjectsUseCase
    private let ensureDefaultProject: any EnsureDefaultProjectUseCase
    private let fetchMilestones: any FetchMilestonesUseCase
    private let saveTask: any SaveTaskUseCase
    private var existing: TaskItem?
    private var hasLoaded = false

    init(
        taskID: UUID?,
        initialProjectID: UUID?,
        fetchTask: any FetchTaskUseCase,
        fetchProjects: any FetchProjectsUseCase,
        ensureDefaultProject: any EnsureDefaultProjectUseCase,
        fetchMilestones: any FetchMilestonesUseCase,
        saveTask: any SaveTaskUseCase
    ) {
        self.taskID = taskID
        self.initialProjectID = initialProjectID
        self.fetchTask = fetchTask
        self.fetchProjects = fetchProjects
        self.ensureDefaultProject = ensureDefaultProject
        self.fetchMilestones = fetchMilestones
        self.saveTask = saveTask
    }

    /// Loads once, so reappearing never resets what the user already entered.
    func load() async {
        guard !hasLoaded else { return }
        hasLoaded = true
        do {
            let inbox = try await ensureDefaultProject()
            projects = try await fetchProjects()
            if let taskID, let task = try await fetchTask(id: taskID) {
                apply(task)
            } else {
                projectID = initialProjectID ?? inbox.id
            }
        } catch {
            present(error)
        }
    }

    /// Loads the milestones of the selected project and drops the result if the project changed meanwhile.
    func loadMilestones() async {
        guard let requested = projectID else { return }
        do {
            let loaded = try await fetchMilestones(projectID: requested)
            guard projectID == requested else { return }
            milestones = loaded
        } catch {
            present(error)
        }
    }

    /// Saves the task, or shows an error if it can't be saved.
    ///
    /// - Returns: `true` when the task was saved, so the view can close the form.
    func save() async -> Bool {
        guard let projectID, !isSaving else { return false }
        isSaving = true
        defer { isSaving = false }
        var task = existing ?? TaskItem(id: taskID ?? UUID(), title: title, projectID: projectID)
        task.title = title
        task.status = status
        task.dueDate = dueDate
        task.assignee = isAssigned ? assigneeName : nil
        task.projectID = projectID
        task.milestoneID = milestoneID
        do {
            try await saveTask(task)
            return true
        } catch {
            present(error)
            return false
        }
    }

    private func apply(_ task: TaskItem) {
        title = task.title
        status = task.status
        dueDate = task.dueDate
        isAssigned = task.assignee != nil
        projectID = task.projectID
        milestoneID = task.milestoneID
        existing = task
    }

    private func present(_ error: Error) {
        errorMessage = error.localizedDescription
        isShowingError = true
    }
}
