//
//  FetchProjectsUseCase.swift
//  TaskTrackKit
//
//  Created by Norman Sánchez on 01/12/26.
//

import Foundation

public protocol FetchProjectsUseCase {
    /// - Returns: Every project, the Inbox first and the rest sorted by name.
    func callAsFunction() async throws -> [Project]
}
