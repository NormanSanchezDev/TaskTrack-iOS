//
//  PomodoroTaskSection.swift
//  TaskTrack
//
//  Created by Norman Sánchez on 01/12/26.
//

import Domain
import Foundation

struct PomodoroTaskSection: Identifiable, Equatable {
    let project: Project
    let tasks: [TaskItem]

    var id: UUID { project.id }
}
