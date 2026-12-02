//
//  PomodoroWorkflow.swift
//  TaskTrackKit
//
//  Created by Norman Sánchez on 01/12/26.
//

import Foundation

/// Shared steps of every Pomodoro command: restore the stored state, close overdue boundaries,
/// apply the command, persist, and only then update the ports.
struct PomodoroWorkflow {
    typealias Action = (PomodoroState, Date) throws -> PomodoroTransition

    let repository: any PomodoroRepository
    let effects: PomodoroSideEffects
    let engine: PomodoroEngine
    let now: () -> Date

    init(
        repository: any PomodoroRepository,
        notifications: any PomodoroNotificationScheduling,
        liveActivity: any PomodoroLiveActivityControlling,
        widget: any PomodoroWidgetPublishing,
        taskRepository: any TaskRepository,
        projectRepository: any ProjectRepository,
        now: @escaping () -> Date
    ) {
        let engine = PomodoroEngine()
        self.repository = repository
        self.engine = engine
        self.now = now
        self.effects = PomodoroSideEffects(
            notifications: notifications,
            liveActivity: liveActivity,
            widget: widget,
            taskRepository: taskRepository,
            projectRepository: projectRepository,
            engine: engine
        )
    }

    /// When `action` throws, the reconciled boundaries are still saved before the error is rethrown.
    func perform(
        observing: Bool,
        beforeEffects: () async -> Void = {},
        action: Action? = nil
    ) async throws -> PomodoroState {
        let now = now()
        let stored = PomodoroState(activeSession: try await repository.fetchActive())
        let reconciled = engine.reconcile(stored, at: now, observing: observing)
        var transition = reconciled
        var rejection: Error?
        if let action {
            do {
                transition = reconciled.followed(by: try action(reconciled.state, now))
            } catch {
                rejection = error
            }
        }
        if !transition.changes.isEmpty {
            try await repository.save(transition.changes)
        }
        if let rejection {
            if !reconciled.changes.isEmpty {
                await effects.apply(transition, at: now)
            }
            throw rejection
        }
        await beforeEffects()
        await effects.apply(transition, at: now)
        return transition.state
    }
}
