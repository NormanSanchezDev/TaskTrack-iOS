//
//  PomodoroSideEffectsTests.swift
//  TaskTrackKit
//
//  Created by Norman Sánchez on 02/12/26.
//

import Domain
import Foundation
import Testing
import TestSupport

@Suite("Pomodoro side effects", .tags(.domain, .useCase, .pomodoro))
struct PomodoroSideEffectsTests {
    @Test("An unavailable Live Activity or denied notifications never block the cycle", arguments: [
        (true, FakePomodoroLiveActivityController.Mode.unsupported),
        (true, .failing),
        (false, .supported)
    ])
    func degradedPortsKeepTheCycle(
        notificationsAuthorized: Bool,
        liveActivityMode: FakePomodoroLiveActivityController.Mode
    ) async throws {
        let fixture = PomodoroFixture(
            notificationsAuthorized: notificationsAuthorized,
            liveActivityMode: liveActivityMode
        )

        #expect(try await fixture.makeStart()(task: fixture.task).state.isRunning)
        fixture.clock.advance(by: 12 * 60)
        #expect(try await fixture.makePause()().isPaused)
        fixture.clock.advance(by: 5 * 60)
        #expect(try await fixture.makeResume()().isRunning)
        fixture.clock.advance(by: 18 * 60)
        let secondFocus = try await fixture.makeReconcile()(observing: false)
        fixture.clock.advance(by: 3 * 60)
        let stopped = try await fixture.makeStop()()

        let sessions = fixture.repository.sessions.sorted { $0.segmentIndex < $1.segmentIndex }
        #expect(secondFocus.phase == .focus)
        #expect(secondFocus.focusSessionNumber == 2)
        #expect(stopped == .idle)
        #expect(sessions.map(\.status) == [.completed, .completed, .interrupted])
        #expect(sessions.map(\.accumulatedFocusDuration) == [25 * 60, 0, 3 * 60])
        #expect(fixture.widget.published.last == .some(nil))
    }

    @Test("Denied notifications schedule nothing through start, resume and boundaries")
    func deniedNotificationsScheduleNothing() async throws {
        let fixture = PomodoroFixture(notificationsAuthorized: false)

        _ = try await fixture.makeStart()(task: fixture.task)
        fixture.clock.advance(by: 5 * 60)
        _ = try await fixture.makePause()()
        _ = try await fixture.makeResume()()
        fixture.clock.advance(by: 21 * 60)
        let onBreak = try await fixture.makeReconcile()(observing: false)

        #expect(onBreak.phase == .shortBreak)
        #expect(fixture.notifications.scheduledIdentifiers.isEmpty)
        #expect(fixture.notifications.pending.isEmpty)
        #expect(fixture.repository.sessions.count == 2)
    }

    @Test("Unsupported Live Activities still keep the widget in step with every transition")
    func unsupportedLiveActivityKeepsWidget() async throws {
        let fixture = PomodoroFixture(liveActivityMode: .unsupported)

        _ = try await fixture.makeStart()(task: fixture.task)
        fixture.clock.advance(by: 26 * 60)
        _ = try await fixture.makeReconcile()(observing: false)

        #expect(fixture.liveActivity.shown.isEmpty)
        #expect(fixture.widget.latest?.phase == .shortBreak)
        #expect(fixture.widget.latest?.expectedEndAt == Date(timeIntervalSinceReferenceDate: 30 * 60))
    }
}
