//
//  DeleteTaskUseCase.swift
//  TaskTrackKit
//
//  Created by Norman Sánchez on 01/12/26.
//

import Foundation

public protocol DeleteTaskUseCase {
    /// Deletes the task. Does nothing when no task has that identifier.
    func callAsFunction(id: UUID) async throws
}
