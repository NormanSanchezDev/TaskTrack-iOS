//
//  AppContainer.swift
//  TaskTrack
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
    private let pomodoroRepository: any PomodoroRepository
    private let pomodoroNotifications: any PomodoroNotificationScheduling
    private let pomodoroLiveActivity: any PomodoroLiveActivityControlling
    private let pomodoroWidget: any PomodoroWidgetPublishing
    let now: () -> Date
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
        DefaultSaveProjectUseCase(repository: projectRepository, now: now)
    private(set) lazy var deleteProject: any DeleteProjectUseCase =
        DefaultDeleteProjectUseCase(repository: projectRepository)
    private(set) lazy var ensureDefaultProject: any EnsureDefaultProjectUseCase =
        DefaultEnsureDefaultProjectUseCase(repository: projectRepository)
    private(set) lazy var fetchMilestones: any FetchMilestonesUseCase =
        DefaultFetchMilestonesUseCase(repository: milestoneRepository)
    private(set) lazy var saveMilestones: any SaveMilestonesUseCase =
        DefaultSaveMilestonesUseCase(milestoneRepository: milestoneRepository, projectRepository: projectRepository, now: now)
    private(set) lazy var deleteMilestone: any DeleteMilestoneUseCase =
        DefaultDeleteMilestoneUseCase(repository: milestoneRepository)
    private(set) lazy var fetchProjectStatistics: any FetchProjectStatisticsUseCase = DefaultFetchProjectStatisticsUseCase(
        taskRepository: taskRepository,
        milestoneRepository: milestoneRepository,
        pomodoroRepository: pomodoroRepository
    )
    private(set) lazy var startPomodoro: any StartPomodoroUseCase = DefaultStartPomodoroUseCase(
        repository: pomodoroRepository,
        notifications: pomodoroNotifications,
        liveActivity: pomodoroLiveActivity,
        widget: pomodoroWidget,
        taskRepository: taskRepository,
        projectRepository: projectRepository,
        now: now
    )
    private(set) lazy var pausePomodoro: any PausePomodoroUseCase = DefaultPausePomodoroUseCase(
        repository: pomodoroRepository,
        notifications: pomodoroNotifications,
        liveActivity: pomodoroLiveActivity,
        widget: pomodoroWidget,
        taskRepository: taskRepository,
        projectRepository: projectRepository,
        now: now
    )
    private(set) lazy var resumePomodoro: any ResumePomodoroUseCase = DefaultResumePomodoroUseCase(
        repository: pomodoroRepository,
        notifications: pomodoroNotifications,
        liveActivity: pomodoroLiveActivity,
        widget: pomodoroWidget,
        taskRepository: taskRepository,
        projectRepository: projectRepository,
        now: now
    )
    private(set) lazy var stopPomodoro: any StopPomodoroUseCase = DefaultStopPomodoroUseCase(
        repository: pomodoroRepository,
        notifications: pomodoroNotifications,
        liveActivity: pomodoroLiveActivity,
        widget: pomodoroWidget,
        taskRepository: taskRepository,
        projectRepository: projectRepository,
        now: now
    )
    private(set) lazy var reconcilePomodoro: any ReconcilePomodoroUseCase = DefaultReconcilePomodoroUseCase(
        repository: pomodoroRepository,
        notifications: pomodoroNotifications,
        liveActivity: pomodoroLiveActivity,
        widget: pomodoroWidget,
        taskRepository: taskRepository,
        projectRepository: projectRepository,
        now: now
    )
    private(set) lazy var fetchFocusStatistics: any FetchFocusStatisticsUseCase =
        DefaultFetchFocusStatisticsUseCase(repository: pomodoroRepository)

    init(
        taskRepository: any TaskRepository,
        projectRepository: any ProjectRepository,
        milestoneRepository: any MilestoneRepository,
        pomodoroRepository: any PomodoroRepository,
        notifications: any PomodoroNotificationScheduling = NoOpPomodoroNotificationScheduler(),
        liveActivity: any PomodoroLiveActivityControlling = NoOpPomodoroLiveActivityController(),
        widget: any PomodoroWidgetPublishing = NoOpPomodoroWidgetPublisher(),
        now: @escaping () -> Date = Date.init
    ) {
        self.taskRepository = taskRepository
        self.projectRepository = projectRepository
        self.milestoneRepository = milestoneRepository
        self.pomodoroRepository = pomodoroRepository
        pomodoroNotifications = notifications
        pomodoroLiveActivity = liveActivity
        pomodoroWidget = widget
        self.now = now
        modelContainer = nil
    }

    init(
        modelContainer: ModelContainer,
        notifications: any PomodoroNotificationScheduling = NoOpPomodoroNotificationScheduler(),
        liveActivity: any PomodoroLiveActivityControlling = NoOpPomodoroLiveActivityController(),
        widget: any PomodoroWidgetPublishing = NoOpPomodoroWidgetPublisher()
    ) {
        taskRepository = SwiftDataTaskRepository(context: modelContainer.mainContext)
        projectRepository = SwiftDataProjectRepository(context: modelContainer.mainContext)
        milestoneRepository = SwiftDataMilestoneRepository(context: modelContainer.mainContext)
        pomodoroRepository = SwiftDataPomodoroRepository(context: modelContainer.mainContext)
        pomodoroNotifications = notifications
        pomodoroLiveActivity = liveActivity
        pomodoroWidget = widget
        now = Date.init
        self.modelContainer = modelContainer
    }

    /// - Throws: The SwiftData error when the on-disk store can't be opened.
    static func live() throws -> AppContainer {
        AppContainer(
            modelContainer: try PersistenceController.makeContainer(),
            notifications: UserNotificationsPomodoroScheduler(),
            liveActivity: ActivityKitPomodoroLiveActivityController(),
            widget: AppGroupPomodoroWidgetPublisher()
        )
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
