//
//  PomodoroCycleLabel.swift
//  TaskTrackWidgets
//
//  Created by Norman Sánchez on 01/12/26.
//

import Domain
import SwiftUI

/// "Focus N/4": the focus session that the current segment belongs to.
struct PomodoroCycleLabel: View {
    let snapshot: PomodoroSnapshot

    var body: some View {
        Text("Focus \(snapshot.focusSessionNumber)/\(PomodoroCycle.focusSessionCount)")
            .accessibilityLabel("Focus session")
            .accessibilityValue("\(snapshot.focusSessionNumber) of \(PomodoroCycle.focusSessionCount)")
    }
}
