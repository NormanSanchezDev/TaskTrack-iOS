import Domain
import Shared
import SwiftUI

struct ProjectDetailHeader: View {
    @Environment(\.ttThemeApp) private var theme

    let project: Project

    var body: some View {
        Section {
            HStack(alignment: .top, spacing: theme.spacing.md) {
                Text(project.emoji)
                    .font(theme.typography.largeTitle)
                    .padding(theme.spacing.sm)
                    .background(theme.colors.surfaceElevated, in: theme.shapes.medium)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: theme.spacing.xs) {
                    HStack(spacing: theme.spacing.sm) {
                        Circle()
                            .fill(Color(hex: project.colorHex))
                            .frame(width: theme.spacing.md, height: theme.spacing.md)
                            .accessibilityHidden(true)
                        Text(project.name)
                            .font(theme.typography.title2)
                            .foregroundStyle(theme.colors.textPrimary)
                    }
                    if !project.details.isEmpty {
                        Text(project.details)
                            .font(theme.typography.body)
                            .foregroundStyle(theme.colors.textSecondary)
                    }
                }
            }
            .padding(.vertical, theme.spacing.xs)
            .accessibilityElement(children: .combine)
        }
    }
}

#Preview {
    List {
        ProjectDetailHeader(project: Project(name: "Work", details: "Ship the watch app before the holidays."))
    }
    .ttThemed()
}
