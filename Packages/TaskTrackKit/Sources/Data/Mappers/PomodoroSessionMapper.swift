//
//  PomodoroSessionMapper.swift
//  TaskTrackKit
//
//  Created by Norman Sánchez on 01/12/26.
//

import Domain
import Foundation

enum PomodoroSessionMapper {
    /// - Returns: `nil` if the stored segment index or status isn't valid for the current cycle.
    static func toDomain(_ entity: PomodoroSessionEntity) -> PomodoroSession? {
        guard PomodoroCycle.phases.indices.contains(entity.segmentIndex),
              let status = PomodoroSessionStatus(rawValue: entity.statusRaw) else { return nil }
        return PomodoroSession(
            id: entity.id,
            cycleID: entity.cycleID,
            taskID: entity.taskID,
            projectID: entity.projectID,
            segmentIndex: entity.segmentIndex,
            startedAt: entity.startedAt,
            expectedEndAt: entity.expectedEndAt,
            completedAt: entity.completedAt,
            accumulatedFocusDuration: entity.accumulatedFocusDuration,
            remainingDuration: entity.remainingDuration,
            status: status,
            verification: entity.verificationRaw.flatMap(PomodoroVerification.init(rawValue:))
        )
    }

    static func makeEntity(from session: PomodoroSession) -> PomodoroSessionEntity {
        let entity = PomodoroSessionEntity(id: session.id, cycleID: session.cycleID, segmentIndex: session.segmentIndex)
        apply(session, to: entity)
        return entity
    }

    static func apply(_ session: PomodoroSession, to entity: PomodoroSessionEntity) {
        entity.taskID = session.taskID
        entity.projectID = session.projectID
        entity.phaseRaw = session.phase.rawValue
        entity.focusSessionNumber = session.focusSessionNumber
        entity.startedAt = session.startedAt
        entity.expectedEndAt = session.expectedEndAt
        entity.completedAt = session.completedAt
        entity.accumulatedFocusDuration = session.accumulatedFocusDuration
        entity.remainingDuration = session.remainingDuration
        entity.statusRaw = session.status.rawValue
        entity.verificationRaw = session.verification?.rawValue
    }
}
