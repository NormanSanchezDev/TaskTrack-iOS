//
//  PomodoroViewModel.swift
//  TaskTrack
//
//  Created by Norman Sánchez on 01/12/26.
//

import Domain
import Foundation
import Shared

/// Presents the state returned by the Pomodoro use cases, which is the only source of truth.
/// The one-second tick only refreshes the displayed time and closes a boundary once it is reached.
@Observable
final class PomodoroViewModel {
    private(set) var state: PomodoroState = .idle
    private(set) var taskSections: [PomodoroTaskSection] = []
    private(set) var todayFocus = FocusStatistics()
    private(set) var isBusy = false
    private(set) var isShowingNotificationsDeniedNotice = false
    private(set) var errorMessage = ""
    var selectedTaskID: UUID?
    var isConfirmingStop = false
    var isShowingError = false

    private var tasksByID: [UUID: TaskItem] = [:]
    private var projectsByID: [UUID: Project] = [:]
    private var displayDate: Date
    private var hasShownNotificationsDeniedNotice = false
    private var lastOperation: Task<Void, Never>?
    private var queuedOperations = 0

    private let startPomodoro: any StartPomodoroUseCase
    private let pausePomodoro: any PausePomodoroUseCase
    private let resumePomodoro: any ResumePomodoroUseCase
    private let stopPomodoro: any StopPomodoroUseCase
    private let reconcilePomodoro: any ReconcilePomodoroUseCase
    private let fetchFocusStatistics: any FetchFocusStatisticsUseCase
    private let fetchTasks: any FetchTasksUseCase
    private let fetchProjects: any FetchProjectsUseCase
    private let now: () -> Date

    init(
        startPomodoro: any StartPomodoroUseCase,
        pausePomodoro: any PausePomodoroUseCase,
        resumePomodoro: any ResumePomodoroUseCase,
        stopPomodoro: any StopPomodoroUseCase,
        reconcilePomodoro: any ReconcilePomodoroUseCase,
        fetchFocusStatistics: any FetchFocusStatisticsUseCase,
        fetchTasks: any FetchTasksUseCase,
        fetchProjects: any FetchProjectsUseCase,
        now: @escaping () -> Date = Date.init
    ) {
        self.startPomodoro = startPomodoro
        self.pausePomodoro = pausePomodoro
        self.resumePomodoro = resumePomodoro
        self.stopPomodoro = stopPomodoro
        self.reconcilePomodoro = reconcilePomodoro
        self.fetchFocusStatistics = fetchFocusStatistics
        self.fetchTasks = fetchTasks
        self.fetchProjects = fetchProjects
        self.now = now
        displayDate = now()
    }

    var phase: PomodoroPhase { state.phase }

    var focusSessionNumber: Int { state.focusSessionNumber }

    var focusSessionCount: Int { PomodoroCycle.focusSessionCount }

    var remaining: TimeInterval { state.remaining(at: displayDate) }

    var remainingText: String {
        remainingDuration.formatted(.time(pattern: .minuteSecond))
    }

    var remainingAccessibilityText: String {
        remainingDuration.formatted(.units(allowed: [.minutes, .seconds], width: .wide))
    }

    /// Elapsed fraction of the current segment, from `0` to `1`.
    var progress: Double { state.progress(at: displayDate) }

    var isIdle: Bool { state.session == nil }

    var isRunning: Bool { state.isRunning }

    var isPaused: Bool { state.isPaused }

    var todayFocusText: String { todayFocus.completedFocusDuration.hoursAndMinutesText }

    var hasSelectableTasks: Bool { !taskSections.isEmpty }

    var canStart: Bool { isIdle && !isBusy && selectedTask != nil }

    /// `nil` when the cycle's task was deleted or tasks haven't loaded yet.
    var taskTitle: String? {
        state.session.flatMap { tasksByID[$0.taskID]?.title }
    }

    var projectTitle: String? {
        state.session.flatMap { projectsByID[$0.projectID]?.name }
    }

    private var selectedTask: TaskItem? {
        selectedTaskID.flatMap { tasksByID[$0] }
    }

    private var remainingDuration: Duration {
        .seconds(Int(remaining.rounded(.up)))
    }

