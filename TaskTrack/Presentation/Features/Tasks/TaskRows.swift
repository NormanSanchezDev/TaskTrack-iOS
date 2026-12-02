//
//  TaskRows.swift
//  TaskTrack
//
//  Created by Norman Sánchez on 01/12/26.
//

import Domain
import SwiftUI

/// Task rows that open the task form, with swipe-to-delete.
/// Shared by the task list and the project detail.
struct TaskRows: View {
    let tasks: [TaskItem]
    let project: (TaskItem) -> Project?
    let onDelete: (TaskItem) -> Void

    var body: some View {
        ForEach(tasks) { task in
            NavigationLink(value: AppRoute.taskForm(taskID: task.id, projectID: nil)) {
                TaskRow(task: task, project: project(task))
            }
            .swipeActions {
                Button("Delete", systemImage: "trash", role: .destructive) {
                    onDelete(task)
                }
            }
        }
    }
}
