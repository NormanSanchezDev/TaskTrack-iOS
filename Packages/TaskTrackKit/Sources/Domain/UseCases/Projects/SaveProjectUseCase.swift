//
//  SaveProjectUseCase.swift
//  TaskTrackKit
//
//  Created by Norman Sánchez on 01/12/26.
//

import Foundation

public protocol SaveProjectUseCase {
    /// Trims and validates the project, stamps `updatedAt` and saves it, leaving its milestones unchanged.
    ///
    /// - Parameter project: The project to insert, or to update when its identifier already exists.
    /// - Throws: ``DomainError/emptyName`` or ``DomainError/nameTooLong`` for an invalid name,
    ///   ``DomainError/emptyDescription`` or ``DomainError/descriptionTooLong`` for an invalid
    ///   description, which only the Inbox may leave empty.
    func callAsFunction(_ project: Project) async throws

    /// Validates the project and its milestones and saves them together in one write.
    ///
    /// Milestones keep the list order as their position. Saving again with the same identifiers updates them.
    /// - Throws: The project errors above, the same name and description errors for a milestone,
    ///   or ``DomainError/milestoneNotInProject`` if a milestone names another project.
    func callAsFunction(_ project: Project, milestones: [Milestone]) async throws
}
