//
//  PomodoroCycle.swift
//  TaskTrackKit
//
//  Created by Norman Sánchez on 01/12/26.
//

import Foundation

/// Fixed order of the eight segments of a Pomodoro cycle: four focus sessions
/// separated by three short breaks and closed by one long break.
nonisolated public enum PomodoroCycle {
    public static let phases: [PomodoroPhase] = [
        .focus, .shortBreak, .focus, .shortBreak, .focus, .shortBreak, .focus, .longBreak
    ]

    public static let focusSessionCount = 4

    public static var segmentCount: Int { phases.count }

    public static var lastSegmentIndex: Int { phases.count - 1 }

    public static var focusDuration: TimeInterval {
        phases.filter(\.isFocus).reduce(0) { $0 + $1.duration }
    }

    public static func phase(at segmentIndex: Int) -> PomodoroPhase {
        phases[segmentIndex]
    }

    /// The focus session, from 1 to ``focusSessionCount``, that a segment belongs to.
    /// A break shares the number of the focus session that precedes it.
    public static func focusSessionNumber(at segmentIndex: Int) -> Int {
        segmentIndex / 2 + 1
    }

    /// The two events raised when the segment at `segmentIndex` ends, in delivery order.
    public static func boundaryEvents(endingSegmentAt segmentIndex: Int) -> [PomodoroEvent] {
        switch phase(at: segmentIndex) {
        case .focus where segmentIndex == lastSegmentIndex - 1:
            [.fourthFocusCompleted, .longBreakStarted]
        case .focus:
            [.focusCompleted, .shortBreakStarted]
        case .shortBreak:
            [.shortBreakCompleted, .nextFocusStarted]
        case .longBreak:
            [.longBreakCompleted, .cycleCompleted]
        }
    }
}
