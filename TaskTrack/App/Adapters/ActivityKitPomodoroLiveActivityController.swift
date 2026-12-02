//
//  ActivityKitPomodoroLiveActivityController.swift
//  TaskTrack
//
//  Created by Norman Sánchez on 01/12/26.
//

import ActivityKit
import Domain
import Foundation

/// Does nothing when Live Activities are turned off. Activities left by a previous launch are reused
/// for the same cycle and ended for any other one, so only one Pomodoro activity is ever shown.
struct ActivityKitPomodoroLiveActivityController: PomodoroLiveActivityControlling {
    func show(_ snapshot: PomodoroSnapshot) async throws {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }
        try await Self.present(snapshot)
    }

    func end() async throws {
        await Self.endActivities(except: nil)
    }

    @concurrent
    private static func present(_ snapshot: PomodoroSnapshot) async throws {
        let content = ActivityContent(state: snapshot, staleDate: snapshot.expectedEndAt)
        if let current = await endActivities(except: snapshot.cycleID) {
            await current.update(content)
        } else {
            _ = try Activity.request(
                attributes: PomodoroActivityAttributes(cycleID: snapshot.cycleID),
                content: content
            )
        }
    }

    /// - Returns: The activity kept for `cycleID`, if one is still showing.
    @concurrent
    @discardableResult
    private static func endActivities(except cycleID: UUID?) async -> Activity<PomodoroActivityAttributes>? {
        var kept: Activity<PomodoroActivityAttributes>?
        for activity in Activity<PomodoroActivityAttributes>.activities where isShowing(activity) {
            if kept == nil, activity.attributes.cycleID == cycleID {
                kept = activity
            } else {
                await activity.end(nil, dismissalPolicy: .immediate)
            }
        }
        return kept
    }

    nonisolated private static func isShowing(_ activity: Activity<PomodoroActivityAttributes>) -> Bool {
        activity.activityState == .active || activity.activityState == .stale
    }
}
