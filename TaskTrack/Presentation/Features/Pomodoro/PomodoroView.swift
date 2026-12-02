//
//  PomodoroView.swift
//  TaskTrack
//
//  Created by Norman Sánchez on 01/12/26.
//

import Domain
import SwiftUI

/// Pomodoro timer: progress ring, remaining time, session dots, task and controls.
struct PomodoroView: View {
    @Bindable var viewModel: PomodoroViewModel

    @Environment(\.ttThemeApp) private var theme

    var body: some View {
        VStack(spacing: theme.spacing.xxl) {
            Label(viewModel.phase.title, systemImage: viewModel.phase.systemImage)
                .font(theme.typography.headline)
                .foregroundStyle(theme.colors.textSecondary)

            ZStack {
                TTProgressRing(progress: viewModel.progress)
                Text(viewModel.remainingText)
                    .font(theme.typography.monospacedNumber)
                    .foregroundStyle(theme.colors.textPrimary)
                    .contentTransition(.numericText(countsDown: true))
                    .accessibilityLabel("Time remaining")
                    .accessibilityValue(viewModel.remainingAccessibilityText)
            }
            .frame(maxWidth: theme.spacing.xxxl * 6)
            .padding(theme.spacing.xl)

            sessionDots

            Text("pomodoro_today_focus \(viewModel.todayFocusText) \(viewModel.todayFocus.completedSessions)")
                .font(theme.typography.footnote)
                .foregroundStyle(theme.colors.textSecondary)

            taskInfo

            controls
        }
        .padding(theme.spacing.xl)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(theme.colors.background)
        .safeAreaInset(edge: .bottom) {
            if viewModel.isShowingNotificationsDeniedNotice {
                notificationsDeniedNotice
            }
        }
        .navigationTitle("Pomodoro")
        .task { await viewModel.loadTasks() }
        .confirmationDialog(
            "Stop this Pomodoro?",
            isPresented: $viewModel.isConfirmingStop,
            titleVisibility: .visible
        ) {
            Button("Stop", role: .destructive) {
                Task { await viewModel.confirmStop() }
            }
        } message: {
            Text("The cycle ends here. Unfinished focus time is saved as interrupted.")
        }
        .alert("Something went wrong", isPresented: $viewModel.isShowingError) {
        } message: {
            Text(viewModel.errorMessage)
        }
    }

    private var sessionDots: some View {
        HStack(spacing: theme.spacing.sm) {
            ForEach(1...viewModel.focusSessionCount, id: \.self) { number in
                Circle()
                    .fill(isFilled(number) ? theme.colors.primary : theme.colors.border)
                    .frame(width: theme.spacing.sm, height: theme.spacing.sm)
            }
        }
        .accessibilityElement()
        .accessibilityLabel("Focus session")
        .accessibilityValue("\(viewModel.focusSessionNumber) of \(viewModel.focusSessionCount)")
    }

    @ViewBuilder
    private var taskInfo: some View {
        if viewModel.isIdle {
            taskPicker
        } else {
            VStack(spacing: theme.spacing.xs) {
                if let taskTitle = viewModel.taskTitle {
                    Text(taskTitle)
                        .font(theme.typography.bodyEmphasized)
                        .foregroundStyle(theme.colors.textPrimary)
                }
                if let projectTitle = viewModel.projectTitle {
                    Text(projectTitle)
                        .font(theme.typography.subheadline)
                        .foregroundStyle(theme.colors.textSecondary)
                }
            }
            .multilineTextAlignment(.center)
            .accessibilityElement(children: .combine)
        }
    }

    @ViewBuilder
    private var taskPicker: some View {
        if viewModel.hasSelectableTasks {
            Picker("Task", selection: $viewModel.selectedTaskID) {
                Text("Choose a task").tag(UUID?.none)
                ForEach(viewModel.taskSections) { section in
                    Section(section.project.name) {
                        ForEach(section.tasks) { task in
                            Text(task.title).tag(UUID?.some(task.id))
                        }
                    }
                }
            }
            .pickerStyle(.menu)
            .tint(theme.colors.textPrimary)
            .font(theme.typography.body)
        } else {
            VStack(spacing: theme.spacing.xs) {
                Label("No tasks to focus on", systemImage: "checklist")
                    .font(theme.typography.bodyEmphasized)
                    .foregroundStyle(theme.colors.textPrimary)
                Text("Create a task to start a Pomodoro.")
                    .font(theme.typography.subheadline)
                    .foregroundStyle(theme.colors.textSecondary)
            }
            .multilineTextAlignment(.center)
            .accessibilityElement(children: .combine)
        }
    }

    private var controls: some View {
        HStack(spacing: theme.spacing.lg) {
            if !viewModel.isIdle {
                Button("Stop", systemImage: "stop.fill", action: viewModel.requestStop)
                    .buttonStyle(.glass)
            }

            primaryButton
                .buttonStyle(.glassProminent)
                .tint(theme.colors.primary)
        }
        .controlSize(.large)
        .labelStyle(.iconOnly)
        .disabled(viewModel.isBusy)
    }

    @ViewBuilder
    private var primaryButton: some View {
        if viewModel.isRunning {
            Button("Pause", systemImage: "pause.fill") {
                Task { await viewModel.pause() }
            }
        } else if viewModel.isPaused {
            Button("Resume", systemImage: "play.fill") {
                Task { await viewModel.resume() }
            }
        } else {
            Button("Start", systemImage: "play.fill") {
                Task { await viewModel.start() }
            }
            .disabled(!viewModel.canStart)
        }
    }

    private var notificationsDeniedNotice: some View {
        HStack(alignment: .firstTextBaseline, spacing: theme.spacing.md) {
            Label("Notifications are off. The timer keeps running, but you won't be alerted when a session ends.", systemImage: "bell.slash")
                .font(theme.typography.footnote)
                .foregroundStyle(theme.colors.textPrimary)
            Button("Dismiss", systemImage: "xmark", action: viewModel.dismissNotificationsDeniedNotice)
                .labelStyle(.iconOnly)
                .tint(theme.colors.textSecondary)
        }
        .padding(theme.spacing.lg)
        .ttGlass(in: theme.shapes.large)
        .padding(.horizontal, theme.spacing.lg)
        .padding(.bottom, theme.spacing.sm)
    }

    private func isFilled(_ number: Int) -> Bool {
        !viewModel.isIdle && number <= viewModel.focusSessionNumber
    }
}

#Preview {
    NavigationStack {
        PomodoroView(viewModel: ViewModelFactory.preview().makePomodoroViewModel())
    }
    .ttThemed()
}
