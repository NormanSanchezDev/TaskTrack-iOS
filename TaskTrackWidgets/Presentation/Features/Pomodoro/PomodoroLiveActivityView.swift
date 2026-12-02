//
//  PomodoroLiveActivityView.swift
//  TaskTrackWidgets
//
//  Created by Norman Sánchez on 01/12/26.
//

import Domain
import SwiftUI
import WidgetKit

/// Lock Screen presentation of the Live Activity.
struct PomodoroLiveActivityView: View {
    let snapshot: PomodoroSnapshot
    /// `true` once the segment's end has passed without the app updating the activity.
    let isStale: Bool

    @Environment(\.ttThemeApp) private var theme

    var body: some View {
        Group {
            if isStale {
                PomodoroStaleLabel()
            } else {
                running
            }
        }
        .padding(theme.spacing.lg)
        .widgetURL(PomodoroDeepLink.url)
    }

    private var running: some View {
        VStack(alignment: .leading, spacing: theme.spacing.sm) {
            HStack(alignment: .firstTextBaseline) {
                Label(snapshot.phase.title, systemImage: snapshot.phase.systemImage)
                    .font(theme.typography.headline)
                    .foregroundStyle(theme.colors.textPrimary)
                Spacer()
                PomodoroTimerText(snapshot: snapshot)
                    .font(theme.typography.title)
                    .foregroundStyle(theme.colors.textPrimary)
                    .multilineTextAlignment(.trailing)
            }
            if let title = snapshot.taskTitle {
                Text(title)
                    .font(theme.typography.subheadline)
                    .foregroundStyle(theme.colors.textSecondary)
                    .lineLimit(1)
            }
            PomodoroSegmentProgress(snapshot: snapshot)
            HStack(spacing: theme.spacing.xs) {
                PomodoroCycleLabel(snapshot: snapshot)
                if snapshot.isPaused {
                    Text("Paused")
                }
            }
            .font(theme.typography.caption)
            .foregroundStyle(theme.colors.textSecondary)
        }
    }
}
