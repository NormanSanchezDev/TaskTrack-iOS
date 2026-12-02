//
//  FakePomodoroNotificationScheduler.swift
//  TaskTrackKit
//
//  Created by Norman Sánchez on 01/12/26.
//

import Domain
import Foundation

/// Keeps pending requests like the notification center, and records every identifier ever
/// scheduled so tests can spot duplicates.
public final class FakePomodoroNotificationScheduler: PomodoroNotificationScheduling {
    public struct NotAuthorized: Error {}

    public var isAuthorized: Bool
    public private(set) var authorizationRequestCount = 0
    public private(set) var pending: [PomodoroNotificationRequest] = []
    public private(set) var scheduledIdentifiers: [String] = []

    public init(isAuthorized: Bool = true) {
        self.isAuthorized = isAuthorized
    }

    public var pendingIdentifiers: [String] { pending.map(\.identifier) }

    public func requestAuthorization() async throws -> Bool {
        authorizationRequestCount += 1
        return isAuthorized
    }

    public func replacePending(with requests: [PomodoroNotificationRequest]) async throws {
        pending = []
        guard isAuthorized else { throw NotAuthorized() }
        for request in requests where !pending.contains(where: { $0.identifier == request.identifier }) {
            pending.append(request)
        }
        scheduledIdentifiers += requests.map(\.identifier)
    }
}
