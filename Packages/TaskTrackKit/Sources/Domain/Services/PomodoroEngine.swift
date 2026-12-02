//
//  PomodoroEngine.swift
//  TaskTrackKit
//
//  Created by Norman Sánchez on 01/12/26.
//

import Foundation

/// Pure state machine of a Pomodoro cycle. Every result derives from persisted timestamps and `now`.
///
/// ``pause(_:at:)``, ``resume(_:at:)`` and ``stop(_:at:)`` expect a state already passed through
/// ``reconcile(_:at:observing:)`` for the same `now`.
nonisolated public struct PomodoroEngine: Sendable {
    /// Longest delay between a boundary and its reconciliation for the boundary to count as observed.
    public static let observationTolerance: TimeInterval = 5

    public init() {}

    public func start(
        from state: PomodoroState,
        taskID: UUID,
        projectID: UUID,
        at now: Date
    ) throws -> PomodoroTransition {
        guard case .idle = state else { throw PomodoroError.cycleAlreadyActive }
        let session = makeSession(
            cycleID: UUID(),
            taskID: taskID,
            projectID: projectID,
            segmentIndex: 0,
            startingAt: now
        )
        return PomodoroTransition(changes: [session], state: .running(session))
    }

    public func pause(_ state: PomodoroState, at now: Date) throws -> PomodoroTransition {
        guard case .running(var session) = state else { throw rejection(for: state, expecting: .notRunning) }
        guard session.remaining(at: now) > 0 else { throw PomodoroError.notRunning }
        session.accumulatedFocusDuration = session.focusedDuration(at: now)
        session.remainingDuration = session.remaining(at: now)
        session.expectedEndAt = nil
        session.status = .paused
        return PomodoroTransition(changes: [session], state: .paused(session))
    }

    public func resume(_ state: PomodoroState, at now: Date) throws -> PomodoroTransition {
        guard case .paused(var session) = state else { throw rejection(for: state, expecting: .notPaused) }
        session.expectedEndAt = now.addingTimeInterval(session.remainingDuration)
        session.status = .active
        return PomodoroTransition(changes: [session], state: .running(session))
    }

    /// Ends the cycle. A focus session with at least one second of focused work becomes
    /// `interrupted`; breaks and untouched focus sessions become `canceled`.
    public func stop(_ state: PomodoroState, at now: Date) throws -> PomodoroTransition {
        guard var session = state.session else { throw PomodoroError.noActiveCycle }
        let focused = session.focusedDuration(at: now)
        session.remainingDuration = session.remaining(at: now)
        session.accumulatedFocusDuration = focused
        session.completedAt = now
        session.status = focused >= 1 ? .interrupted : .canceled
        return PomodoroTransition(changes: [session], state: .idle)
    }

    /// Closes every boundary that `now` has passed and opens the segment that follows each one.
    /// Calling it again with the resulting state and the same `now` changes nothing.
    ///
    /// - Parameter observing: `true` when the app is in the foreground. Only boundaries closed
    ///   within ``observationTolerance`` are then marked ``PomodoroVerification/observed``.
    public func reconcile(_ state: PomodoroState, at now: Date, observing: Bool) -> PomodoroTransition {
        var transition = PomodoroTransition(state: state)
        guard case .running(var session) = state else { return transition }
        while let end = session.expectedEndAt, now >= end {
            session = complete(session, at: end, verification: verification(for: end, at: now, observing: observing))
            transition.record(session)
            transition.append(PomodoroCycle.boundaryEvents(endingSegmentAt: session.segmentIndex))
            guard session.segmentIndex < PomodoroCycle.lastSegmentIndex else {
                transition.move(to: .idle)
                return transition
            }
            session = makeSession(
                cycleID: session.cycleID,
                taskID: session.taskID,
                projectID: session.projectID,
                segmentIndex: session.segmentIndex + 1,
                startingAt: end
            )
            transition.record(session)
        }
        transition.move(to: .running(session))
        return transition
    }

    /// Notifications for every boundary left in the cycle after `now`. Empty unless running.
    public func upcomingNotifications(for state: PomodoroState, at now: Date) -> [PomodoroNotificationRequest] {
        guard case .running(let session) = state, var end = session.expectedEndAt else { return [] }
        var requests: [PomodoroNotificationRequest] = []
        for segmentIndex in session.segmentIndex..<PomodoroCycle.segmentCount {
            if segmentIndex > session.segmentIndex {
                end.addTimeInterval(PomodoroCycle.phase(at: segmentIndex).duration)
            }
            requests += boundaryNotifications(cycleID: session.cycleID, endingSegmentAt: segmentIndex, end: end, after: now)
        }
        return requests
    }

    /// The upcoming notifications plus those of the boundaries `transition` just closed that are
    /// still due after `now`, so a boundary reached in the foreground keeps its second notification.
    /// A stopped cycle keeps none.
    public func pendingNotifications(after transition: PomodoroTransition, at now: Date) -> [PomodoroNotificationRequest] {
        let wasStopped = transition.changes.contains { $0.status == .interrupted || $0.status == .canceled }
        guard !wasStopped else { return [] }
        let crossed = transition.changes.flatMap { session -> [PomodoroNotificationRequest] in
            guard session.status == .completed, let end = session.completedAt else { return [] }
            return boundaryNotifications(cycleID: session.cycleID, endingSegmentAt: session.segmentIndex, end: end, after: now)
        }
        return crossed + upcomingNotifications(for: transition.state, at: now)
    }

    private func boundaryNotifications(
        cycleID: UUID,
        endingSegmentAt segmentIndex: Int,
        end: Date,
        after now: Date
    ) -> [PomodoroNotificationRequest] {
        PomodoroCycle.boundaryEvents(endingSegmentAt: segmentIndex).enumerated().compactMap { offset, event in
            let fireDate = end.addingTimeInterval(TimeInterval(offset))
            guard fireDate > now else { return nil }
            return PomodoroNotificationRequest(cycleID: cycleID, segmentIndex: segmentIndex, event: event, fireDate: fireDate)
        }
    }

    /// The snapshot as it will be at `date` if nobody pauses or stops the cycle.
    ///
    /// - Returns: `nil` when the cycle has finished by `date`.
    public func projected(_ snapshot: PomodoroSnapshot, at date: Date) -> PomodoroSnapshot? {
        guard var end = snapshot.expectedEndAt else { return snapshot }
        var projected = snapshot
        while date >= end {
            guard projected.segmentIndex < PomodoroCycle.lastSegmentIndex else { return nil }
            projected.segmentIndex += 1
            end.addTimeInterval(projected.phase.duration)
            projected.expectedEndAt = end
        }
        return projected
    }

    /// End dates of the current and every following segment of a running snapshot.
    public func boundaries(of snapshot: PomodoroSnapshot) -> [Date] {
        guard var end = snapshot.expectedEndAt else { return [] }
        var dates = [end]
        for segmentIndex in (snapshot.segmentIndex + 1)..<PomodoroCycle.segmentCount {
            end.addTimeInterval(PomodoroCycle.phase(at: segmentIndex).duration)
            dates.append(end)
        }
        return dates
    }

    private func makeSession(
        cycleID: UUID,
        taskID: UUID,
        projectID: UUID,
        segmentIndex: Int,
        startingAt start: Date
    ) -> PomodoroSession {
        let duration = PomodoroCycle.phase(at: segmentIndex).duration
        return PomodoroSession(
            cycleID: cycleID,
            taskID: taskID,
            projectID: projectID,
            segmentIndex: segmentIndex,
            startedAt: start,
            expectedEndAt: start.addingTimeInterval(duration),
            remainingDuration: duration,
            status: .active
        )
    }

    private func complete(
        _ session: PomodoroSession,
        at end: Date,
        verification: PomodoroVerification
    ) -> PomodoroSession {
        var completed = session
        completed.status = .completed
        completed.completedAt = end
        completed.remainingDuration = 0
        completed.accumulatedFocusDuration = session.phase.isFocus ? session.phase.duration : 0
        completed.verification = verification
        return completed
    }

    private func verification(for end: Date, at now: Date, observing: Bool) -> PomodoroVerification {
        observing && now.timeIntervalSince(end) <= Self.observationTolerance ? .observed : .scheduled
    }

    private func rejection(for state: PomodoroState, expecting error: PomodoroError) -> PomodoroError {
        state == .idle ? .noActiveCycle : error
    }
}
