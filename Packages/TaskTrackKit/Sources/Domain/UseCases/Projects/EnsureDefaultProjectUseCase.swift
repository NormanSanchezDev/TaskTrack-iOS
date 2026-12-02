//
//  EnsureDefaultProjectUseCase.swift
//  TaskTrackKit
//
//  Created by Norman Sánchez on 01/12/26.
//

import Foundation

public protocol EnsureDefaultProjectUseCase {
    /// Returns the Inbox project, creating and saving it if it doesn't exist yet.
    ///
    /// - Returns: The default project.
    @discardableResult
    func callAsFunction() async throws -> Project
}
