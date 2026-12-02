//
//  ResumePomodoroUseCase.swift
//  TaskTrackKit
//
//  Created by Norman Sánchez on 01/12/26.
//

import Foundation

public protocol ResumePomodoroUseCase {
    /// Continues the paused segment from its frozen remaining time and reschedules its notifications.
    ///
    /// - Throws: ``PomodoroError/noActiveCycle`` or ``PomodoroError/notPaused``.
    func callAsFunction() async throws -> PomodoroState
}
