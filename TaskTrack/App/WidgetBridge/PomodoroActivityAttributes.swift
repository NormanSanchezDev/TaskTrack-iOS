//
//  PomodoroActivityAttributes.swift
//  TaskTrack
//
//  Created by Norman Sánchez on 01/12/26.
//

import ActivityKit
import Domain
import Foundation

/// Live Activity of one Pomodoro cycle. Shared by the app, which starts it, and the widget extension, which draws it.
nonisolated struct PomodoroActivityAttributes: ActivityAttributes {
    typealias ContentState = PomodoroSnapshot

    let cycleID: UUID
}
