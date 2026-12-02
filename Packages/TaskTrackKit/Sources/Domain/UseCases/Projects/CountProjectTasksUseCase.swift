//
//  CountProjectTasksUseCase.swift
//  TaskTrackKit
//
//  Created by Norman Sánchez on 01/12/26.
//

import Foundation

public protocol CountProjectTasksUseCase {
    /// - Parameter projectID: The identifier of the project.
    /// - Returns: The number of tasks that belong to the project.
    func callAsFunction(projectID: UUID) async throws -> Int
}
