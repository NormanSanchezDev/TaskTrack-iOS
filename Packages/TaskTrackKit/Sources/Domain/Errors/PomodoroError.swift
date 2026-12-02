//
//  PomodoroError.swift
//  TaskTrackKit
//
//  Created by Norman Sánchez on 01/12/26.
//

import Foundation

/// Pomodoro transitions rejected by the state machine.
public enum PomodoroError: LocalizedError, Equatable {
    case cycleAlreadyActive
    case noActiveCycle
    case notRunning
    case notPaused
    case taskNotFound

    public var errorDescription: String? {
        switch self {
        case .cycleAlreadyActive: "A Pomodoro cycle is already in progress."
        case .noActiveCycle: "There's no Pomodoro cycle in progress."
        case .notRunning: "The Pomodoro timer isn't running."
        case .notPaused: "The Pomodoro timer isn't paused."
        case .taskNotFound: "Task not found."
        }
    }
}
