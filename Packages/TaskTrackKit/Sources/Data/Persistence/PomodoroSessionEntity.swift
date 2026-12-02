//
//  PomodoroSessionEntity.swift
//  TaskTrackKit
//
//  Created by Norman Sánchez on 01/12/26.
//

import Domain
import Foundation
import SwiftData

/// Stored segment of a Pomodoro cycle. Task and project are kept as identifiers so the
/// history survives their deletion.
@Model
final class PomodoroSessionEntity {
    #Unique<PomodoroSessionEntity>([\.cycleID, \.segmentIndex])

    var id: UUID = UUID()
    var cycleID: UUID = UUID()
    var taskID: UUID = UUID()
    var projectID: UUID = UUID()
    var segmentIndex: Int = 0
    var phaseRaw: String = PomodoroPhase.focus.rawValue
    var focusSessionNumber: Int = 1
    var startedAt: Date = Date.distantPast
    var expectedEndAt: Date?
    var completedAt: Date?
    var accumulatedFocusDuration: Double = 0
    var remainingDuration: Double = 0
    var statusRaw: String = PomodoroSessionStatus.active.rawValue
    var verificationRaw: String?

    init(id: UUID, cycleID: UUID, segmentIndex: Int) {
        self.id = id
        self.cycleID = cycleID
        self.segmentIndex = segmentIndex
    }
}
