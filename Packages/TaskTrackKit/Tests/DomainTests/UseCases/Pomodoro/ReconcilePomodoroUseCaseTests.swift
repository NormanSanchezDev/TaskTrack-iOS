//
//  ReconcilePomodoroUseCaseTests.swift
//  TaskTrackKit
//
//  Created by Norman Sánchez on 01/12/26.
//

import Domain
import Foundation
import Testing
import TestSupport

@Suite("Reconcile Pomodoro use case", .tags(.domain, .useCase, .pomodoro))
struct ReconcilePomodoroUseCaseTests {
    private let fixture = PomodoroFixture()

    @Test("After termination, a new use case restores the active session from the repository")
    func restoresActiveSessionAfterTermination() async throws {
        _ = try await fixture.makeStart()(task: fixture.task)
        fixture.clock.advance(by: 10 * 60)

        let state = try await fixture.makeReconcile()(observing: false)

        #expect(state.isRunning)
        #expect(state.remaining(at: fixture.clock.date) == 15 * 60)
        #expect(fixture.repository.sessions.count == 1)
        #expect(fixture.liveActivity.current?.segmentIndex == 0)
    }

    @Test("Restoring after the whole cycle has passed ends idle with eight completed records")
    func restoresFinishedCycle() async throws {
        _ = try await fixture.makeStart()(task: fixture.task)
        fixture.clock.advance(by: 4 * 60 * 60)

        let state = try await fixture.makeReconcile()(observing: false)

        #expect(state == .idle)
        #expect(fixture.repository.sessions.count == 8)
        #expect(fixture.repository.sessions.allSatisfy { $0.status == .completed && $0.verification == .scheduled })
        #expect(fixture.notifications.pending.isEmpty)
        #expect(fixture.liveActivity.current == nil)
        #expect(fixture.widget.latest == nil)
    }

    @Test("Several missed boundaries are closed in one pass")
    func reconcilesMultipleBoundaries() async throws {
        _ = try await fixture.makeStart()(task: fixture.task)
        fixture.clock.advance(by: 62 * 60)

        let state = try await fixture.makeReconcile()(observing: false)

        #expect(state.focusSessionNumber == 3)
        #expect(state.phase == .focus)
        #expect(fixture.repository.sessions.map(\.segmentIndex).sorted() == [0, 1, 2, 3, 4])
        #expect(fixture.notifications.pending.count == 8)
    }

    @Test("Reconciling twice neither duplicates records nor notifications")
    func reconcileTwiceIsIdempotent() async throws {
        _ = try await fixture.makeStart()(task: fixture.task)
        fixture.clock.advance(by: 62 * 60)
        let reconcile = fixture.makeReconcile()

        let first = try await reconcile(observing: false)
        let sessionsAfterFirst = fixture.repository.sessions
        let saves = fixture.repository.saveCount
        let pendingAfterFirst = fixture.notifications.pendingIdentifiers
        let second = try await reconcile(observing: false)

        #expect(second == first)
        #expect(fixture.repository.sessions == sessionsAfterFirst)
        #expect(fixture.repository.saveCount == saves)
        #expect(fixture.notifications.pendingIdentifiers == pendingAfterFirst)
        #expect(Set(pendingAfterFirst).count == pendingAfterFirst.count)
    }

    @Test("A completed session is never reinserted or reopened by a stale save")
    func completedSessionIsFinal() async throws {
        _ = try await fixture.makeStart()(task: fixture.task)
        let stale = try #require(fixture.repository.sessions.first)
        fixture.clock.advance(by: 26 * 60)
        _ = try await fixture.makeReconcile()(observing: false)

        try await fixture.repository.save([stale])

        let focus = fixture.repository.sessions.filter { $0.segmentIndex == 0 }
        #expect(focus.count == 1)
        #expect(focus.first?.status == .completed)
    }

    @Test("A clock moved backwards changes nothing")
    func clockMovedBackwards() async throws {
        _ = try await fixture.makeStart()(task: fixture.task)
        let started = fixture.repository.sessions
        fixture.clock.advance(by: -30 * 60)

        let state = try await fixture.makeReconcile()(observing: false)

        #expect(state.remaining(at: fixture.clock.date) == 25 * 60)
        #expect(fixture.repository.sessions == started)
    }

