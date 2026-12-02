//
//  PomodoroEngineTests.swift
//  TaskTrackKit
//
//  Created by Norman Sánchez on 01/12/26.
//

import Domain
import Foundation
import Testing
import TestSupport

@Suite("Pomodoro engine", .tags(.domain, .pomodoro))
struct PomodoroEngineTests {
    private let engine = PomodoroEngine()
    private let start = Date(timeIntervalSinceReferenceDate: 0)
    private let taskID = UUID()
    private let projectID = UUID()

    private func minutes(_ value: Double) -> TimeInterval { value * 60 }

    private func date(afterMinutes value: Double) -> Date {
        start.addingTimeInterval(minutes(value))
    }

    private func started() throws -> PomodoroState {
        try engine.start(from: .idle, taskID: taskID, projectID: projectID, at: start).state
    }

    @Test("Starting from idle opens the first 25-minute focus session")
    func startOpensFirstFocus() throws {
        let transition = try engine.start(from: .idle, taskID: taskID, projectID: projectID, at: start)

        let session = try #require(transition.state.session)
        #expect(transition.state.isRunning)
        #expect(transition.changes == [session])
        #expect(session.phase == .focus)
        #expect(session.focusSessionNumber == 1)
        #expect(session.startedAt == start)
        #expect(session.expectedEndAt == date(afterMinutes: 25))
        #expect(session.remaining(at: date(afterMinutes: 10)) == minutes(15))
        #expect(transition.events.isEmpty)
    }

    @Test("Phase durations follow the cycle: 25 focus, 5 short break, 20 long break")
    func phaseDurations() {
        #expect(PomodoroPhase.focus.duration == minutes(25))
        #expect(PomodoroPhase.shortBreak.duration == minutes(5))
        #expect(PomodoroPhase.longBreak.duration == minutes(20))
        #expect(PomodoroCycle.phases.count == 8)
        #expect(PomodoroCycle.focusDuration == minutes(100))
    }

    @Test("Completing a focus session records 25 minutes and opens a short break")
    func completingFocusOpensShortBreak() throws {
        let transition = engine.reconcile(try started(), at: date(afterMinutes: 25), observing: false)

        let completed = try #require(transition.changes.first)
        let breakSession = try #require(transition.state.session)
        #expect(completed.status == .completed)
        #expect(completed.accumulatedFocusDuration == minutes(25))
        #expect(completed.completedAt == date(afterMinutes: 25))
        #expect(breakSession.phase == .shortBreak)
        #expect(breakSession.expectedEndAt == date(afterMinutes: 30))
        #expect(transition.events == [.focusCompleted, .shortBreakStarted])
    }

    @Test("A finished short break opens the next focus session")
    func shortBreakOpensNextFocus() throws {
        let onBreak = engine.reconcile(try started(), at: date(afterMinutes: 25), observing: false).state
        let transition = engine.reconcile(onBreak, at: date(afterMinutes: 30), observing: false)

        let focus = try #require(transition.state.session)
        #expect(focus.phase == .focus)
        #expect(focus.focusSessionNumber == 2)
        #expect(transition.events == [.shortBreakCompleted, .nextFocusStarted])
    }

    @Test("The fourth focus session opens a 20-minute long break")
    func fourthFocusOpensLongBreak() throws {
        let transition = engine.reconcile(try started(), at: date(afterMinutes: 115), observing: false)

        let longBreak = try #require(transition.state.session)
        #expect(longBreak.phase == .longBreak)
        #expect(longBreak.focusSessionNumber == 4)
        #expect(longBreak.expectedEndAt == date(afterMinutes: 135))
        #expect(transition.events.suffix(2) == [.fourthFocusCompleted, .longBreakStarted])
    }

    @Test("A full cycle ends idle with distinct fourth-focus and cycle-completed events")
    func fullCycleEndsIdle() throws {
        let transition = engine.reconcile(try started(), at: date(afterMinutes: 135), observing: false)

        #expect(transition.state == .idle)
        #expect(transition.changes.count == 8)
        #expect(transition.changes.allSatisfy { $0.status == .completed })
        #expect(transition.events.count == 16)
        #expect(transition.events.contains(.fourthFocusCompleted))
        #expect(transition.events.suffix(2) == [.longBreakCompleted, .cycleCompleted])
        let focus = transition.changes.map(\.accumulatedFocusDuration).reduce(0, +)
        #expect(focus == minutes(100))
    }

