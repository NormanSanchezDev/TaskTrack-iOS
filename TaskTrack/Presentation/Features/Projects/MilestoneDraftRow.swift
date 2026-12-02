import Domain
import SwiftUI

struct MilestoneDraftRow: View {
    @Environment(\.ttThemeApp) private var theme

    let milestone: Milestone

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.xxs) {
            Text(milestone.name)
                .font(theme.typography.bodyEmphasized)
                .foregroundStyle(theme.colors.textPrimary)
            if let details = milestone.details {
                Text(details)
                    .font(theme.typography.subheadline)
                    .foregroundStyle(theme.colors.textSecondary)
                    .lineLimit(2)
            }
            if let dueDate = milestone.dueDate {
                Label {
                    Text(dueDate, style: .date)
                } icon: {
                    Image(systemName: "calendar")
                }
                .font(theme.typography.caption)
                .foregroundStyle(theme.colors.textSecondary)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    List {
        MilestoneDraftRow(milestone: Milestone(projectID: UUID(), name: "Beta", details: "Public beta", dueDate: .now))
    }
    .ttThemed()
}
