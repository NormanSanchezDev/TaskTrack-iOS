//
//  PomodoroSnapshot.swift
//  TaskTrackKit
//
//  Created by Norman Sánchez on 01/12/26.
//

import Foundation

/// Cycle state shared with the widget and the Live Activity.
nonisolated public struct PomodoroSnapshot: Equatable, Hashable, Codable, Sendable {
    public var cycleID: UUID
    public var taskID: UUID
    public var projectID: UUID
    public var segmentIndex: Int
    /// End of the current segment while running; `nil` while paused.
    public var expectedEndAt: Date?
    /// Time left while paused; `nil` while running.
    public var pausedRemaining: TimeInterval?
    public var taskTitle: String?
    public var projectTitle: String?

    public init(
        cycleID: UUID,
        taskID: UUID,
        projectID: UUID,
        segmentIndex: Int,
        expectedEndAt: Date?,
        pausedRemaining: TimeInterval?,
        taskTitle: String? = nil,
        projectTitle: String? = nil
    ) {
        self.cycleID = cycleID
        self.taskID = taskID
        self.projectID = projectID
        self.segmentIndex = segmentIndex
        self.expectedEndAt = expectedEndAt
        self.pausedRemaining = pausedRemaining
        self.taskTitle = taskTitle
        self.projectTitle = projectTitle
    }

    /// - Returns: `nil` when no cycle is active.
    public init?(state: PomodoroState, taskTitle: String? = nil, projectTitle: String? = nil) {
        guard let session = state.session else { return nil }
        self.init(
            cycleID: session.cycleID,
            taskID: session.taskID,
            projectID: session.projectID,
            segmentIndex: session.segmentIndex,
            expectedEndAt: state.isRunning ? session.expectedEndAt : nil,
            pausedRemaining: state.isPaused ? session.remainingDuration : nil,
            taskTitle: taskTitle,
            projectTitle: projectTitle
        )
    }

    public var phase: PomodoroPhase { PomodoroCycle.phase(at: segmentIndex) }

    public var focusSessionNumber: Int { PomodoroCycle.focusSessionNumber(at: segmentIndex) }

    public var isPaused: Bool { expectedEndAt == nil }

    public func remaining(at now: Date) -> TimeInterval {
        guard let expectedEndAt else { return pausedRemaining ?? phase.duration }
        return min(max(0, expectedEndAt.timeIntervalSince(now)), phase.duration)
    }

    /// Elapsed fraction of the current segment, from `0` to `1`.
    public func progress(at now: Date) -> Double {
        1 - remaining(at: now) / phase.duration
    }
}