    @Test("Pausing at 12 minutes resumes with 13 left and the pause never counts as focus")
    func pauseAndResumeExcludePausedTime() throws {
        let paused = try engine.pause(try started(), at: date(afterMinutes: 12)).state
        let pausedSession = try #require(paused.session)
        #expect(paused.isPaused)
        #expect(pausedSession.remainingDuration == minutes(13))
        #expect(pausedSession.accumulatedFocusDuration == minutes(12))
        #expect(paused.remaining(at: date(afterMinutes: 40)) == minutes(13))

        let resumed = try engine.resume(paused, at: date(afterMinutes: 42)).state
        let resumedSession = try #require(resumed.session)
        #expect(resumedSession.expectedEndAt == date(afterMinutes: 55))
        #expect(resumedSession.focusedDuration(at: date(afterMinutes: 43)) == minutes(13))

        let finished = engine.reconcile(resumed, at: date(afterMinutes: 55), observing: false)
        let completed = try #require(finished.changes.first)
        #expect(completed.accumulatedFocusDuration == minutes(25))
        #expect(completed.completedAt == date(afterMinutes: 55))
    }

    @Test("Stopping a focus session with focused work records it as interrupted")
    func stopAfterFocusIsInterrupted() throws {
        let transition = try engine.stop(try started(), at: date(afterMinutes: 10))

        let stopped = try #require(transition.changes.first)
        #expect(transition.state == .idle)
        #expect(stopped.status == .interrupted)
        #expect(stopped.accumulatedFocusDuration == minutes(10))
        #expect(stopped.completedAt == date(afterMinutes: 10))
    }

    @Test("Stopping before any focused work or during a break records a cancellation")
    func stopWithoutFocusIsCanceled() throws {
        let immediate = try #require(try engine.stop(try started(), at: start).changes.first)
        let onBreak = engine.reconcile(try started(), at: date(afterMinutes: 27), observing: false).state
        let duringBreak = try #require(try engine.stop(onBreak, at: date(afterMinutes: 28)).changes.first)

        #expect(immediate.status == .canceled)
        #expect(duringBreak.status == .canceled)
        #expect(duringBreak.accumulatedFocusDuration == 0)
    }

