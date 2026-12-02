//
//  PomodoroTimelineProvider.swift
//  TaskTrackWidgets
//
//  Created by Norman Sánchez on 01/12/26.
//

import Domain
import Foundation
import WidgetKit

/// Builds one entry for now and one for every boundary left in the stored cycle, so the widget
/// moves through the phases on its own. The app reloads the timeline whenever the cycle changes.
nonisolated struct PomodoroTimelineProvider: TimelineProvider {
    private let engine = PomodoroEngine()

    func placeholder(in context: Context) -> PomodoroWidgetEntry {
        PomodoroWidgetEntry(date: .now, snapshot: nil)
    }

    func getSnapshot(in context: Context, completion: @escaping (PomodoroWidgetEntry) -> Void) {
        completion(timeline(at: .now).entries[0])
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<PomodoroWidgetEntry>) -> Void) {
        completion(timeline(at: .now))
    }

    private func timeline(at now: Date) -> Timeline<PomodoroWidgetEntry> {
        guard let stored = PomodoroWidgetStore()?.snapshot(), let current = engine.projected(stored, at: now) else {
            return Timeline(entries: [PomodoroWidgetEntry(date: now, snapshot: nil)], policy: .never)
        }
        let upcoming = engine.boundaries(of: current).map { boundary in
            PomodoroWidgetEntry(date: boundary, snapshot: engine.projected(current, at: boundary))
        }
        return Timeline(entries: [PomodoroWidgetEntry(date: now, snapshot: current)] + upcoming, policy: .never)
    }
}
