//
//  PomodoroNotificationScheduling.swift
//  TaskTrackKit
//
//  Created by Norman Sánchez on 01/12/26.
//

import Foundation

public protocol PomodoroNotificationScheduling {
    /// Asks for permission the first time it's called.
    ///
    /// - Returns: Whether TaskTrack may deliver notifications.
    func requestAuthorization() async throws -> Bool
    /// Removes every pending Pomodoro notification, then schedules `requests`.
    func replacePending(with requests: [PomodoroNotificationRequest]) async throws
}
