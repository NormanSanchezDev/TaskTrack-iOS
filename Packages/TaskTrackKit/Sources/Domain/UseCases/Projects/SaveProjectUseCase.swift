//
//  SaveProjectUseCase.swift
//  TaskTrackKit
//
//  Created by Norman Sánchez on 01/12/26.
//

import Foundation

public protocol SaveProjectUseCase {
    /// Trims the project name and saves the project.
    ///
    /// - Parameter project: The project to insert, or to update when its identifier already exists.
    /// - Throws: ``DomainError/emptyName`` if the trimmed name is empty.
    func callAsFunction(_ project: Project) async throws
}
