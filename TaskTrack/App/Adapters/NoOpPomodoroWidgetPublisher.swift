//
//  NoOpPomodoroWidgetPublisher.swift
//  TaskTrack
//
//  Created by Norman Sánchez on 01/12/26.
//

import Domain
import Foundation

/// Default for tests and previews, where no widget is refreshed.
struct NoOpPomodoroWidgetPublisher: PomodoroWidgetPublishing {
    func publish(_ snapshot: PomodoroSnapshot?) async throws {}
}
