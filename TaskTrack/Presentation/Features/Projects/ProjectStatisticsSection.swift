import Domain
import Shared
import SwiftUI

struct ProjectStatisticsSection: View {
    @Environment(\.ttThemeApp) private var theme

    let statistics: ProjectStatistics
    let tint: Color

    var body: some View {
        Section(LocalizedStringKey("project_detail_title_progress")) {
            LabeledContent(LocalizedStringKey("project_detail_focus_total")) {
                Text(statistics.focusedDuration.hoursAndMinutesText)
            }
            LabeledContent(LocalizedStringKey("project_detail_pomodoros_completed")) {
                Text(statistics.completedPomodoros, format: .number)
            }
            progressRow(
                title: "project_detail_tasks_progress \(statistics.completedTasks) \(statistics.totalTasks)",
                value: statistics.taskProgress
            )
            progressRow(
                title: "project_detail_milestones_progress \(statistics.completedMilestones) \(statistics.totalMilestones)",
                value: statistics.milestoneProgress
            )
        }
        .font(theme.typography.body)
    }

    private func progressRow(title: LocalizedStringKey, value: Double) -> some View {
        ProgressView(value: value) {
            HStack {
                Text(title)
                Spacer(minLength: theme.spacing.sm)
                Text(value, format: .percent.precision(.fractionLength(0)))
                    .font(theme.typography.monospacedNumber)
                    .foregroundStyle(theme.colors.textSecondary)
            }
        }
        .tint(tint)
        .padding(.vertical, theme.spacing.xxs)
    }
}

#Preview {
    List {
        ProjectStatisticsSection(
            statistics: ProjectStatistics(
                focusedDuration: 150 * 60,
                completedPomodoros: 6,
                totalTasks: 10,
                completedTasks: 4,
                milestones: [],
                focusedDurationByTask: [:]
            ),
            tint: Color(hex: ProjectColor.all[0])
        )
    }
    .ttThemed()
}
