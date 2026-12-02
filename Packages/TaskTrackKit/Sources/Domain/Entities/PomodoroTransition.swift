//
//  PomodoroTransition.swift
//  TaskTrackKit
//
//  Created by Norman Sánchez on 01/12/26.
//

import Foundation

/// Result of a ``PomodoroEngine`` operation: the records to persist, the boundary events
/// crossed in order, and the resulting state.
nonisolated public struct PomodoroTransition: Equatable, Sendable {
    /// The latest version of each changed session, in first-change order.
    public private(set) var changes: [PomodoroSession] = []
    public private(set) var events: [PomodoroEvent]
    public private(set) var state: PomodoroState

    public init(changes: [PomodoroSession] = [], events: [PomodoroEvent] = [], state: PomodoroState) {
        self.events = events
        self.state = state
        changes.forEach { record($0) }
    }

    public var isEmpty: Bool { changes.isEmpty && events.isEmpty }

    public func followed(by next: PomodoroTransition) -> PomodoroTransition {
        var merged = self
        next.changes.forEach { merged.record($0) }
        merged.events += next.events
        merged.state = next.state
        return merged
    }

    mutating func record(_ session: PomodoroSession) {
        if let index = changes.firstIndex(where: { $0.id == session.id }) {
            changes[index] = session
        } else {
            changes.append(session)
        }
    }

    mutating func append(_ newEvents: [PomodoroEvent]) {
        events += newEvents
    }

    mutating func move(to newState: PomodoroState) {
        state = newState
    }
}
