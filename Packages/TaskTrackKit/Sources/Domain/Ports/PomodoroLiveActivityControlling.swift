//
//  PomodoroLiveActivityControlling.swift
//  TaskTrackKit
//
//  Created by Norman Sánchez on 01/12/26.
//

import Foundation

public protocol PomodoroLiveActivityControlling {
    /// Starts the Live Activity of the snapshot's cycle, or updates the one already showing it.
    func show(_ snapshot: PomodoroSnapshot) async throws
    func end() async throws
}
