//
//  PomodoroView.swift
//  TaskTrack
//
//  Created by Norman Sánchez on 01/12/26.
//

import SwiftUI

/**
 * Pomodoro timer: progress ring, remaining time, session dots and controls.
 */
struct PomodoroView: View {
    let viewModel: PomodoroViewModel

    @Environment(\.ttThemeApp) private var theme

    var body: some View {
        VStack(spacing: theme.spacing.xxl) {
            Label(viewModel.phase.title, systemImage: viewModel.phase.systemImage)
                .font(theme.typography.headline)
                .foregroundStyle(theme.colors.textSecondary)

            ZStack {
                TTProgressRing(progress: viewModel.progress)
                Text(timeText)
                    .font(theme.typography.monospacedNumber)
                    .foregroundStyle(theme.colors.textPrimary)
                    .contentTransition(.numericText(countsDown: true))
            }
            .frame(maxWidth: theme.spacing.xxxl * 6)
            .padding(theme.spacing.xl)

            sessionDots

            controls
        }
        .padding(theme.spacing.xl)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(theme.colors.background)
        .navigationTitle("Pomodoro")
    }

    private var timeText: String {
        let seconds = Int(viewModel.remaining.rounded(.up))
        return String(format: "%02d:%02d", seconds / 60, seconds % 60)
    }

    private var sessionDots: some View {
        HStack(spacing: theme.spacing.sm) {
            ForEach(0..<PomodoroPhase.sessionsBeforeLongBreak, id: \.self) { index in
                Circle()
                    .fill(index < viewModel.sessionInCycle ? theme.colors.primary : theme.colors.border)
                    .frame(width: theme.spacing.sm, height: theme.spacing.sm)
            }
        }
        .accessibilityElement()
        .accessibilityLabel("Completed sessions")
        .accessibilityValue("\(viewModel.sessionInCycle) of \(PomodoroPhase.sessionsBeforeLongBreak)")
    }

    private var controls: some View {
        HStack(spacing: theme.spacing.lg) {
            Button("Reset", systemImage: "arrow.counterclockwise", action: viewModel.reset)
                .buttonStyle(.glass)

            Button(
                viewModel.isRunning ? "Pause" : "Start",
                systemImage: viewModel.isRunning ? "pause.fill" : "play.fill",
                action: toggle
            )
            .buttonStyle(.glassProminent)
            .tint(theme.colors.primary)

            Button("Skip", systemImage: "forward.end", action: viewModel.skip)
                .buttonStyle(.glass)
        }
        .controlSize(.large)
        .labelStyle(.iconOnly)
    }

    private func toggle() {
        if viewModel.isRunning {
            viewModel.pause()
        } else {
            viewModel.start()
        }
    }
}

#Preview {
    NavigationStack {
        PomodoroView(viewModel: PomodoroViewModel())
    }
    .ttThemed()
}
