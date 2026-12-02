//
//  NoOpPomodoroLiveActivityController.swift
//  TaskTrack
//
//  Created by Norman Sánchez on 01/12/26.
//

import Domain
import Foundation

/// Default for tests and previews, where no Live Activity is shown.
struct NoOpPomodoroLiveActivityController: PomodoroLiveActivityControlling {
    func show(_ snapshot: PomodoroSnapshot) async throws {}

    func end() async throws {}
}
