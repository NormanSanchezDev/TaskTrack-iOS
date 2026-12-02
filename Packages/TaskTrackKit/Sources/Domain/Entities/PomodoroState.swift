//
//  PomodoroState.swift
//  TaskTrackKit
//
//  Created by Norman Sánchez on 01/12/26.
//

import Foundation

/// Single source of truth for the Pomodoro screen, derived from the active session record.
nonisolated public enum PomodoroState: Equatable, Hashable, Sendable {
    case idle
    case running(PomodoroSession)
    case paused(PomodoroSession)

    /// - Parameter activeSession: The stored session that is active or paused, if any.
    public init(activeSession: PomodoroSession?) {
        guard let activeSession else {
            self = .idle
            return
        }
        switch activeSession.status {
        case .active: self = .running(activeSession)
        case .paused: self = .paused(activeSession)
        case .completed, .interrupted, .canceled: self = .idle
        }
    }

    public var session: PomodoroSession? {
        switch self {
        case .idle: nil
        case .running(let session), .paused(let session): session
        }
    }

    public var phase: PomodoroPhase { session?.phase ?? .focus }

    public var focusSessionNumber: Int { session?.focusSessionNumber ?? 1 }

    public var isRunning: Bool {
        if case .running = self { true } else { false }
    }

    public var isPaused: Bool {
        if case .paused = self { true } else { false }
    }

    public func remaining(at now: Date) -> TimeInterval {
        session?.remaining(at: now) ?? PomodoroPhase.focus.duration
    }

    /// Elapsed fraction of the current segment, from `0` to `1`.
    public func progress(at now: Date) -> Double {
        1 - remaining(at: now) / phase.duration
    }
}
