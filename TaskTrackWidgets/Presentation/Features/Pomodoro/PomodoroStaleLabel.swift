//
//  PomodoroStaleLabel.swift
//  TaskTrackWidgets
//
//  Created by Norman Sánchez on 01/12/26.
//

import SwiftUI

struct PomodoroStaleLabel: View {
    @Environment(\.ttThemeApp) private var theme

    var body: some View {
        Label("Phase finished — open TaskTrack", systemImage: "checkmark.circle")
            .font(theme.typography.subheadline)
            .foregroundStyle(theme.colors.textPrimary)
    }
}
