//
//  SaveTaskUseCase.swift
//  TaskTrackKit
//
//  Created by Norman Sánchez on 01/12/26.
//

import Foundation

public protocol SaveTaskUseCase {
    /// Trims the task title and saves the task.
    ///
    /// - Parameter task: The task to insert, or to update when its identifier already exists.
    /// - Throws: ``DomainError/emptyName`` if the trimmed title is empty,
    ///   ``DomainError/projectNotFound`` if the task's project doesn't exist,
    ///   or ``DomainError/milestoneNotInProject`` if its milestone isn't one of that project's.
    func callAsFunction(_ task: TaskItem) async throws
}
