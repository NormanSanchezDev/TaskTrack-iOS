//
//  PomodoroEvent+NotificationContent.swift
//  TaskTrack
//
//  Created by Norman Sánchez on 01/12/26.
//

import Domain
import Foundation

extension PomodoroEvent {
    var notificationTitle: String {
        switch self {
        case .focusCompleted: String(localized: "Focus Session Completed")
        case .shortBreakStarted: String(localized: "Time for a Break")
        case .shortBreakCompleted: String(localized: "Break Completed")
        case .nextFocusStarted: String(localized: "Next Focus Started")
        case .fourthFocusCompleted: String(localized: "Four Focus Sessions Completed")
        case .longBreakStarted: String(localized: "Long Break Started")
        case .longBreakCompleted: String(localized: "Long Break Completed")
        case .cycleCompleted: String(localized: "Pomodoro Cycle Completed")
        }
    }

    var notificationBody: String {
        switch self {
        case .focusCompleted:
            String(localized: "Great work! You completed 25 minutes of focused work.")
        case .shortBreakStarted:
            String(localized: "Your 5-minute break has started. Take a moment to recharge.")
        case .shortBreakCompleted:
            String(localized: "Your break is over. Time to get back to your task.")
        case .nextFocusStarted:
            String(localized: "Your next 25-minute focus session has started. Stay with your task.")
        case .fourthFocusCompleted:
            String(localized: "Great work! You completed all four focus sessions of this cycle.")
        case .longBreakStarted:
            String(localized: "You completed four focus sessions. Enjoy your 20-minute break.")
        case .longBreakCompleted:
            String(localized: "Your long break is over. You're ready for what comes next.")
        case .cycleCompleted:
            String(localized: "Great job! You completed a full Pomodoro cycle with 100 minutes of focused work.")
        }
    }
}
