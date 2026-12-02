//
//  PomodoroWidgetView.swift
//  TaskTrackWidgets
//
//  Created by Norman Sánchez on 01/12/26.
//

import Domain
import SwiftUI
import WidgetKit

struct PomodoroWidgetView: View {
    let entry: PomodoroWidgetEntry

    @Environment(\.ttThemeApp) private var theme
    @Environment(\.widgetFamily) private var family

    var body: some View {
        content
            .widgetURL(PomodoroDeepLink.url)
            .containerBackground(for: .widget) {
                theme.colors.background
            }
    }

    @ViewBuilder
    private var content: some View {
        if let snapshot = entry.snapshot {
            switch family {
            case .accessoryCircular: circular(snapshot)
            case .accessoryRectangular: rectangular(snapshot)
            case .systemMedium: medium(snapshot)
            default: small(snapshot)
            }
        } else {
            idle
        }
    }

    private func small(_ snapshot: PomodoroSnapshot) -> some View {
        VStack(alignment: .leading, spacing: theme.spacing.xs) {
            phaseLabel(snapshot)
            PomodoroTimerText(snapshot: snapshot)
                .font(theme.typography.title)
                .foregroundStyle(theme.colors.textPrimary)
            taskTitle(snapshot)
            Spacer(minLength: 0)
            cycleStatus(snapshot)
            PomodoroSegmentProgress(snapshot: snapshot)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }

    private func medium(_ snapshot: PomodoroSnapshot) -> some View {
        HStack(alignment: .top, spacing: theme.spacing.lg) {
            VStack(alignment: .leading, spacing: theme.spacing.xs) {
                phaseLabel(snapshot)
                PomodoroTimerText(snapshot: snapshot)
                    .font(theme.typography.largeTitle)
                    .foregroundStyle(theme.colors.textPrimary)
                Spacer(minLength: 0)
                cycleStatus(snapshot)
            }
            VStack(alignment: .leading, spacing: theme.spacing.xs) {
                taskTitle(snapshot)
                if let projectTitle = snapshot.projectTitle {
                    Text(projectTitle)
                        .font(theme.typography.caption)
                        .foregroundStyle(theme.colors.textSecondary)
                        .lineLimit(1)
                }
                Spacer(minLength: 0)
                PomodoroSegmentProgress(snapshot: snapshot)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }

    private func rectangular(_ snapshot: PomodoroSnapshot) -> some View {
        VStack(alignment: .leading) {
            Label(snapshot.phase.title, systemImage: snapshot.phase.systemImage)
                .font(theme.typography.headline)
            PomodoroTimerText(snapshot: snapshot)
                .font(theme.typography.body)
            if let title = snapshot.taskTitle {
                Text(title)
                    .font(theme.typography.caption)
                    .lineLimit(1)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    private func circular(_ snapshot: PomodoroSnapshot) -> some View {
        ZStack {
            AccessoryWidgetBackground()
            PomodoroSegmentProgress(snapshot: snapshot)
                .progressViewStyle(.circular)
            Image(systemName: snapshot.phase.systemImage)
                .font(theme.typography.headline)
                .accessibilityLabel(snapshot.phase.title)
        }
    }

    private var idle: some View {
        VStack(alignment: .leading, spacing: theme.spacing.xs) {
            Image(systemName: "timer")
                .font(theme.typography.headline)
                .foregroundStyle(theme.colors.textSecondary)
                .accessibilityHidden(true)
            if family != .accessoryCircular {
                Text("No active Pomodoro")
                    .font(theme.typography.headline)
                    .foregroundStyle(theme.colors.textPrimary)
                Text("Start a focus session in TaskTrack.")
                    .font(theme.typography.caption)
                    .foregroundStyle(theme.colors.textSecondary)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    private func phaseLabel(_ snapshot: PomodoroSnapshot) -> some View {
        Label(snapshot.phase.title, systemImage: snapshot.phase.systemImage)
            .font(theme.typography.caption)
            .foregroundStyle(theme.colors.textSecondary)
    }

    @ViewBuilder
    private func taskTitle(_ snapshot: PomodoroSnapshot) -> some View {
        if let title = snapshot.taskTitle {
            Text(title)
                .font(theme.typography.footnote)
                .foregroundStyle(theme.colors.textPrimary)
                .lineLimit(2)
        }
    }

    private func cycleStatus(_ snapshot: PomodoroSnapshot) -> some View {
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

private extension PomodoroSnapshot {
    static let preview = PomodoroSnapshot(
        cycleID: UUID(),
        taskID: UUID(),
        projectID: UUID(),
        segmentIndex: 2,
        expectedEndAt: .now.addingTimeInterval(14 * 60),
        pausedRemaining: nil,
        taskTitle: "Write the release notes",
        projectTitle: "TaskTrack"
    )
}

#Preview(as: .systemSmall) {
    PomodoroWidget()
} timeline: {
    PomodoroWidgetEntry(date: .now, snapshot: .preview)
    PomodoroWidgetEntry(date: .now, snapshot: nil)
}

#Preview(as: .systemMedium) {
    PomodoroWidget()
} timeline: {
    PomodoroWidgetEntry(date: .now, snapshot: .preview)
}

#Preview(as: .accessoryRectangular) {
    PomodoroWidget()
} timeline: {
    PomodoroWidgetEntry(date: .now, snapshot: .preview)
}
