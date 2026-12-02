//
//  PomodoroEvent.swift
//  TaskTrackKit
//
//  Created by Norman Sánchez on 01/12/26.
//

import Foundation

nonisolated public enum PomodoroEvent: String, Codable, Sendable, CaseIterable {
    case focusCompleted
    case shortBreakStarted
    case shortBreakCompleted
    case nextFocusStarted
    case fourthFocusCompleted
    case longBreakStarted
    case longBreakCompleted
    case cycleCompleted
}
