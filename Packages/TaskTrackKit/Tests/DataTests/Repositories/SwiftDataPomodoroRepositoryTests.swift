//
//  SwiftDataPomodoroRepositoryTests.swift
//  TaskTrackKit
//
//  Created by Norman Sánchez on 01/12/26.
//

import Data
import Domain
import Foundation
import SwiftData
import Testing
import TestSupport

@Suite("SwiftData Pomodoro repository", .tags(.data, .repository, .persistence, .pomodoro, .slow))
struct SwiftDataPomodoroRepositoryTests {
    private let container: ModelContainer
    private let repository: SwiftDataPomodoroRepository
    private let engine = PomodoroEngine()
    private let start = Date(timeIntervalSinceReferenceDate: 0)
    private let taskID = UUID()
    private let projectID = UUID()

    init() throws {
        container = try PersistenceController.makeContainer(inMemory: true)
        repository = SwiftDataPomodoroRepository(context: container.mainContext)
    }

    private func startCycle() throws -> PomodoroTransition {
        try engine.start(from: .idle, taskID: taskID, projectID: projectID, at: start)
    }

    @Test("Saving the same session twice keeps one record per cycle and segment")
    func saveIsIdempotent() async throws {
        let started = try startCycle()

        try await repository.save(started.changes)
        try await repository.save(started.changes)

        let stored = try await repository.fetchSessions(startedIn: nil)
        #expect(stored.count == 1)
        #expect(stored.first?.taskID == taskID)
        #expect(stored.first?.projectID == projectID)
    }

    @Test("A paused session round-trips with its frozen remaining time")
    func pausedSessionRoundTrips() async throws {
        let paused = try engine.pause(try startCycle().state, at: start.addingTimeInterval(12 * 60))
        try await repository.save(paused.changes)

        let active = try #require(try await repository.fetchActive())

        #expect(active == paused.state.session)
        #expect(PomodoroState(activeSession: active).isPaused)
    }

    @Test("Reconciling a full cycle twice stores eight completed records and no active one")
    func fullCycleIsStoredOnce() async throws {
        let started = try startCycle()
        try await repository.save(started.changes)
        let finished = engine.reconcile(started.state, at: start.addingTimeInterval(135 * 60), observing: false)

        try await repository.save(finished.changes)
        try await repository.save(finished.changes)

        let stored = try await repository.fetchSessions(startedIn: nil)
        #expect(stored.count == 8)
        #expect(stored.map(\.segmentIndex) == Array(0..<8))
        #expect(stored.allSatisfy { $0.status == .completed })
        #expect(try await repository.fetchActive() == nil)
    }

    @Test("A completed record isn't overwritten by an older active version")
    func completedRecordIsFinal() async throws {
        let started = try startCycle()
        try await repository.save(started.changes)
        let finished = engine.reconcile(started.state, at: start.addingTimeInterval(26 * 60), observing: false)
        try await repository.save(finished.changes)

        try await repository.save(started.changes)

        let stored = try await repository.fetchSessions(startedIn: nil)
        #expect(stored.count == 2)
        #expect(stored.first?.status == .completed)
        #expect(try await repository.fetchActive()?.segmentIndex == 1)
    }

    @Test("Fetching by interval keeps only sessions that started inside it")
    func fetchFiltersByInterval() async throws {
        let started = try startCycle()
        let finished = engine.reconcile(started.state, at: start.addingTimeInterval(62 * 60), observing: false)
        try await repository.save(finished.changes)

        let firstHalfHour = DateInterval(start: start, duration: 30 * 60)
        let stored = try await repository.fetchSessions(startedIn: firstHalfHour)

        #expect(stored.map(\.segmentIndex) == [0, 1])
    }
}
