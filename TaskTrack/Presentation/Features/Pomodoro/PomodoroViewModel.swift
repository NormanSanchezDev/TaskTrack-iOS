//
//  PomodoroViewModel.swift
//  TaskTrack
//
//  Created by Norman Sánchez on 01/12/26.
//

import Foundation

/// Pomodoro timer state.
/// Remaining time is measured against an end date, so it stays right
/// even when the app is suspended between ticks.
@Observable
final class PomodoroViewModel {
    private(set) var phase: PomodoroPhase = .focus
    private(set) var remaining: TimeInterval = PomodoroPhase.focus.duration
    private(set) var isRunning = false
    private(set) var completedFocusSessions = 0

    /// Elapsed fraction of the current phase, from `0` to `1`.
    var progress: Double {
        1 - remaining / phase.duration
    }

    var sessionInCycle: Int {
        completedFocusSessions % PomodoroPhase.sessionsBeforeLongBreak
    }

    private let now: () -> Date
    private var endDate: Date?
    private var ticker: Task<Void, Never>?

    /// - Parameter now: The clock used to measure time. Tests pass a fake clock.
    init(now: @escaping () -> Date = Date.init) {
        self.now = now
    }

    /// Starts or resumes the countdown of the current phase.
    func start() {
        guard !isRunning else { return }
        endDate = now().addingTimeInterval(remaining)
        isRunning = true
        startTicking()
    }

    /// Stops the countdown and keeps the remaining time.
    func pause() {
        guard isRunning else { return }
        tick()
        stopTicking()
    }

    /// Stops the countdown and restores the full duration of the current phase.
    func reset() {
        stopTicking()
        remaining = phase.duration
    }

    /// Ends the current phase now and moves to the next one.
    ///
    /// If the timer was running, the next phase starts right away.
    func skip() {
        let wasRunning = isRunning
        stopTicking()
        advance()
        if wasRunning { start() }
    }

    /// Recomputes the remaining time and moves to the next phase when it reaches zero.
    func tick() {
        guard isRunning, let endDate else { return }
        remaining = max(0, endDate.timeIntervalSince(now()))
        if remaining == 0 {
            stopTicking()
            advance()
        }
    }

    private func advance() {
        if phase == .focus {
            completedFocusSessions += 1
            phase = sessionInCycle == 0 ? .longBreak : .shortBreak
        } else {
            phase = .focus
        }
        remaining = phase.duration
    }

    private func startTicking() {
        ticker?.cancel()
        ticker = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(1))
                guard let self, !Task.isCancelled else { return }
                self.tick()
            }
        }
    }

    private func stopTicking() {
        ticker?.cancel()
        ticker = nil
        endDate = nil
        isRunning = false
    }
}
