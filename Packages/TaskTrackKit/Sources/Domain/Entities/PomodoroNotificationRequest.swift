//
//  PomodoroNotificationRequest.swift
//  TaskTrackKit
//
//  Created by Norman Sánchez on 01/12/26.
//

import Foundation

/// A local notification for one boundary event of a cycle.
nonisolated public struct PomodoroNotificationRequest: Equatable, Hashable, Codable, Sendable {
    public let cycleID: UUID
    /// The segment whose end raises the event.
    public let segmentIndex: Int
    public let event: PomodoroEvent
    /// The second event of a boundary fires one second after the first so they arrive in order.
    public let fireDate: Date

    public init(cycleID: UUID, segmentIndex: Int, event: PomodoroEvent, fireDate: Date) {
        self.cycleID = cycleID
        self.segmentIndex = segmentIndex
        self.event = event
        self.fireDate = fireDate
    }

    /// Stable identifier, so scheduling the same request twice replaces it instead of duplicating it.
    public var identifier: String {
        "\(Self.identifierPrefix)\(cycleID.uuidString).\(segmentIndex).\(event.rawValue)"
    }

    public var threadIdentifier: String {
        "\(Self.identifierPrefix)\(cycleID.uuidString)"
    }

    public static let identifierPrefix = "pomodoro."
}
