//
//  PomodoroVerification.swift
//  TaskTrackKit
//
//  Created by Norman Sánchez on 01/12/26.
//

import Foundation

/// How TaskTrack learned that a segment reached its end.
///
/// Neither case claims the user was working: `observed` means the app was in the foreground
/// at the boundary, `scheduled` means the boundary was closed later from the persisted schedule.
nonisolated public enum PomodoroVerification: String, Codable, Sendable, CaseIterable {
    case observed
    case scheduled
}
