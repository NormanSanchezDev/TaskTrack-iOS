//
//  TaskRow.swift
//  TaskTrack
//
//  Created by Norman Sánchez on 01/12/26.
//

import Domain
import Shared
import SwiftUI

/// One task: status icon tinted with the project color, title, due date and status.
struct TaskRow: View {
    let task: TaskItem
    let project: Project?

    @Environment(\.ttThemeApp) private var theme

    var body: some View {
        HStack(spacing: theme.spacing.md) {
            Image(systemName: task.status.systemImage)
                .font(theme.typography.headline)
                .foregroundStyle(statusColor)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: theme.spacing.xxs) {
                Text(task.title)
                    .font(theme.typography.bodyEmphasized)
                    .foregroundStyle(theme.colors.textPrimary)
                Text(subtitle)
                    .font(theme.typography.footnote)
                    .foregroundStyle(theme.colors.textSecondary)
            }

            Spacer(minLength: theme.spacing.sm)

            Text(task.status.title)
                .font(theme.typography.caption)
                .foregroundStyle(theme.colors.textSecondary)
        }
        .padding(.vertical, theme.spacing.xs)
        .accessibilityElement(children: .combine)
    }

    private var statusColor: Color {
        project.map { Color(hex: $0.colorHex) } ?? theme.colors.primary
    }

    private var subtitle: String {
        let date = task.dueDate.formatted(.dateTime.day().month(.abbreviated).hour().minute())
        guard let project else { return date }
        return "\(date) · \(project.emoji) \(project.name)"
    }
}

#Preview {
    List {
        TaskRow(task: TaskItem(title: "Design review", status: .review, projectID: UUID()), project: Project(name: "Inbox"))
    }
    .ttThemed()
}
