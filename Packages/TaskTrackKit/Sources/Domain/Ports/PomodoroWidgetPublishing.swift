//
//  PomodoroWidgetPublishing.swift
//  TaskTrackKit
//
//  Created by Norman Sánchez on 01/12/26.
//

import Foundation

public protocol PomodoroWidgetPublishing {
    /// - Parameter snapshot: The cycle to show, or `nil` when no cycle is active.
    func publish(_ snapshot: PomodoroSnapshot?) async throws
}
