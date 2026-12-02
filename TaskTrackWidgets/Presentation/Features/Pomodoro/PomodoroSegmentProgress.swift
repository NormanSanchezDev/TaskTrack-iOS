//
//  PomodoroSegmentProgress.swift
//  TaskTrackWidgets
//
//  Created by Norman Sánchez on 01/12/26.
//

import Domain
import SwiftUI

/// Elapsed part of the current segment. Advances on its own while running and stays still while paused.
struct PomodoroSegmentProgress: View {
    let snapshot: PomodoroSnapshot

    @Environment(\.ttThemeApp) private var theme

    var body: some View {
        progress
            .tint(theme.colors.primary)
            .accessibilityHidden(true)
    }

    @ViewBuilder
    private var progress: some View {
        if let end = snapshot.expectedEndAt {
            ProgressView(timerInterval: end.addingTimeInterval(-snapshot.phase.duration)...end, countsDown: false) {
                EmptyView()
            } currentValueLabel: {
                EmptyView()
            }
        } else {
            ProgressView(value: snapshot.progress(at: .now))
        }
    }
}
