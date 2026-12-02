//
//  UserNotificationsPomodoroScheduler.swift
//  TaskTrack
//
//  Created by Norman Sánchez on 01/12/26.
//

import Domain
import Foundation
import UserNotifications

final class UserNotificationsPomodoroScheduler: PomodoroNotificationScheduling {
    private let center: UNUserNotificationCenter
    private let now: () -> Date

    init(center: UNUserNotificationCenter = .current(), now: @escaping () -> Date = Date.init) {
        self.center = center
        self.now = now
    }

    func requestAuthorization() async throws -> Bool {
        try await center.requestAuthorization(options: [.alert, .sound])
    }

    /// Delivered notifications of the cycle being scheduled stay in Notification Center so a banner
    /// shown at a boundary isn't withdrawn; those of older cycles are removed. Past fire dates are skipped.
    func replacePending(with requests: [PomodoroNotificationRequest]) async throws {
        await removePendingPomodoroNotifications()
        if let currentThread = requests.first?.threadIdentifier {
            await removeDeliveredPomodoroNotifications(outside: currentThread)
        }
        guard await isAuthorized() else { return }
        let date = now()
        for request in requests {
            let interval = request.fireDate.timeIntervalSince(date)
            guard interval > 0 else { continue }
            try await center.add(makeRequest(for: request, firingAfter: interval))
        }
    }

    private func removePendingPomodoroNotifications() async {
        let identifiers = await center.pendingNotificationRequests()
            .map(\.identifier)
            .filter(Self.isPomodoroIdentifier)
        center.removePendingNotificationRequests(withIdentifiers: identifiers)
    }

    private func removeDeliveredPomodoroNotifications(outside threadIdentifier: String) async {
        let identifiers = await center.deliveredNotifications()
            .map(\.request)
            .filter { Self.isPomodoroIdentifier($0.identifier) && $0.content.threadIdentifier != threadIdentifier }
            .map(\.identifier)
        center.removeDeliveredNotifications(withIdentifiers: identifiers)
    }

    private func isAuthorized() async -> Bool {
        switch await center.notificationSettings().authorizationStatus {
        case .authorized, .provisional, .ephemeral: true
        case .denied, .notDetermined: false
        @unknown default: false
        }
    }

    private func makeRequest(
        for request: PomodoroNotificationRequest,
        firingAfter interval: TimeInterval
    ) -> UNNotificationRequest {
        let content = UNMutableNotificationContent()
        content.title = request.event.notificationTitle
        content.body = request.event.notificationBody
        content.threadIdentifier = request.threadIdentifier
        content.sound = .default
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: interval, repeats: false)
        return UNNotificationRequest(identifier: request.identifier, content: content, trigger: trigger)
    }

    private static func isPomodoroIdentifier(_ identifier: String) -> Bool {
        identifier.hasPrefix(PomodoroNotificationRequest.identifierPrefix)
    }
}
