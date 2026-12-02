//
//  StopPomodoroUseCaseTests.swift
//  TaskTrackKit
//
//  Created by Norman Sánchez on 01/12/26.
//

import Domain
import Foundation
import Testing
import TestSupport

@Suite("Stop Pomodoro use case", .tags(.domain, .useCase, .pomodoro))
struct StopPomodoroUseCaseTests {
    private let fixture = PomodoroFixture()

    @Test("Stopping mid-focus saves an interrupted session and clears every port")
    func stopMidFocusIsInterrupted() async throws {
        _ = try await fixture.makeStart()(task: fixture.task)
        fixture.clock.advance(by: 10 * 60)

        let state = try await fixture.makeStop()()

        let stored = try #require(fixture.repository.sessions.first)
        #expect(state == .idle)
        #expect(stored.status == .interrupted)
        #expect(stored.accumulatedFocusDuration == 10 * 60)
        #expect(fixture.notifications.pending.isEmpty)
        #expect(fixture.liveActivity.current == nil)
        #expect(fixture.liveActivity.endCount == 1)
        #expect(fixture.widget.published.last == .some(nil))
    }

    @Test("Stopping a paused focus counts only the time before the pause")
    func stopWhilePausedKeepsFocusedTime() async throws {
        _ = try await fixture.makeStart()(task: fixture.task)
        fixture.clock.advance(by: 4 * 60)
        _ = try await fixture.makePause()()
        fixture.clock.advance(by: 60 * 60)

        _ = try await fixture.makeStop()()

        let stored = try #require(fixture.repository.sessions.first)
        #expect(stored.status == .interrupted)
        #expect(stored.accumulatedFocusDuration == 4 * 60)
    }

    @Test("Stopping during a break saves it as canceled")
    func stopDuringBreakIsCanceled() async throws {
        _ = try await fixture.makeStart()(task: fixture.task)
        fixture.clock.advance(by: 26 * 60)

        _ = try await fixture.makeStop()()

        let breakSession = try #require(fixture.repository.sessions.first { $0.segmentIndex == 1 })
        #expect(breakSession.status == .canceled)
        #expect(fixture.repository.sessions.first { $0.segmentIndex == 0 }?.status == .completed)
        #expect(try await fixture.repository.fetchActive() == nil)
    }

    @Test("Stopping with no active cycle throws noActiveCycle")
    func stopWhenIdleThrows() async {
        await #expect(throws: PomodoroError.noActiveCycle) {
            try await fixture.makeStop()()
        }
    }
}
