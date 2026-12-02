//
//  FetchFocusStatisticsUseCaseTests.swift
//  TaskTrackKit
//
//  Created by Norman Sánchez on 01/12/26.
//

import Domain
import Foundation
import Testing
import TestSupport

@Suite("Fetch focus statistics use case", .tags(.domain, .useCase, .pomodoro))
struct FetchFocusStatisticsUseCaseTests {
    private let fixture = PomodoroFixture()

    @Test("A full cycle counts four sessions and exactly 100 minutes, without breaks")
    func fullCycleCountsOnlyFocus() async throws {
        _ = try await fixture.makeStart()(task: fixture.task)
        fixture.clock.advance(by: 135 * 60)
        _ = try await fixture.makeReconcile()(observing: false)

        let statistics = try await fixture.makeFetchStatistics()(in: nil)

        #expect(statistics.completedSessions == 4)
        #expect(statistics.completedFocusDuration == 100 * 60)
        #expect(statistics.scheduledFocusDuration == 100 * 60)
        #expect(statistics.interruptedFocusDuration == 0)
    }

    @Test("Interrupted focus is reported apart and paused time is excluded")
    func interruptedFocusIsSeparate() async throws {
        _ = try await fixture.makeStart()(task: fixture.task)
        fixture.clock.advance(by: 25 * 60)
        _ = try await fixture.makeReconcile()(observing: true)
        fixture.clock.advance(by: 5 * 60)
        _ = try await fixture.makeReconcile()(observing: true)
        fixture.clock.advance(by: 7 * 60)
        _ = try await fixture.makePause()()
        fixture.clock.advance(by: 20 * 60)
        _ = try await fixture.makeStop()()

        let statistics = try await fixture.makeFetchStatistics()(in: nil)

        #expect(statistics.completedSessions == 1)
        #expect(statistics.completedFocusDuration == 25 * 60)
        #expect(statistics.scheduledFocusDuration == 0)
        #expect(statistics.interruptedFocusDuration == 7 * 60)
    }

    @Test("A cycle with a pause still records exactly 100 focus minutes and breaks add nothing")
    func pausedCycleCountsExactly100Minutes() async throws {
        _ = try await fixture.makeStart()(task: fixture.task)
        fixture.clock.advance(by: 10 * 60)
        _ = try await fixture.makePause()()
        fixture.clock.advance(by: 15 * 60)
        _ = try await fixture.makeResume()()
        fixture.clock.advance(by: 15 * 60)
        _ = try await fixture.makeReconcile()(observing: true)
        fixture.clock.advance(by: 110 * 60)
        _ = try await fixture.makeReconcile()(observing: false)

        let statistics = try await fixture.makeFetchStatistics()(in: nil)

        let focus = fixture.repository.sessions.filter(\.phase.isFocus)
        let breaks = fixture.repository.sessions.filter { !$0.phase.isFocus }
        #expect(statistics.completedSessions == 4)
        #expect(statistics.completedFocusDuration == 100 * 60)
        #expect(statistics.scheduledFocusDuration == 75 * 60)
        #expect(statistics.interruptedFocusDuration == 0)
        #expect(focus.map(\.accumulatedFocusDuration) == Array(repeating: 25 * 60, count: 4))
        #expect(breaks.count == 4)
        #expect(breaks.allSatisfy { $0.status == .completed && $0.accumulatedFocusDuration == 0 })
    }

    @Test("An interrupted second cycle leaves the first cycle's 100 minutes unchanged")
    func interruptedSecondCycleKeepsFirstCycleMinutes() async throws {
        _ = try await fixture.makeStart()(task: fixture.task)
        fixture.clock.advance(by: 135 * 60)
        _ = try await fixture.makeReconcile()(observing: false)
        _ = try await fixture.makeStart()(task: fixture.task)
        fixture.clock.advance(by: 10 * 60)
        _ = try await fixture.makeStop()()

        let statistics = try await fixture.makeFetchStatistics()(in: nil)

        #expect(statistics.completedSessions == 4)
        #expect(statistics.completedFocusDuration == 100 * 60)
        #expect(statistics.interruptedFocusDuration == 10 * 60)
        #expect(fixture.repository.sessions.count == 9)
    }

    @Test("Only sessions that started inside the interval count")
    func intervalFiltersSessions() async throws {
        _ = try await fixture.makeStart()(task: fixture.task)
        fixture.clock.advance(by: 135 * 60)
        _ = try await fixture.makeReconcile()(observing: false)
        let firstHour = DateInterval(start: Date(timeIntervalSinceReferenceDate: 0), duration: 60 * 60)

        let statistics = try await fixture.makeFetchStatistics()(in: firstHour)

        #expect(statistics.completedSessions == 2)
        #expect(statistics.completedFocusDuration == 50 * 60)
    }
}
