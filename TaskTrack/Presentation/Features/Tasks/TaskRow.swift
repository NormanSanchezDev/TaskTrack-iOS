//
//  TaskRow.swift
//  TaskTrack
//
//  Created by Norman Sánchez on 01/12/26.
//

import Domain
import Shared
import SwiftUI

/// One task: status icon tinted with the project color, title, due date, focused time when given, and status.
struct TaskRow: View {
    let task: TaskItem
    let project: Project?
    var focusDuration: TimeInterval?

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
        let parts = [date, project.map { "\($0.emoji) \($0.name)" }, focusText].compactMap(\.self)
        return parts.joined(separator: " · ")
    }

    private var focusText: String? {
        guard let focusDuration, focusDuration > 0 else { return nil }
        return String(localized: "task_row_focus \(focusDuration.hoursAndMinutesText)")
    }
}

#Preview {
    List {
        TaskRow(task: TaskItem(title: "Design review", status: .review, projectID: UUID()), project: Project(name: "Inbox"))
    }
    .ttThemed()
}
