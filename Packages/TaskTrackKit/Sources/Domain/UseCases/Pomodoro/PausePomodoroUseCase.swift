//
//  PausePomodoroUseCase.swift
//  TaskTrackKit
//
//  Created by Norman Sánchez on 01/12/26.
//

import Foundation

public protocol PausePomodoroUseCase {
    /// Freezes the remaining time of the current segment and cancels its pending notifications.
    ///
    /// - Throws: ``PomodoroError/noActiveCycle`` or ``PomodoroError/notRunning``.
    func callAsFunction() async throws -> PomodoroState
}
