//
//  FetchTaskUseCase.swift
//  TaskTrackKit
//
//  Created by Norman Sánchez on 01/12/26.
//

import Foundation

public protocol FetchTaskUseCase {
    /// - Parameter id: The identifier of the task.
    /// - Returns: The task, or `nil` if none matches.
    func callAsFunction(id: UUID) async throws -> TaskItem?
}
