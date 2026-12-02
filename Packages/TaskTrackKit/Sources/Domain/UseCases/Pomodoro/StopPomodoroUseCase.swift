//
//  StopPomodoroUseCase.swift
//  TaskTrackKit
//
//  Created by Norman Sánchez on 01/12/26.
//

import Foundation

public protocol StopPomodoroUseCase {
    /// Ends the cycle, cancels its notifications and ends its Live Activity.
    ///
    /// A focus session with focused work is saved as `interrupted` with its real duration,
    /// never as a completed Pomodoro; otherwise the segment is saved as `canceled`.
    /// - Throws: ``PomodoroError/noActiveCycle`` if nothing is running or paused.
    func callAsFunction() async throws -> PomodoroState
}
