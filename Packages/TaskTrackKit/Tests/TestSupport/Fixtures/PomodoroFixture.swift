//
//  PomodoroFixture.swift
//  TaskTrackKit
//
//  Created by Norman Sánchez on 01/12/26.
//

import Domain
import Foundation

/// Fakes, a stored task and Pomodoro use cases wired to one shared clock.
///
/// Use cases made by the same fixture share the repository, like separate launches of the app.
public final class PomodoroFixture {
    public let clock: FakeClock
    public let project: Project
    public let task: TaskItem
    public let taskRepository: FakeTaskRepository
    public let projectRepository: FakeProjectRepository
    public let repository: FakePomodoroRepository
    public let notifications: FakePomodoroNotificationScheduler
    public let liveActivity: FakePomodoroLiveActivityController
    public let widget: FakePomodoroWidgetPublisher

    public init(
        notificationsAuthorized: Bool = true,
        liveActivityMode: FakePomodoroLiveActivityController.Mode = .supported
    ) {
        clock = FakeClock()
        project = Project(name: "Work")
        task = TaskItem(title: "Write report", projectID: project.id)
        taskRepository = FakeTaskRepository(tasks: [task])
        projectRepository = FakeProjectRepository(projects: [project])
        repository = FakePomodoroRepository()
        notifications = FakePomodoroNotificationScheduler(isAuthorized: notificationsAuthorized)
        liveActivity = FakePomodoroLiveActivityController(mode: liveActivityMode)
        widget = FakePomodoroWidgetPublisher()
    }

    public func makeStart() -> DefaultStartPomodoroUseCase {
        DefaultStartPomodoroUseCase(
            repository: repository,
            notifications: notifications,
            liveActivity: liveActivity,
            widget: widget,
            taskRepository: taskRepository,
            projectRepository: projectRepository,
            now: clock.now
        )
    }

    public func makePause() -> DefaultPausePomodoroUseCase {
        DefaultPausePomodoroUseCase(
            repository: repository,
            notifications: notifications,
            liveActivity: liveActivity,
            widget: widget,
            taskRepository: taskRepository,
            projectRepository: projectRepository,
            now: clock.now
        )
    }

    public func makeResume() -> DefaultResumePomodoroUseCase {
        DefaultResumePomodoroUseCase(
            repository: repository,
            notifications: notifications,
            liveActivity: liveActivity,
            widget: widget,
            taskRepository: taskRepository,
            projectRepository: projectRepository,
            now: clock.now
        )
    }

    public func makeStop() -> DefaultStopPomodoroUseCase {
        DefaultStopPomodoroUseCase(
            repository: repository,
            notifications: notifications,
            liveActivity: liveActivity,
            widget: widget,
            taskRepository: taskRepository,
            projectRepository: projectRepository,
            now: clock.now
        )
    }

    public func makeReconcile() -> DefaultReconcilePomodoroUseCase {
        DefaultReconcilePomodoroUseCase(
            repository: repository,
            notifications: notifications,
            liveActivity: liveActivity,
            widget: widget,
            taskRepository: taskRepository,
            projectRepository: projectRepository,
            now: clock.now
        )
    }

    public func makeFetchStatistics() -> DefaultFetchFocusStatisticsUseCase {
        DefaultFetchFocusStatisticsUseCase(repository: repository)
    }
}
