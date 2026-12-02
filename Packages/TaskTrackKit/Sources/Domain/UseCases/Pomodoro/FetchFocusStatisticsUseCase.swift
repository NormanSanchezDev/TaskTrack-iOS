//
//  FetchFocusStatisticsUseCase.swift
//  TaskTrackKit
//
//  Created by Norman Sánchez on 01/12/26.
//

import Foundation

public protocol FetchFocusStatisticsUseCase {
    /// - Parameter interval: Counts only sessions that started inside it, or `nil` for all history.
    func callAsFunction(in interval: DateInterval?) async throws -> FocusStatistics
}
