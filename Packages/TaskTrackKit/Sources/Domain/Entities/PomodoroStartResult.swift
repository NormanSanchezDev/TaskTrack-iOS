//
//  PomodoroStartResult.swift
//  TaskTrackKit
//
//  Created by Norman Sánchez on 01/12/26.
//

import Foundation

nonisolated public struct PomodoroStartResult: Equatable, Sendable {
    public let state: PomodoroState
    /// `false` when the user denied notifications. The timer runs the same way.
    public let notificationsAuthorized: Bool

    public init(state: PomodoroState, notificationsAuthorized: Bool) {
        self.state = state
        self.notificationsAuthorized = notificationsAuthorized
    }
}
