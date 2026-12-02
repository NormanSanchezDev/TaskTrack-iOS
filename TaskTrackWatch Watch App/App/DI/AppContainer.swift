//
//  AppContainer.swift
//  TaskTrackWatch Watch App
//
//  Created by Norman Sánchez on 01/12/26.
//

import Data
import Domain
import Foundation
import SwiftData

/// Composition root: the only place that knows the concrete SwiftData repositories.
///
/// Each use case is created once, on first use, and shared by every view model.
final class AppContainer {
    private let taskRepository: any TaskRepository
    private let projectRepository: any ProjectRepository
    private let milestoneRepository: any MilestoneRepository
    /// Kept alive here because `mainContext` stops working once its container is released.
    private let modelContainer: ModelContainer?

    private(set) lazy var fetchTasks: any FetchTasksUseCase =
        DefaultFetchTasksUseCase(repository: taskRepository)
    private(set) lazy var fetchTask: any FetchTaskUseCase =
        DefaultFetchTaskUseCase(repository: taskRepository)
    private(set) lazy var saveTask: any SaveTaskUseCase =
        DefaultSaveTaskUseCase(
            taskRepository: taskRepository,
            projectRepository: projectRepository,
            milestoneRepository: milestoneRepository
        )
    private(set) lazy var deleteTask: any DeleteTaskUseCase =
        DefaultDeleteTaskUseCase(repository: taskRepository)
    private(set) lazy var fetchProjects: any FetchProjectsUseCase =
        DefaultFetchProjectsUseCase(repository: projectRepository)
    private(set) lazy var fetchProject: any FetchProjectUseCase =
        DefaultFetchProjectUseCase(repository: projectRepository)
    private(set) lazy var countProjectTasks: any CountProjectTasksUseCase =
        DefaultCountProjectTasksUseCase(repository: taskRepository)
    private(set) lazy var saveProject: any SaveProjectUseCase =
        DefaultSaveProjectUseCase(repository: projectRepository)
    private(set) lazy var deleteProject: any DeleteProjectUseCase =
        DefaultDeleteProjectUseCase(repository: projectRepository)
    private(set) lazy var ensureDefaultProject: any EnsureDefaultProjectUseCase =
        DefaultEnsureDefaultProjectUseCase(repository: projectRepository)

    init(
        taskRepository: any TaskRepository,
        projectRepository: any ProjectRepository,
        milestoneRepository: any MilestoneRepository
    ) {
        self.taskRepository = taskRepository
        self.projectRepository = projectRepository
        self.milestoneRepository = milestoneRepository
        modelContainer = nil
    }

    init(modelContainer: ModelContainer) {
        taskRepository = SwiftDataTaskRepository(context: modelContainer.mainContext)
        projectRepository = SwiftDataProjectRepository(context: modelContainer.mainContext)
        milestoneRepository = SwiftDataMilestoneRepository(context: modelContainer.mainContext)
        self.modelContainer = modelContainer
    }

    /// - Throws: The SwiftData error when the on-disk store can't be opened.
    static func live() throws -> AppContainer {
        AppContainer(modelContainer: try PersistenceController.makeContainer())
    }

    /// An empty in-memory store, for tests.
    static func inMemory() throws -> AppContainer {
        AppContainer(modelContainer: try PersistenceController.makeContainer(inMemory: true))
    }

    /// An in-memory store filled with ``SampleData``, for previews.
    static func preview() -> AppContainer {
        do {
            let modelContainer = try PersistenceController.makeContainer(inMemory: true)
            SampleData.seed(into: modelContainer)
            return AppContainer(modelContainer: modelContainer)
        } catch {
            preconditionFailure("Preview container failed: \(error)")
        }
    }
}
