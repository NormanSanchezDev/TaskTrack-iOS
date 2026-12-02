//
//  SampleData.swift
//  TaskTrackKit
//
//  Created by Norman Sánchez on 01/12/26.
//

import Domain
import Foundation
import SwiftData

/// Sample projects and tasks for SwiftUI previews and UI tests.
public enum SampleData {
    /// Inserts an Inbox, a Personal project with one milestone and three tasks, then saves.
    ///
    /// Call it only on an in-memory container: it never checks for existing data.
    public static func seed(into container: ModelContainer) {
        let context = container.mainContext
        let inbox = ProjectEntity(
            id: UUID(),
            name: Project.inboxName,
            colorHex: ProjectColor.all[0],
            emoji: ProjectEmoji.all[0],
            isDefault: true,
            createdAt: .now
        )
        let personal = ProjectEntity(
            id: UUID(),
            name: "Personal",
            details: "Errands and plans for home.",
            colorHex: ProjectColor.all[2],
            emoji: ProjectEmoji.all[2],
            isDefault: false,
            createdAt: .now
        )
        context.insert(inbox)
        context.insert(personal)
        let weekly = MilestoneEntity(id: UUID(), project: personal)
        weekly.name = "Weekly errands"
        weekly.createdAt = .now
        context.insert(weekly)

        let samples: [(String, TaskStatus, Int, ProjectEntity, MilestoneEntity?)] = [
            ("Design review", .review, 1, inbox, nil),
            ("Buy groceries", .todo, 0, personal, weekly),
            ("Ship watch app", .inProgress, 3, inbox, nil)
        ]
        for (title, status, days, project, milestone) in samples {
            let task = TaskEntity(
                id: UUID(),
                title: title,
                statusRaw: status.rawValue,
                dueDate: Calendar.current.date(byAdding: .day, value: days, to: .now) ?? .now,
                assignee: Assignee.defaultName,
                createdAt: .now,
                project: project
            )
            task.milestone = milestone
            context.insert(task)
        }
        try? context.save()
    }
}
