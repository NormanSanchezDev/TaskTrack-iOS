//
//  PomodoroWidgetStore.swift
//  TaskTrack
//
//  Created by Norman Sánchez on 01/12/26.
//

import Domain
import Foundation

/// Snapshot of the active cycle in the App Group defaults, written by the app and read by the widget extension.
nonisolated struct PomodoroWidgetStore {
    static let appGroupIdentifier = "group.dev.normansanchez.TaskTrack"

    private static let snapshotKey = "pomodoro.snapshot"

    private let defaults: UserDefaults

    /// - Returns: `nil` when the App Group container isn't available to this process.
    init?(suiteName: String = Self.appGroupIdentifier) {
        guard let defaults = UserDefaults(suiteName: suiteName) else { return nil }
        self.defaults = defaults
    }

    /// - Returns: `nil` when nothing is stored or the stored data can't be decoded.
    func snapshot() -> PomodoroSnapshot? {
        guard let data = defaults.data(forKey: Self.snapshotKey) else { return nil }
        return try? JSONDecoder().decode(PomodoroSnapshot.self, from: data)
    }

    /// Passing `nil` removes the stored snapshot.
    func save(_ snapshot: PomodoroSnapshot?) throws {
        guard let snapshot else {
            defaults.removeObject(forKey: Self.snapshotKey)
            return
        }
        defaults.set(try JSONEncoder().encode(snapshot), forKey: Self.snapshotKey)
    }
}
