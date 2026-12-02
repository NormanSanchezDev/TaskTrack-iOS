//
//  SwiftDataPomodoroRepository.swift
//  TaskTrackKit
//
//  Created by Norman Sánchez on 01/12/26.
//

import Domain
import Foundation
import SwiftData

public final class SwiftDataPomodoroRepository: PomodoroRepository {
    private let context: ModelContext
    /// Keeps the store alive when a preview outlives the factory that supplied its main context.
    private let container: ModelContainer

    public init(context: ModelContext) {
        self.context = context
        container = context.container
    }

    public func save(_ sessions: [PomodoroSession]) async throws {
        do {
            for session in sessions {
                try upsert(session)
            }
            try context.save()
        } catch {
            context.rollback()
            throw error
        }
    }

    public func fetchActive() async throws -> PomodoroSession? {
        let active = PomodoroSessionStatus.active.rawValue
        let paused = PomodoroSessionStatus.paused.rawValue
        var descriptor = FetchDescriptor<PomodoroSessionEntity>(
            predicate: #Predicate { $0.statusRaw == active || $0.statusRaw == paused },
            sortBy: [SortDescriptor(\.startedAt, order: .reverse), SortDescriptor(\.segmentIndex, order: .reverse)]
        )
        descriptor.fetchLimit = 1
        return try context.fetch(descriptor).first.flatMap(PomodoroSessionMapper.toDomain)
    }

    public func fetchSessions(startedIn interval: DateInterval?) async throws -> [PomodoroSession] {
        try context.fetch(descriptor(startedIn: interval)).compactMap(PomodoroSessionMapper.toDomain)
    }

    public func fetchSessions(projectID: UUID, taskIDs: Set<UUID>) async throws -> [PomodoroSession] {
        let taskIDs = Array(taskIDs)
        let descriptor = FetchDescriptor<PomodoroSessionEntity>(
            predicate: #Predicate { $0.projectID == projectID || taskIDs.contains($0.taskID) },
            sortBy: [SortDescriptor(\.startedAt), SortDescriptor(\.segmentIndex)]
        )
        return try context.fetch(descriptor).compactMap(PomodoroSessionMapper.toDomain)
    }

    private func upsert(_ session: PomodoroSession) throws {
        guard let existing = try entity(cycleID: session.cycleID, segmentIndex: session.segmentIndex) else {
            context.insert(PomodoroSessionMapper.makeEntity(from: session))
            return
        }
        let isFinal = PomodoroSessionStatus(rawValue: existing.statusRaw)?.isTerminal ?? false
        guard !isFinal else { return }
        PomodoroSessionMapper.apply(session, to: existing)
    }

    private func entity(cycleID: UUID, segmentIndex: Int) throws -> PomodoroSessionEntity? {
        var descriptor = FetchDescriptor<PomodoroSessionEntity>(
            predicate: #Predicate { $0.cycleID == cycleID && $0.segmentIndex == segmentIndex }
        )
        descriptor.fetchLimit = 1
        return try context.fetch(descriptor).first
    }

    private func descriptor(startedIn interval: DateInterval?) -> FetchDescriptor<PomodoroSessionEntity> {
        let order = [SortDescriptor(\PomodoroSessionEntity.startedAt), SortDescriptor(\.segmentIndex)]
        guard let interval else { return FetchDescriptor(sortBy: order) }
        let start = interval.start
        let end = interval.end
        return FetchDescriptor(
            predicate: #Predicate { $0.startedAt >= start && $0.startedAt < end },
            sortBy: order
        )
    }
}
