//
//  PomodoroSession.swift
//  TaskTrackKit
//
//  Created by Norman Sánchez on 01/12/26.
//

import Foundation

/// Persisted record of one segment of a Pomodoro cycle, unique per `cycleID` and `segmentIndex`.
nonisolated public struct PomodoroSession: Identifiable, Equatable, Hashable, Codable, Sendable {
    public let id: UUID
    public let cycleID: UUID
    public let taskID: UUID
    public let projectID: UUID
    public let segmentIndex: Int
    public var startedAt: Date
    /// Scheduled end while active; `nil` while paused.
    public var expectedEndAt: Date?
    /// When the segment completed, was interrupted or was canceled.
    public var completedAt: Date?
    /// Focused time counted at the last pause, stop or completion. Always `0` for breaks.
    public var accumulatedFocusDuration: TimeInterval
    /// Time left at the last start, resume or pause.
    public var remainingDuration: TimeInterval
    public var status: PomodoroSessionStatus
    public var verification: PomodoroVerification?

    public var phase: PomodoroPhase { PomodoroCycle.phase(at: segmentIndex) }

    public var focusSessionNumber: Int { PomodoroCycle.focusSessionNumber(at: segmentIndex) }

    public init(
        id: UUID = UUID(),
        cycleID: UUID,
        taskID: UUID,
        projectID: UUID,
        segmentIndex: Int,
        startedAt: Date,
        expectedEndAt: Date?,
        completedAt: Date? = nil,
        accumulatedFocusDuration: TimeInterval = 0,
        remainingDuration: TimeInterval,
        status: PomodoroSessionStatus,
        verification: PomodoroVerification? = nil
    ) {
        self.id = id
        self.cycleID = cycleID
        self.taskID = taskID
        self.projectID = projectID
        self.segmentIndex = segmentIndex
        self.startedAt = startedAt
        self.expectedEndAt = expectedEndAt
        self.completedAt = completedAt
        self.accumulatedFocusDuration = accumulatedFocusDuration
        self.remainingDuration = remainingDuration
        self.status = status
        self.verification = verification
    }

    /// Time left at `now`, kept between `0` and the time left at the last start or resume,
    /// so a clock moved backwards never adds time.
    public func remaining(at now: Date) -> TimeInterval {
        switch status {
        case .active:
            guard let expectedEndAt else { return remainingDuration }
            return min(max(0, expectedEndAt.timeIntervalSince(now)), remainingDuration)
        case .paused:
            return remainingDuration
        case .completed, .interrupted, .canceled:
            return 0
        }
    }

    /// Focused time at `now`, excluding paused intervals. Always `0` for breaks.
    public func focusedDuration(at now: Date) -> TimeInterval {
        guard phase.isFocus else { return 0 }
        guard status == .active else { return accumulatedFocusDuration }
        return phase.duration - remaining(at: now)
    }
}
