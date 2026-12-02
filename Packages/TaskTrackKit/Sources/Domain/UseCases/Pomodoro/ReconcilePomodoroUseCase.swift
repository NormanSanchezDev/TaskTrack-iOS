//
//  ReconcilePomodoroUseCase.swift
//  TaskTrackKit
//
//  Created by Norman Sánchez on 01/12/26.
//

import Foundation

public protocol ReconcilePomodoroUseCase {
    /// Restores the stored cycle, closes every boundary that has passed, and refreshes
    /// notifications, Live Activity and widget. Calling it again changes nothing.
    ///
    /// - Parameter observing: `true` for foreground ticks, `false` when restoring after
    ///   launch or returning from the background. See ``PomodoroVerification``.
    func callAsFunction(observing: Bool) async throws -> PomodoroState
}
