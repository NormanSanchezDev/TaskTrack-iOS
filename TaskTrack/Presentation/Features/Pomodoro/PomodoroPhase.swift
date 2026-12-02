//
//  PomodoroPhase.swift
//  TaskTrack
//
//  Created by Norman Sánchez on 01/12/26.
//

import Foundation

/**
 * One stage of the Pomodoro cycle and its length.
 */
enum PomodoroPhase: Equatable {
    case focus
    case shortBreak
    case longBreak

    static let sessionsBeforeLongBreak = 4

    var duration: TimeInterval {
        switch self {
        case .focus: 25 * 60
        case .shortBreak: 5 * 60
        case .longBreak: 15 * 60
        }
    }

    var title: String {
        switch self {
        case .focus: "Focus"
        case .shortBreak: "Short break"
        case .longBreak: "Long break"
        }
    }

    var systemImage: String {
        switch self {
        case .focus: "brain.head.profile"
        case .shortBreak: "cup.and.saucer"
        case .longBreak: "figure.walk"
        }
    }
}
