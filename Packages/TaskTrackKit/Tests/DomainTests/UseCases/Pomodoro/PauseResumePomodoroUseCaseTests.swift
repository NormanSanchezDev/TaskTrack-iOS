//
//  PauseResumePomodoroUseCaseTests.swift
//  TaskTrackKit
//
//  Created by Norman Sánchez on 01/12/26.
//

import Domain
import Foundation
import Testing
import TestSupport

@Suite("Pause and resume Pomodoro use cases", .tags(.domain, .useCase, .pomodoro))
struct PauseResumePomodoroUseCaseTests {
    private let fixture = PomodoroFixture()

    @Test("Pausing at 12 minutes keeps 13 minutes and cancels pending notifications")
    func pauseFreezesRemainingTime() async throws {
        _ = try await fixture.makeStart()(task: fixture.task)
        fixture.clock.advance(by: 12 * 60)

        let state = try await fixture.makePause()()

        let stored = try #require(fixture.repository.sessions.first)
        #expect(state.isPaused)
        #expect(stored.status == .paused)
        #expect(stored.remainingDuration == 13 * 60)
        #expect(fixture.notifications.pending.isEmpty)
        #expect(fixture.liveActivity.current?.isPaused == true)
        #expect(fixture.widget.latest?.pausedRemaining == TimeInterval(13 * 60))
    }

    @Test("Resuming continues from 13 minutes and the pause never counts as focus")
    func resumeContinuesFromPausedTime() async throws {
        _ = try await fixture.makeStart()(task: fixture.task)
        fixture.clock.advance(by: 12 * 60)
        _ = try await fixture.makePause()()
        fixture.clock.advance(by: 30 * 60)

        let state = try await fixture.makeResume()()

        #expect(state.remaining(at: fixture.clock.date) == 13 * 60)
        #expect(fixture.notifications.pending.first?.fireDate == fixture.clock.date.addingTimeInterval(13 * 60))
        #expect(fixture.notifications.pending.count == 16)

        fixture.clock.advance(by: 13 * 60)
        _ = try await fixture.makeReconcile()(observing: false)
        let focus = try #require(fixture.repository.sessions.first { $0.segmentIndex == 0 })
        #expect(focus.status == .completed)
        #expect(focus.accumulatedFocusDuration == 25 * 60)
    }

    @Test("Pausing while paused, or resuming while running, is rejected")
    func invalidPauseAndResume() async throws {
        await #expect(throws: PomodoroError.noActiveCycle) { try await fixture.makePause()() }
        _ = try await fixture.makeStart()(task: fixture.task)
        await #expect(throws: PomodoroError.notPaused) { try await fixture.makeResume()() }
        _ = try await fixture.makePause()()
        await #expect(throws: PomodoroError.notRunning) { try await fixture.makePause()() }
    }

    @Test("Changing the clock while paused never consumes the frozen time", arguments: [
        -2.0 * 60 * 60, 2.0 * 60 * 60
    ])
    func clockChangeWhilePausedKeepsRemaining(offset: TimeInterval) async throws {
        _ = try await fixture.makeStart()(task: fixture.task)
        fixture.clock.advance(by: 12 * 60)
        _ = try await fixture.makePause()()
        fixture.clock.advance(by: offset)

        let restored = try await fixture.makeReconcile()(observing: false)
        let resumed = try await fixture.makeResume()()

        #expect(restored.remaining(at: fixture.clock.date) == 13 * 60)
        #expect(resumed.session?.expectedEndAt == fixture.clock.date.addingTimeInterval(13 * 60))
        #expect(fixture.repository.sessions.count == 1)
    }

    @Test("Resuming and restoring keep one pending notification per future boundary event")
    func resumeAndRestoreKeepNotificationsUnique() async throws {
        _ = try await fixture.makeStart()(task: fixture.task)
        let cycleIdentifiers = Set(fixture.notifications.pendingIdentifiers)
        fixture.clock.advance(by: 12 * 60)
        _ = try await fixture.makePause()()
        fixture.clock.advance(by: 30 * 60)
        _ = try await fixture.makeResume()()
        _ = try await fixture.makeReconcile()(observing: false)
        fixture.clock.advance(by: 20 * 60)
        _ = try await fixture.makeReconcile()(observing: false)
        _ = try await fixture.makeReconcile()(observing: false)

        let pending = fixture.notifications.pending
        let identifiers = Set(pending.map(\.identifier))
        #expect(identifiers.count == pending.count)
        #expect(identifiers.isSubset(of: cycleIdentifiers))
        #expect(pending.count == 12)
        #expect(pending.allSatisfy { $0.fireDate > fixture.clock.date })
        #expect(pending.first?.event == .focusCompleted)
        #expect(pending.first?.fireDate == fixture.clock.date.addingTimeInterval(23 * 60))
    }

    @Test("Pausing after an unseen boundary first closes it, then pauses the new segment")
    func pauseAfterBoundaryReconcilesFirst() async throws {
        _ = try await fixture.makeStart()(task: fixture.task)
        fixture.clock.advance(by: 27 * 60)

        let state = try await fixture.makePause()()

        #expect(state.phase == .shortBreak)
        #expect(state.session?.remainingDuration == TimeInterval(3 * 60))
        #expect(fixture.repository.sessions.first?.status == .completed)
    }
}
