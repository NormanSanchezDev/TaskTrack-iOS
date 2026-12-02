//
//  FetchTasksUseCase.swift
//  TaskTrackKit
//
//  Created by Norman Sánchez on 01/12/26.
//

import Foundation

public protocol FetchTasksUseCase {
    /// - Parameter projectID: The project to filter by, or `nil` for every task.
    /// - Returns: The matching tasks, earliest due date first.
    func callAsFunction(projectID: UUID?) async throws -> [TaskItem]
}

public extension FetchTasksUseCase {
    /// - Returns: Every task, earliest due date first.
    func callAsFunction() async throws -> [TaskItem] {
        try await callAsFunction(projectID: nil)
    }
}
