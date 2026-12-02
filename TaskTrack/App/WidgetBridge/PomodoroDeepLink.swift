//
//  PomodoroDeepLink.swift
//  TaskTrack
//
//  Created by Norman Sánchez on 01/12/26.
//

import Foundation

/// URL that the widget and the Live Activity open to show the Pomodoro screen.
nonisolated enum PomodoroDeepLink {
    static let url = URL(string: "tasktrack://pomodoro")

    static func matches(_ url: URL) -> Bool {
        url.scheme == "tasktrack" && url.host() == "pomodoro"
    }
}
