import Domain
import Foundation

/// Finished Pomodoro segments for statistics tests: focus at segment 0, short break at segment 1.
public enum PomodoroSessionFixture {
    public static func session(
        taskID: UUID,
        projectID: UUID,
        minutes: Double,
        status: PomodoroSessionStatus = .completed,
        isBreak: Bool = false
    ) -> PomodoroSession {
        let start = Date(timeIntervalSinceReferenceDate: 0)
        return PomodoroSession(
            cycleID: UUID(),
            taskID: taskID,
            projectID: projectID,
            segmentIndex: isBreak ? 1 : 0,
            startedAt: start,
            expectedEndAt: nil,
            completedAt: start.addingTimeInterval(minutes * 60),
            accumulatedFocusDuration: isBreak ? 0 : minutes * 60,
            remainingDuration: 0,
            status: status
        )
    }
}
