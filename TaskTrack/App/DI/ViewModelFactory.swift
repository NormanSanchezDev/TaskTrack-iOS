//
//  ViewModelFactory.swift
//  TaskTrack
//
//  Created by Norman Sánchez on 01/12/26.
//

import Domain
import Foundation

/// Builds each screen's view model from the use cases in ``AppContainer``.
struct ViewModelFactory {
    private let container: AppContainer

    init(container: AppContainer) {
        self.container = container
    }

    static func preview() -> ViewModelFactory {
        ViewModelFactory(container: .preview())
    }

    /// Creates the Inbox on first launch. Errors are ignored: the next save retries it.
    func ensureDefaultProject() async {
        _ = try? await container.ensureDefaultProject()
    }

    func makeHomeViewModel(navigate: @escaping (AppRoute) -> Void) -> HomeViewModel {
        HomeViewModel(navigate: navigate)
    }

    func makePomodoroViewModel() -> PomodoroViewModel {
        PomodoroViewModel(
            startPomodoro: container.startPomodoro,
            pausePomodoro: container.pausePomodoro,
            resumePomodoro: container.resumePomodoro,
            stopPomodoro: container.stopPomodoro,
            reconcilePomodoro: container.reconcilePomodoro,
            fetchFocusStatistics: container.fetchFocusStatistics,
            fetchTasks: container.fetchTasks,
            fetchProjects: container.fetchProjects,
            now: container.now
        )
    }

    func makeTaskListViewModel() -> TaskListViewModel {
        TaskListViewModel(
            fetchTasks: container.fetchTasks,
            fetchProjects: container.fetchProjects,
            deleteTask: container.deleteTask
        )
    }

    func makeTaskFormViewModel(taskID: UUID?, projectID: UUID?) -> TaskFormViewModel {
        TaskFormViewModel(
            taskID: taskID,
            initialProjectID: projectID,
            fetchTask: container.fetchTask,
            fetchProjects: container.fetchProjects,
            ensureDefaultProject: container.ensureDefaultProject,
            fetchMilestones: container.fetchMilestones,
            saveTask: container.saveTask
        )
    }

    func makeProjectListViewModel() -> ProjectListViewModel {
        ProjectListViewModel(
            fetchProjects: container.fetchProjects,
            countProjectTasks: container.countProjectTasks,
            ensureDefaultProject: container.ensureDefaultProject,
            deleteProject: container.deleteProject
        )
    }

    func makeProjectDetailViewModel(projectID: UUID) -> ProjectDetailViewModel {
        ProjectDetailViewModel(
            projectID: projectID,
            fetchProject: container.fetchProject,
            fetchTasks: container.fetchTasks,
            deleteTask: container.deleteTask,
            fetchProjectStatistics: container.fetchProjectStatistics,
            saveMilestones: container.saveMilestones,
            deleteMilestone: container.deleteMilestone
        )
    }

    func makeProjectFormViewModel(projectID: UUID?) -> ProjectFormViewModel {
        ProjectFormViewModel(
            projectID: projectID,
            fetchProject: container.fetchProject,
            saveProject: container.saveProject
        )
    }
}
