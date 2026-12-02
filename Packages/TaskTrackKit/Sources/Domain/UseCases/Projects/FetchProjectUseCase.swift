//
//  FetchProjectUseCase.swift
//  TaskTrackKit
//
//  Created by Norman Sánchez on 01/12/26.
//

import Foundation

public protocol FetchProjectUseCase {
    /// - Parameter id: The identifier of the project.
    /// - Returns: The project, or `nil` if none matches.
    func callAsFunction(id: UUID) async throws -> Project?
}