    /// Loads the tasks that can be focused on, grouped by project, the titles of the active cycle and today's focus.
    func loadTasks() async {
        do {
            todayFocus = try await fetchTodayFocus()
            let tasks = try await fetchTasks()
            let projects = try await fetchProjects()
            tasksByID = Dictionary(uniqueKeysWithValues: tasks.map { ($0.id, $0) })
            projectsByID = Dictionary(uniqueKeysWithValues: projects.map { ($0.id, $0) })
            taskSections = Self.sections(of: tasks.filter { $0.status != .done }, in: projects)
            if let selectedTaskID, !taskSections.contains(where: { $0.tasks.contains { $0.id == selectedTaskID } }) {
                self.selectedTaskID = nil
            }
        } catch {
            present(error)
        }
    }

    /// Restores the stored cycle after launch or when the app returns to the foreground.
    func reconcile() async {
        await reconcile(observing: false)
    }

    /// Refreshes the displayed time every second until the calling task is cancelled.
    func trackTime() async {
        while !Task.isCancelled {
            do {
                try await Task.sleep(for: .seconds(1))
            } catch {
                return
            }
            await tick()
        }
    }

    func tick() async {
        guard state.isRunning else { return }
        displayDate = now()
        if remaining == 0, !isBusy, !isShowingError {
            await reconcile(observing: true)
        }
    }

    func start() async {
        guard canStart, let selectedTask else { return }
        await perform {
            let result = try await self.startPomodoro(task: selectedTask)
            if !result.notificationsAuthorized {
                self.showNotificationsDeniedNoticeOnce()
            }
            return result.state
        }
    }

    func pause() async {
        await perform { try await self.pausePomodoro() }
    }

    func resume() async {
        await perform { try await self.resumePomodoro() }
    }

    func requestStop() {
        guard !isIdle else { return }
        isConfirmingStop = true
    }

    func confirmStop() async {
        isConfirmingStop = false
        await perform { try await self.stopPomodoro() }
    }

    func dismissNotificationsDeniedNotice() {
        isShowingNotificationsDeniedNotice = false
    }

    private func reconcile(observing: Bool) async {
        await perform { try await self.reconcilePomodoro(observing: observing) }
    }

    /// Runs `operation` after every operation already queued, so their side effects never interleave.
    private func perform(_ operation: @escaping () async throws -> PomodoroState) async {
        let previous = lastOperation
        let current = Task {
            await previous?.value
            await run(operation)
        }
        lastOperation = current
        queuedOperations += 1
        isBusy = true
        await current.value
        queuedOperations -= 1
        isBusy = queuedOperations > 0
    }

    private func run(_ operation: () async throws -> PomodoroState) async {
        do {
            state = try await operation()
        } catch let error as PomodoroError where Self.isOutdatedCommand(error) {
            state = (try? await reconcilePomodoro(observing: false)) ?? state
        } catch {
            present(error)
        }
        displayDate = now()
        todayFocus = (try? await fetchTodayFocus()) ?? todayFocus
    }

    private func fetchTodayFocus() async throws -> FocusStatistics {
        try await fetchFocusStatistics(in: Calendar.current.dateInterval(of: .day, for: now()))
    }

    /// A command rejected because the cycle already moved on, for example Stop confirmed after the long break ended.
    private static func isOutdatedCommand(_ error: PomodoroError) -> Bool {
        error == .noActiveCycle || error == .notRunning || error == .notPaused
    }

    private func showNotificationsDeniedNoticeOnce() {
        guard !hasShownNotificationsDeniedNotice else { return }
        hasShownNotificationsDeniedNotice = true
        isShowingNotificationsDeniedNotice = true
    }

    private func present(_ error: Error) {
        errorMessage = error.localizedDescription
        isShowingError = true
    }

    private static func sections(of tasks: [TaskItem], in projects: [Project]) -> [PomodoroTaskSection] {
        let tasksByProject = Dictionary(grouping: tasks, by: \.projectID)
        return projects.compactMap { project in
            guard let tasks = tasksByProject[project.id] else { return nil }
            return PomodoroTaskSection(project: project, tasks: tasks)
        }
    }
}
