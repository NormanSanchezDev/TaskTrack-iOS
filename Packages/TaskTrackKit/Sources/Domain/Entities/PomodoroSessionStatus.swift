//
//  PomodoroSessionStatus.swift
//  TaskTrackKit
//
//  Created by Norman Sánchez on 01/12/26.
//

import Foundation

nonisolated public enum PomodoroSessionStatus: String, Codable, Sendable, CaseIterable {
    case active
    case paused
    case completed
    /// A focus session stopped by the user after at least one second of focused work.
    case interrupted
    case canceled

    public var isTerminal: Bool {
        switch self {
        case .active, .paused: false
        case .completed, .interrupted, .canceled: true
        }
    }
}
