//
//  StartPomodoroUseCase.swift
//  TaskTrackKit
//
//  Created by Norman Sánchez on 01/12/26.
//

import Foundation

public protocol StartPomodoroUseCase {
    /// Starts the first focus session of a new cycle for `task`, using its stored project.
    ///
    /// Asks for notification permission after the cycle is saved; a denial doesn't stop the timer.
    /// - Throws: ``PomodoroError/taskNotFound`` if the task isn't stored,
    ///   or ``PomodoroError/cycleAlreadyActive`` if a cycle is running or paused.
    func callAsFunction(task: TaskItem) async throws -> PomodoroStartResult
}
