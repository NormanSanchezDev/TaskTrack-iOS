//
//  DefaultResumePomodoroUseCase.swift
//  TaskTrackKit
//
//  Created by Norman Sánchez on 01/12/26.
//

import Foundation

public struct DefaultResumePomodoroUseCase: ResumePomodoroUseCase {
    private let workflow: PomodoroWorkflow

    public init(
        repository: any PomodoroRepository,
        notifications: any PomodoroNotificationScheduling,
        liveActivity: any PomodoroLiveActivityControlling,
        widget: any PomodoroWidgetPublishing,
        taskRepository: any TaskRepository,
        projectRepository: any ProjectRepository,
        now: @escaping () -> Date = Date.init
    ) {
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

    public func callAsFunction() async throws -> PomodoroState {
        let engine = workflow.engine
        return try await workflow.perform(observing: true, action: { state, now in
            try engine.resume(state, at: now)
        })
    }
}
