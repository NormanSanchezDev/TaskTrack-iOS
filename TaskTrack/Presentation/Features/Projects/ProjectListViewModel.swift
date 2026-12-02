//
//  ProjectListViewModel.swift
//  TaskTrack
//
//  Created by Norman Sánchez on 01/12/26.
//

import Domain
import Foundation

/// State for the list of projects, including delete confirmation.
@Observable
final class ProjectListViewModel {
    private(set) var summaries: [ProjectSummary] = []
    private(set) var isLoading = false
    private(set) var errorMessage = ""
    private(set) var pendingDeletion: ProjectSummary?
    var isShowingError = false
    var isConfirmingDeletion = false

    private let fetchProjects: any FetchProjectsUseCase
    private let countProjectTasks: any CountProjectTasksUseCase
    private let ensureDefaultProject: any EnsureDefaultProjectUseCase
    private let deleteProject: any DeleteProjectUseCase

    init(
        fetchProjects: any FetchProjectsUseCase,
        countProjectTasks: any CountProjectTasksUseCase,
        ensureDefaultProject: any EnsureDefaultProjectUseCase,
        deleteProject: any DeleteProjectUseCase
    ) {
        self.fetchProjects = fetchProjects
        self.countProjectTasks = countProjectTasks
        self.ensureDefaultProject = ensureDefaultProject
        self.deleteProject = deleteProject
    }

    func load() async {
        isLoading = true
        defer { isLoading = false }
        do {
            try await ensureDefaultProject()
            var result: [ProjectSummary] = []
            for project in try await fetchProjects() {
                let count = try await countProjectTasks(projectID: project.id)
                result.append(ProjectSummary(project: project, taskCount: count))
            }
            summaries = result
        } catch {
            present(error)
        }
    }

    /// Asks the user to confirm before deleting a project and its tasks.
    ///
    /// - Parameter summary: The project to delete after confirmation.
    func requestDeletion(of summary: ProjectSummary) {
        pendingDeletion = summary
        isConfirmingDeletion = true
    }

    /// Deletes the project passed to ``requestDeletion(of:)``.
    func confirmDeletion() async {
        guard let pendingDeletion else { return }
        self.pendingDeletion = nil
        do {
            try await deleteProject(id: pendingDeletion.id)
            summaries.removeAll { $0.id == pendingDeletion.id }
        } catch {
            present(error)
        }
    }

    private func present(_ error: Error) {
        errorMessage = error.localizedDescription
        isShowingError = true
    }
}
