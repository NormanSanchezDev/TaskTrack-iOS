//
//  PomodoroWidgetEntry.swift
//  TaskTrackWidgets
//
//  Created by Norman Sánchez on 01/12/26.
//

import Domain
import Foundation
import WidgetKit

nonisolated struct PomodoroWidgetEntry: TimelineEntry {
    let date: Date
    /// `nil` when no cycle is active at `date`.
    let snapshot: PomodoroSnapshot?
}
