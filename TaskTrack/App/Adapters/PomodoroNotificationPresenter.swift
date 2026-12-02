//
//  PomodoroNotificationPresenter.swift
//  TaskTrack
//
//  Created by Norman Sánchez on 01/12/26.
//

import Foundation
import UserNotifications

/// Shows notifications as banners while TaskTrack is in the foreground.
nonisolated final class PomodoroNotificationPresenter: NSObject, UNUserNotificationCenterDelegate {
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        [.banner, .list, .sound]
    }
}
