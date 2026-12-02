//
//  PomodoroLiveActivityWidget.swift
//  TaskTrackWidgets
//
//  Created by Norman Sánchez on 01/12/26.
//

import ActivityKit
import Domain
import SwiftUI
import WidgetKit

struct PomodoroLiveActivityWidget: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: PomodoroActivityAttributes.self) { context in
            PomodoroLiveActivityView(snapshot: context.state, isStale: context.isStale)
                .ttThemed()
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Label(context.state.phase.title, systemImage: context.state.phase.systemImage)
                        .ttThemed()
                }
                DynamicIslandExpandedRegion(.trailing) {
                    trailingTime(context)
                        .ttThemed()
                }
                DynamicIslandExpandedRegion(.bottom) {
                    expandedBottom(context)
                        .ttThemed()
                }
            } compactLeading: {
                Image(systemName: context.state.phase.systemImage)
                    .accessibilityLabel(context.state.phase.title)
            } compactTrailing: {
                trailingTime(context)
                    .frame(maxWidth: .infinity)
            } minimal: {
                Image(systemName: context.state.phase.systemImage)
                    .accessibilityLabel(context.state.phase.title)
            }
            .widgetURL(PomodoroDeepLink.url)
        }
    }

    @ViewBuilder
    private func trailingTime(_ context: ActivityViewContext<PomodoroActivityAttributes>) -> some View {
        if context.isStale {
            Image(systemName: "checkmark.circle")
                .accessibilityLabel("Phase finished — open TaskTrack")
        } else {
            PomodoroTimerText(snapshot: context.state)
                .multilineTextAlignment(.trailing)
        }
    }

    @ViewBuilder
    private func expandedBottom(_ context: ActivityViewContext<PomodoroActivityAttributes>) -> some View {
        if context.isStale {
            PomodoroStaleLabel()
        } else {
            PomodoroLiveActivityExpandedDetail(snapshot: context.state)
        }
    }
}

private extension PomodoroActivityAttributes {
    static let preview = PomodoroActivityAttributes(cycleID: UUID())
}

private extension PomodoroSnapshot {
    static let running = PomodoroSnapshot(
        cycleID: UUID(),
        taskID: UUID(),
        projectID: UUID(),
        segmentIndex: 0,
        expectedEndAt: .now.addingTimeInterval(18 * 60),
        pausedRemaining: nil,
        taskTitle: "Write the release notes",
        projectTitle: "TaskTrack"
    )

    static let paused = PomodoroSnapshot(
        cycleID: UUID(),
        taskID: UUID(),
        projectID: UUID(),
        segmentIndex: 1,
        expectedEndAt: nil,
        pausedRemaining: 3 * 60,
        taskTitle: "Write the release notes",
        projectTitle: "TaskTrack"
    )
}

#Preview("Lock Screen", as: .content, using: PomodoroActivityAttributes.preview) {
    PomodoroLiveActivityWidget()
} contentStates: {
    PomodoroSnapshot.running
    PomodoroSnapshot.paused
}

#Preview("Expanded", as: .dynamicIsland(.expanded), using: PomodoroActivityAttributes.preview) {
    PomodoroLiveActivityWidget()
} contentStates: {
    PomodoroSnapshot.running
}

#Preview("Compact", as: .dynamicIsland(.compact), using: PomodoroActivityAttributes.preview) {
    PomodoroLiveActivityWidget()
} contentStates: {
    PomodoroSnapshot.running
}
