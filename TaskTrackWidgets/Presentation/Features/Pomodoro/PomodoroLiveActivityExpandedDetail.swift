//
//  PomodoroLiveActivityExpandedDetail.swift
//  TaskTrackWidgets
//
//  Created by Norman Sánchez on 01/12/26.
//

import Domain
import SwiftUI

/// Bottom region of the expanded Dynamic Island: task, segment progress and focus session.
struct PomodoroLiveActivityExpandedDetail: View {
    let snapshot: PomodoroSnapshot

    @Environment(\.ttThemeApp) private var theme

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.xs) {
            if let title = snapshot.taskTitle {
                Text(title)
                    .font(theme.typography.subheadline)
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
        }
    }
}
