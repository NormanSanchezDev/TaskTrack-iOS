//
//  NoOpPomodoroLiveActivityController.swift
//  TaskTrack
//
//  Created by Norman Sánchez on 01/12/26.
//

import Domain
import Foundation

/// Stands in for the ActivityKit controller until the widget extension exists.
struct NoOpPomodoroLiveActivityController: PomodoroLiveActivityControlling {
    func show(_ snapshot: PomodoroSnapshot) async throws {}

    func end() async throws {}
}
