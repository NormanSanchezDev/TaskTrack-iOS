//
//  PomodoroSideEffects.swift
//  TaskTrackKit
//
//  Created by Norman Sánchez on 01/12/26.
//

import Foundation

/// Mirrors a persisted state in notifications, the Live Activity and the widget.
/// Port failures are swallowed so they never undo or block a saved transition.
struct PomodoroSideEffects {
    let notifications: any PomodoroNotificationScheduling
    let liveActivity: any PomodoroLiveActivityControlling
    let widget: any PomodoroWidgetPublishing
    let taskRepository: any TaskRepository
    let projectRepository: any ProjectRepository
    let engine: PomodoroEngine

    func requestNotificationAuthorization() async -> Bool {
        (try? await notifications.requestAuthorization()) ?? false
    }

    func apply(_ transition: PomodoroTransition, at now: Date) async {
        try? await notifications.replacePending(with: engine.pendingNotifications(after: transition, at: now))
        let snapshot = await makeSnapshot(of: transition.state)
        if let snapshot {
            try? await liveActivity.show(snapshot)
        } else {
            try? await liveActivity.end()
        }
        try? await widget.publish(snapshot)
    }

    private func makeSnapshot(of state: PomodoroState) async -> PomodoroSnapshot? {
        guard let session = state.session else { return nil }
        let task = (try? await taskRepository.fetch(id: session.taskID)) ?? nil
        let project = (try? await projectRepository.fetch(id: session.projectID)) ?? nil
        return PomodoroSnapshot(state: state, taskTitle: task?.title, projectTitle: project?.name)
    }
}
