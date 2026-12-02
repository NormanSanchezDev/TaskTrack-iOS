//
//  DeleteProjectUseCase.swift
//  TaskTrackKit
//
//  Created by Norman Sánchez on 01/12/26.
//

import Foundation

public protocol DeleteProjectUseCase {
    /// Deletes the project with the given identifier, together with its tasks.
    ///
    /// - Parameter id: The identifier of the project to delete.
    /// - Throws: ``DomainError/projectNotFound`` if no project has that identifier,
    ///   or ``DomainError/cannotDeleteDefaultProject`` if it's the Inbox.
    func callAsFunction(id: UUID) async throws
}
