//
//  DefaultStartPomodoroUseCase.swift
//  TaskTrackKit
//
//  Created by Norman Sánchez on 01/12/26.
//

import Foundation

public struct DefaultStartPomodoroUseCase: StartPomodoroUseCase {
    private let workflow: PomodoroWorkflow
    private let taskRepository: any TaskRepository

    public init(
        repository: any PomodoroRepository,
        notifications: any PomodoroNotificationScheduling,
        liveActivity: any PomodoroLiveActivityControlling,
        widget: any PomodoroWidgetPublishing,
        taskRepository: any TaskRepository,
        projectRepository: any ProjectRepository,
        now: @escaping () -> Date = Date.init
    ) {
        self.taskRepository = taskRepository
        workflow = PomodoroWorkflow(
            repository: repository,
            notifications: notifications,
            liveActivity: liveActivity,
            widget: widget,
            taskRepository: taskRepository,
            projectRepository: projectRepository,
            now: now
        )
    }

    public func callAsFunction(task: TaskItem) async throws -> PomodoroStartResult {
        guard let stored = try await taskRepository.fetch(id: task.id) else {
            throw PomodoroError.taskNotFound
        }
        let engine = workflow.engine
        let effects = workflow.effects
        var authorized = false
        let state = try await workflow.perform(
            observing: true,
            beforeEffects: { authorized = await effects.requestNotificationAuthorization() },
            action: { state, now in
                try engine.start(from: state, taskID: stored.id, projectID: stored.projectID, at: now)
            }
        )
        return PomodoroStartResult(state: state, notificationsAuthorized: authorized)
    }
}
