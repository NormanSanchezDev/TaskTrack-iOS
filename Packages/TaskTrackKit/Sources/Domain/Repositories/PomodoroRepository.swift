//
//  PomodoroRepository.swift
//  TaskTrackKit
//
//  Created by Norman Sánchez on 01/12/26.
//

import Foundation

public protocol PomodoroRepository {
    /// Inserts or updates every session, keyed by `cycleID` and `segmentIndex`, in a single write.
    ///
    /// A stored session that is completed, interrupted or canceled is final and stays unchanged.
    func save(_ sessions: [PomodoroSession]) async throws
    /// - Returns: The most recent active or paused session, if any.
    func fetchActive() async throws -> PomodoroSession?
    /// - Parameter interval: Keeps only sessions that started inside it, or `nil` for every session.
    func fetchSessions(startedIn interval: DateInterval?) async throws -> [PomodoroSession]
    /// - Returns: Every session recorded for the project or for any of the tasks, each once.
    func fetchSessions(projectID: UUID, taskIDs: Set<UUID>) async throws -> [PomodoroSession]
}