    @Test("Invalid transitions are rejected")
    func invalidTransitionsAreRejected() throws {
        let running = try started()
        let paused = try engine.pause(running, at: date(afterMinutes: 1)).state

        #expect(throws: PomodoroError.cycleAlreadyActive) {
            try engine.start(from: running, taskID: taskID, projectID: projectID, at: start)
        }
        #expect(throws: PomodoroError.noActiveCycle) { try engine.pause(.idle, at: start) }
        #expect(throws: PomodoroError.noActiveCycle) { try engine.resume(.idle, at: start) }
        #expect(throws: PomodoroError.noActiveCycle) { try engine.stop(.idle, at: start) }
        #expect(throws: PomodoroError.notRunning) { try engine.pause(paused, at: start) }
        #expect(throws: PomodoroError.notPaused) { try engine.resume(running, at: start) }
    }

    @Test("One reconciliation closes every boundary that has passed")
    func reconcileClosesMultipleBoundaries() throws {
        let transition = engine.reconcile(try started(), at: date(afterMinutes: 62), observing: false)

        let current = try #require(transition.state.session)
        #expect(current.segmentIndex == 4)
        #expect(current.focusSessionNumber == 3)
        #expect(current.startedAt == date(afterMinutes: 60))
        #expect(current.remaining(at: date(afterMinutes: 62)) == minutes(23))
        #expect(transition.changes.map(\.segmentIndex) == [0, 1, 2, 3, 4])
        #expect(transition.events.count == 8)
    }

    @Test("Reconciling the result again changes nothing")
    func reconcileIsIdempotent() throws {
        let now = date(afterMinutes: 62)
        let first = engine.reconcile(try started(), at: now, observing: false)
        let second = engine.reconcile(first.state, at: now, observing: false)

        #expect(second.isEmpty)
        #expect(second.state == first.state)
    }

    @Test("A boundary counts as observed only when the app was in the foreground right at it")
    func verificationFollowsObservation() throws {
        let observed = engine.reconcile(try started(), at: date(afterMinutes: 25).addingTimeInterval(2), observing: true)
        let late = engine.reconcile(try started(), at: date(afterMinutes: 26), observing: true)
        let background = engine.reconcile(try started(), at: date(afterMinutes: 25), observing: false)

        #expect(observed.changes.first?.verification == .observed)
        #expect(late.changes.first?.verification == .scheduled)
        #expect(background.changes.first?.verification == .scheduled)
    }

    @Test("A clock moved backwards never adds time or closes boundaries")
    func clockMovedBackwards() throws {
        let running = try started()
        let earlier = start.addingTimeInterval(-minutes(10))

        #expect(running.remaining(at: earlier) == minutes(25))
        #expect(engine.reconcile(running, at: earlier, observing: false).isEmpty)
        let stopped = try #require(try engine.stop(running, at: earlier).changes.first)
        #expect(stopped.status == .canceled)
    }

    @Test("A clock moved far forwards completes the cycle without duplicating records")
    func clockMovedForwards() throws {
        let transition = engine.reconcile(try started(), at: date(afterMinutes: 600), observing: false)

        #expect(transition.state == .idle)
        #expect(Set(transition.changes.map(\.segmentIndex)).count == 8)
        #expect(transition.changes.count == 8)
    }

    @Test("Upcoming notifications cover the 16 boundary events in order with stable identifiers")
    func upcomingNotificationsCoverTheCycle() throws {
        let requests = engine.upcomingNotifications(for: try started(), at: start)

        #expect(requests.count == 16)
        #expect(Set(requests.map(\.identifier)).count == 16)
        #expect(requests.first?.event == .focusCompleted)
        #expect(requests.first?.fireDate == date(afterMinutes: 25))
        #expect(requests[1].fireDate == date(afterMinutes: 25).addingTimeInterval(1))
        #expect(requests.last?.event == .cycleCompleted)
        #expect(requests.map(\.fireDate) == requests.map(\.fireDate).sorted())
    }

    @Test("Notifications skip past boundaries and are empty while paused")
    func upcomingNotificationsAfterChanges() throws {
        let onBreak = engine.reconcile(try started(), at: date(afterMinutes: 26), observing: false).state
        let paused = try engine.pause(try started(), at: date(afterMinutes: 1)).state

        #expect(engine.upcomingNotifications(for: onBreak, at: date(afterMinutes: 26)).count == 14)
        #expect(engine.upcomingNotifications(for: paused, at: date(afterMinutes: 1)).isEmpty)
        #expect(engine.upcomingNotifications(for: .idle, at: start).isEmpty)
    }

    @Test("A boundary closed in the foreground keeps its second notification pending")
    func pendingNotificationsKeepCrossedBoundary() throws {
        let boundary = date(afterMinutes: 25)
        let transition = engine.reconcile(try started(), at: boundary, observing: true)

        let requests = engine.pendingNotifications(after: transition, at: boundary)

        #expect(requests.first?.event == .shortBreakStarted)
        #expect(requests.first?.fireDate == boundary.addingTimeInterval(1))
        #expect(requests.count == 15)
    }

    @Test("Finishing the long break in the foreground keeps the cycle-completed notification")
    func pendingNotificationsKeepCycleCompleted() throws {
        let onLongBreak = engine.reconcile(try started(), at: date(afterMinutes: 116), observing: false).state
        let transition = engine.reconcile(onLongBreak, at: date(afterMinutes: 135), observing: true)

        let requests = engine.pendingNotifications(after: transition, at: date(afterMinutes: 135))

        #expect(transition.state == .idle)
        #expect(requests.map(\.event) == [.cycleCompleted])
    }

    @Test("A stopped cycle keeps no pending notifications")
    func pendingNotificationsAfterStop() throws {
        let boundary = date(afterMinutes: 25)
        let reconciled = engine.reconcile(try started(), at: boundary, observing: true)
        let stopped = reconciled.followed(by: try engine.stop(reconciled.state, at: boundary))

        #expect(engine.pendingNotifications(after: stopped, at: boundary).isEmpty)
    }

    @Test("A snapshot projects forward to later segments and ends with the cycle")
    func snapshotProjection() throws {
        let snapshot = try #require(PomodoroSnapshot(state: try started(), taskTitle: "Report"))

        let onBreak = try #require(engine.projected(snapshot, at: date(afterMinutes: 26)))
        #expect(onBreak.phase == .shortBreak)
        #expect(onBreak.expectedEndAt == date(afterMinutes: 30))
        #expect(onBreak.taskTitle == "Report")
        #expect(engine.projected(snapshot, at: date(afterMinutes: 135)) == nil)
        #expect(engine.boundaries(of: snapshot).count == 8)
        #expect(engine.boundaries(of: snapshot).last == date(afterMinutes: 135))
    }

    @Test("The snapshot round-trips through JSON")
    func snapshotIsCodable() throws {
        let paused = try engine.pause(try started(), at: date(afterMinutes: 5)).state
        let snapshot = try #require(PomodoroSnapshot(state: paused, taskTitle: "Report", projectTitle: "Work"))

        let decoded = try JSONDecoder().decode(PomodoroSnapshot.self, from: JSONEncoder().encode(snapshot))

        #expect(decoded == snapshot)
        #expect(decoded.isPaused)
        #expect(decoded.remaining(at: date(afterMinutes: 50)) == minutes(20))
    }
}
