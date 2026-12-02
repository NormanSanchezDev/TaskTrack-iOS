//
//  FakePomodoroRepository.swift
//  TaskTrackKit
//
//  Created by Norman Sánchez on 01/12/26.
//

import Domain
import Foundation

/// In-memory ``PomodoroRepository`` with the same upsert rules as the SwiftData one.
public final class FakePomodoroRepository: PomodoroRepository {
    public struct SaveFailed: Error {}
    public struct FetchFailed: Error {}

    public private(set) var sessions: [PomodoroSession] = []
    public private(set) var saveCount = 0
    public var failsOnSave = false
    /// Makes the project session query throw, so project statistics fail to load.
    public var failsOnFetch = false

    public init(sessions: [PomodoroSession] = []) {
        self.sessions = sessions
    }

    public func save(_ newSessions: [PomodoroSession]) async throws {
        guard !failsOnSave else { throw SaveFailed() }
        saveCount += 1
        for session in newSessions {
            upsert(session)
        }
    }

    public func fetchActive() async throws -> PomodoroSession? {
        sessions
            .filter { !$0.status.isTerminal }
            .max { ($0.startedAt, $0.segmentIndex) < ($1.startedAt, $1.segmentIndex) }
    }

    public func fetchSessions(startedIn interval: DateInterval?) async throws -> [PomodoroSession] {
        sessions.filter { session in
            guard let interval else { return true }
            return session.startedAt >= interval.start && session.startedAt < interval.end
        }
    }

    public func fetchSessions(projectID: UUID, taskIDs: Set<UUID>) async throws -> [PomodoroSession] {
        guard !failsOnFetch else { throw FetchFailed() }
        return sessions.filter { $0.projectID == projectID || taskIDs.contains($0.taskID) }
    }

    private func upsert(_ session: PomodoroSession) {
        let index = sessions.firstIndex {
            $0.cycleID == session.cycleID && $0.segmentIndex == session.segmentIndex
        }
        guard let index else {
            sessions.append(session)
            return
        }
        guard !sessions[index].status.isTerminal else { return }
        sessions[index] = session
    }
}
