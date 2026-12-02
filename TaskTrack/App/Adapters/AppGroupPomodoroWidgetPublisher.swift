//
//  AppGroupPomodoroWidgetPublisher.swift
//  TaskTrack
//
//  Created by Norman Sánchez on 01/12/26.
//

import Domain
import Foundation
import WidgetKit

struct AppGroupPomodoroWidgetPublisher: PomodoroWidgetPublishing {
    /// - Throws: `CocoaError.featureUnsupported` when the App Group isn't available, or the encoding error.
    func publish(_ snapshot: PomodoroSnapshot?) async throws {
        guard let store = PomodoroWidgetStore() else { throw CocoaError(.featureUnsupported) }
        try store.save(snapshot)
        WidgetCenter.shared.reloadAllTimelines()
    }
}
