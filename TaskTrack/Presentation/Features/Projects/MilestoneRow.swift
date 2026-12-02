import Domain
import Shared
import SwiftUI

/// One milestone with its status, task progress and focused time. The status menu changes it in place.
struct MilestoneRow: View {
    @Environment(\.ttThemeApp) private var theme

    let statistics: MilestoneStatistics
    let tint: Color
    let changeStatus: (MilestoneStatus) -> Void

    private var milestone: Milestone { statistics.milestone }

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.xs) {
            HStack(alignment: .firstTextBaseline, spacing: theme.spacing.sm) {
                Text(milestone.name)
                    .font(theme.typography.bodyEmphasized)
                    .foregroundStyle(theme.colors.textPrimary)
                    .strikethrough(milestone.status == .canceled)
                Spacer(minLength: theme.spacing.sm)
                statusMenu
            }
            if let details = milestone.details {
                Text(details)
                    .font(theme.typography.subheadline)
                    .foregroundStyle(theme.colors.textSecondary)
                    .lineLimit(2)
            }
            ProgressView(value: statistics.progress)
                .tint(tint)
                .accessibilityHidden(true)
            Text(summary)
                .font(theme.typography.footnote)
                .foregroundStyle(theme.colors.textSecondary)
        }
        .padding(.vertical, theme.spacing.xs)
        .accessibilityElement(children: .combine)
    }

    private var statusMenu: some View {
        Menu {
            Picker(LocalizedStringKey("project_detail_milestone_status"), selection: statusBinding) {
                ForEach(MilestoneStatus.allCases) { status in
                    Label(LocalizedStringKey(status.title), systemImage: status.systemImage).tag(status)
                }
            }
        } label: {
            Label(LocalizedStringKey(milestone.status.title), systemImage: milestone.status.systemImage)
                .font(theme.typography.caption)
                .foregroundStyle(theme.colors.textSecondary)
        }
        .accessibilityLabel(Text(LocalizedStringKey("project_detail_milestone_status")))
        .accessibilityValue(Text(LocalizedStringKey(milestone.status.title)))
    }

    private var statusBinding: Binding<MilestoneStatus> {
        Binding(get: { milestone.status }, set: { changeStatus($0) })
    }

    private var summary: String {
        var parts = [
            String(localized: "milestone_row_tasks \(statistics.completedTasks) \(statistics.totalTasks)"),
            statistics.progress.formatted(.percent.precision(.fractionLength(0)))
        ]
        if statistics.focusedDuration > 0 {
            parts.append(String(localized: "task_row_focus \(statistics.focusedDuration.hoursAndMinutesText)"))
        }
        if let dueDate = milestone.dueDate {
            parts.append(dueDate.formatted(date: .abbreviated, time: .omitted))
        }
        return parts.joined(separator: " · ")
    }
}

#Preview {
    List {
        MilestoneRow(
            statistics: MilestoneStatistics(
                milestone: Milestone(projectID: UUID(), name: "Beta", details: "Public beta", status: .inProgress, dueDate: .now),
                totalTasks: 5,
                completedTasks: 3,
                focusedDuration: 125 * 60
            ),
            tint: Color(hex: ProjectColor.all[0]),
            changeStatus: { _ in }
        )
    }
    .ttThemed()
}
