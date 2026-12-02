//
//  ProjectRow.swift
//  TaskTrack
//
//  Created by Norman Sánchez on 01/12/26.
//

import Domain
import Shared
import SwiftUI

/// One project: emoji on a tinted badge, name and task count.
struct ProjectRow: View {
    let summary: ProjectSummary

    @Environment(\.ttThemeApp) private var theme

    var body: some View {
        HStack(spacing: theme.spacing.md) {
            Text(summary.project.emoji)
                .font(theme.typography.title2)
                .frame(width: theme.spacing.xxxl, height: theme.spacing.xxxl)
                .background(Color(hex: summary.project.colorHex).opacity(0.2), in: theme.shapes.medium)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: theme.spacing.xxs) {
                Text(summary.project.name)
                    .font(theme.typography.bodyEmphasized)
                    .foregroundStyle(theme.colors.textPrimary)
                Text(taskCountText)
                    .font(theme.typography.footnote)
                    .foregroundStyle(theme.colors.textSecondary)
            }
        }
        .padding(.vertical, theme.spacing.xs)
        .accessibilityElement(children: .combine)
    }

    private var taskCountText: String {
        summary.taskCount == 1 ? "1 task" : "\(summary.taskCount) tasks"
    }
}

#Preview {
    List {
        ProjectRow(summary: ProjectSummary(project: Project(name: "Personal", emoji: "🏠"), taskCount: 3))
    }
    .ttThemed()
}
