//
//  PomodoroTimerText.swift
//  TaskTrackWidgets
//
//  Created by Norman Sánchez on 01/12/26.
//

import Domain
import SwiftUI

/// Time left in the current segment: a system countdown while running, a fixed value while paused.
struct PomodoroTimerText: View {
    let snapshot: PomodoroSnapshot

    var body: some View {
        timer
            .monospacedDigit()
            .accessibilityLabel("Time remaining")
    }

    @ViewBuilder
    private var timer: some View {
        if let end = snapshot.expectedEndAt {
            Text(timerInterval: end.addingTimeInterval(-snapshot.phase.duration)...end, countsDown: true)
        } else {
            Text(verbatim: Duration.seconds(snapshot.remaining(at: .now)).formatted(.time(pattern: .minuteSecond)))
        }
    }
}
