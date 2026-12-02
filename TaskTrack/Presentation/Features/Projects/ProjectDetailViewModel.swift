//
//  ProjectDetailViewModel.swift
//  TaskTrack
//
//  Created by Norman Sánchez on 01/12/26.
//

import Domain
import Foundation

@Observable
final class ProjectDetailViewModel {
    let projectID: UUID
    private(set) var project: Project?
    private(set) var tasks: [TaskItem] = []
    private(set) var isLoading = false
    private(set) var errorMessage = ""
    var isShowingError = false

    private let fetchProject: any FetchProjectUseCase
    private let fetchTasks: any FetchTasksUseCase
    private let deleteTask: any DeleteTaskUseCase

    init(
        projectID: UUID,
        fetchProject: any FetchProjectUseCase,
        fetchTasks: any FetchTasksUseCase,
        deleteTask: any DeleteTaskUseCase
    ) {
        self.projectID = projectID
        self.fetchProject = fetchProject
        self.fetchTasks = fetchTasks
        self.deleteTask = deleteTask
    }

    func load() async {
        isLoading = true
        defer { isLoading = false }
        do {
            project = try await fetchProject(id: projectID)
            tasks = try await fetchTasks(projectID: projectID)
        } catch {
            present(error)
        }
    }

    func delete(_ task: TaskItem) async {
        do {
            try await deleteTask(id: task.id)
            tasks.removeAll { $0.id == task.id }
        } catch {
            present(error)
        }
    }

    private func present(_ error: Error) {
        errorMessage = error.localizedDescription
        isShowingError = true
    }
}
