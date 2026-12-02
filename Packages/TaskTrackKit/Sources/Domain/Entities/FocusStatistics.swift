//
//  FocusStatistics.swift
//  TaskTrackKit
//
//  Created by Norman Sánchez on 01/12/26.
//

import Foundation

/// Focused work totals. Breaks and paused time never count.
nonisolated public struct FocusStatistics: Equatable, Sendable {
    public var completedSessions: Int
    public var completedFocusDuration: TimeInterval
    /// Part of ``completedFocusDuration`` closed from the schedule while the app wasn't in the foreground.
    public var scheduledFocusDuration: TimeInterval
    public var interruptedFocusDuration: TimeInterval

    public init(
        completedSessions: Int = 0,
        completedFocusDuration: TimeInterval = 0,
        scheduledFocusDuration: TimeInterval = 0,
        interruptedFocusDuration: TimeInterval = 0
    ) {
        self.completedSessions = completedSessions
        self.completedFocusDuration = completedFocusDuration
        self.scheduledFocusDuration = scheduledFocusDuration
        self.interruptedFocusDuration = interruptedFocusDuration
    }

    public init(sessions: some Sequence<PomodoroSession>) {
        self.init()
        for session in sessions {
            record(session)
        }
    }

    /// Adds a session following the focus rule: only focus segments count, completed ones
    /// towards ``completedFocusDuration`` and interrupted ones apart. Breaks, active, paused
    /// and canceled sessions add nothing.
    public mutating func record(_ session: PomodoroSession) {
        guard session.phase.isFocus else { return }
        switch session.status {
        case .completed:
            completedSessions += 1
            completedFocusDuration += session.accumulatedFocusDuration
            if session.verification == .scheduled {
                scheduledFocusDuration += session.accumulatedFocusDuration
            }
        case .interrupted:
            interruptedFocusDuration += session.accumulatedFocusDuration
        case .active, .paused, .canceled:
            break
        }
    }
}
