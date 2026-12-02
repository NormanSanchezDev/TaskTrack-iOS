//
//  PomodoroViewModelTests.swift
//  TaskTrackTests
//
//  Created by Norman Sánchez on 01/12/26.
//

import Foundation
import Testing
@testable import TaskTrack

@MainActor
struct PomodoroViewModelTests {
    private let clock = FakeClock()

    private func makeViewModel() -> PomodoroViewModel {
        let clock = clock
        return PomodoroViewModel(now: { clock.date })
    }

    @Test func startsInFocusWithFullDuration() {
        let viewModel = makeViewModel()
        #expect(viewModel.phase == .focus)
        #expect(viewModel.remaining == PomodoroPhase.focus.duration)
        #expect(viewModel.progress == 0)
        #expect(!viewModel.isRunning)
    }

    @Test func remainingFollowsTheClock() {
        let viewModel = makeViewModel()
        viewModel.start()
        clock.advance(by: 60)
        viewModel.tick()
        #expect(viewModel.remaining == PomodoroPhase.focus.duration - 60)
    }

    @Test func pauseFreezesRemainingTime() {
        let viewModel = makeViewModel()
        viewModel.start()
        clock.advance(by: 30)
        viewModel.pause()
        clock.advance(by: 300)
        viewModel.tick()
        #expect(!viewModel.isRunning)
        #expect(viewModel.remaining == PomodoroPhase.focus.duration - 30)
    }

    @Test func finishingFocusStartsShortBreak() {
        let viewModel = makeViewModel()
        viewModel.start()
        clock.advance(by: PomodoroPhase.focus.duration)
        viewModel.tick()
        #expect(viewModel.phase == .shortBreak)
        #expect(viewModel.completedFocusSessions == 1)
        #expect(!viewModel.isRunning)
    }

    @Test func fourthFocusSessionStartsLongBreak() {
        let viewModel = makeViewModel()
        for _ in 0..<3 {
            viewModel.skip()
            viewModel.skip()
        }
        viewModel.skip()
        #expect(viewModel.completedFocusSessions == 4)
        #expect(viewModel.phase == .longBreak)
        #expect(viewModel.sessionInCycle == 0)
    }

    @Test func resetRestoresPhaseDuration() {
        let viewModel = makeViewModel()
        viewModel.start()
        clock.advance(by: 90)
        viewModel.tick()
        viewModel.reset()
        #expect(viewModel.remaining == PomodoroPhase.focus.duration)
        #expect(!viewModel.isRunning)
    }
}

/**
 * Manually advanced clock so timer tests don't wait in real time.
 */
private final class FakeClock {
    private(set) var date = Date(timeIntervalSinceReferenceDate: 0)

    func advance(by interval: TimeInterval) {
        date = date.addingTimeInterval(interval)
    }
}
