//
//  NoOpPomodoroNotificationScheduler.swift
//  TaskTrack
//
//  Created by Norman Sánchez on 01/12/26.
//

import Domain
import Foundation

/// Schedules nothing and reports notifications as not authorized. Used by previews and tests.
struct NoOpPomodoroNotificationScheduler: PomodoroNotificationScheduling {
    func requestAuthorization() async throws -> Bool { false }

    func replacePending(with requests: [PomodoroNotificationRequest]) async throws {}
}
