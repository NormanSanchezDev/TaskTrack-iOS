//
//  PomodoroPhase.swift
//  TaskTrackKit
//
//  Created by Norman Sánchez on 01/12/26.
//

import Foundation

nonisolated public enum PomodoroPhase: String, Codable, Sendable, CaseIterable {
    case focus
    case shortBreak
    case longBreak

    public var duration: TimeInterval {
        switch self {
        case .focus: 25 * 60
        case .shortBreak: 5 * 60
        case .longBreak: 20 * 60
        }
    }

    public var isFocus: Bool { self == .focus }
}
