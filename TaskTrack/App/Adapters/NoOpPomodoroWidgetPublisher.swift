//
//  NoOpPomodoroWidgetPublisher.swift
//  TaskTrack
//
//  Created by Norman Sánchez on 01/12/26.
//

import Domain
import Foundation

/// Stands in for the WidgetKit publisher until the widget extension exists.
struct NoOpPomodoroWidgetPublisher: PomodoroWidgetPublishing {
    func publish(_ snapshot: PomodoroSnapshot?) async throws {}
}