    @Test("With 15 minutes left, ten minutes with the device locked leaves 5 minutes")
    func lockedTenMinutesWithFifteenLeft() async throws {
        _ = try await fixture.makeStart()(task: fixture.task)
        fixture.clock.advance(by: 10 * 60)
        let beforeLock = try await fixture.makeReconcile()(observing: true)
        #expect(beforeLock.remaining(at: fixture.clock.date) == 15 * 60)
        fixture.clock.advance(by: 10 * 60)

        let afterUnlock = try await fixture.makeReconcile()(observing: false)

        #expect(afterUnlock.isRunning)
        #expect(afterUnlock.phase == .focus)
        #expect(afterUnlock.remaining(at: fixture.clock.date) == 5 * 60)
        #expect(fixture.repository.sessions.count == 1)
        #expect(fixture.notifications.pending.first?.fireDate == fixture.clock.date.addingTimeInterval(5 * 60))
    }

    @Test("After termination, a paused cycle is restored paused with its frozen time")
    func restoresPausedSessionAfterTermination() async throws {
        _ = try await fixture.makeStart()(task: fixture.task)
        fixture.clock.advance(by: 12 * 60)
        _ = try await fixture.makePause()()
        fixture.clock.advance(by: 3 * 60 * 60)

        let state = try await fixture.makeReconcile()(observing: false)

        #expect(state.isPaused)
        #expect(state.remaining(at: fixture.clock.date) == 13 * 60)
        #expect(fixture.repository.sessions.count == 1)
        #expect(fixture.notifications.pending.isEmpty)
        #expect(fixture.liveActivity.current?.pausedRemaining == TimeInterval(13 * 60))
    }

    @Test("Restoring an ended cycle again, from new use cases, never reinserts its records")
    func restoringEndedCycleNeverReinserts() async throws {
        _ = try await fixture.makeStart()(task: fixture.task)
        fixture.clock.advance(by: 135 * 60)
        _ = try await fixture.makeReconcile()(observing: false)
        let ended = fixture.repository.sessions

        for _ in 0..<3 {
            fixture.clock.advance(by: 60)
            #expect(try await fixture.makeReconcile()(observing: false) == .idle)
        }

        #expect(fixture.repository.sessions == ended)
        #expect(fixture.repository.sessions.count == 8)
    }

    @Test("A clock moved backwards and then set right keeps the original schedule")
    func clockSetBackThenRestoredKeepsSchedule() async throws {
        _ = try await fixture.makeStart()(task: fixture.task)
        fixture.clock.advance(by: -60 * 60)
        _ = try await fixture.makeReconcile()(observing: false)
        fixture.clock.advance(by: 60 * 60 + 25 * 60)

        let state = try await fixture.makeReconcile()(observing: false)

        let focus = try #require(fixture.repository.sessions.first { $0.segmentIndex == 0 })
        #expect(state.phase == .shortBreak)
        #expect(focus.status == .completed)
        #expect(focus.completedAt == Date(timeIntervalSinceReferenceDate: 25 * 60))
        #expect(focus.accumulatedFocusDuration == 25 * 60)
    }

    @Test("Setting the clock back after closing boundaries never reopens or removes them")
    func clockSetBackAfterBoundariesKeepsRecords() async throws {
        _ = try await fixture.makeStart()(task: fixture.task)
        fixture.clock.advance(by: 62 * 60)
        _ = try await fixture.makeReconcile()(observing: false)
        let closed = fixture.repository.sessions
        fixture.clock.advance(by: -62 * 60)

        let state = try await fixture.makeReconcile()(observing: false)

        #expect(fixture.repository.sessions == closed)
        #expect(state.focusSessionNumber == 3)
        #expect(state.remaining(at: fixture.clock.date) == 25 * 60)
    }

    @Test("A foreground tick right at the boundary marks the focus as observed")
    func foregroundTickIsObserved() async throws {
        _ = try await fixture.makeStart()(task: fixture.task)
        fixture.clock.advance(by: 25 * 60 + 1)

        _ = try await fixture.makeReconcile()(observing: true)

        #expect(fixture.repository.sessions.first?.verification == .observed)
    }
}
