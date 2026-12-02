//
//  DefaultSaveTaskUseCase.swift
//  TaskTrackKit
//
//  Created by Norman Sánchez on 01/12/26.
//

import Foundation

public struct DefaultSaveTaskUseCase: SaveTaskUseCase {
    private let taskRepository: any TaskRepository
    private let projectRepository: any ProjectRepository
    private let milestoneRepository: any MilestoneRepository

    public init(
        taskRepository: any TaskRepository,
        projectRepository: any ProjectRepository,
        milestoneRepository: any MilestoneRepository
    ) {
        self.taskRepository = taskRepository
        self.projectRepository = projectRepository
        self.milestoneRepository = milestoneRepository
    }

    public func callAsFunction(_ task: TaskItem) async throws {
        var task = task
        task.title = task.title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !task.title.isEmpty else { throw DomainError.emptyName }
        guard try await projectRepository.fetch(id: task.projectID) != nil else {
            throw DomainError.projectNotFound
        }
        if let milestoneID = task.milestoneID {
            let milestones = try await milestoneRepository.fetchAll(projectID: task.projectID)
            guard milestones.contains(where: { $0.id == milestoneID }) else {
                throw DomainError.milestoneNotInProject
            }
        }
        try await taskRepository.save(task)
    }
}
