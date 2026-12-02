//
//  PomodoroViewModelTests.swift
//  TaskTrackTests
//
//  Created by Norman Sánchez on 01/12/26.
//

import Domain
import Foundation
import Testing
import TestSupport
@testable import TaskTrack

@MainActor
@Suite("Pomodoro view model", .tags(.presentation, .viewModel, .pomodoro))
struct PomodoroViewModelTests {
    private func makeViewModel(for fixture: PomodoroFixture) -> PomodoroViewModel {
        let container = AppContainer(
            taskRepository: fixture.taskRepository,
            projectRepository: fixture.projectRepository,
            milestoneRepository: FakeMilestoneRepository(),
            pomodoroRepository: fixture.repository,
            notifications: fixture.notifications,
            liveActivity: fixture.liveActivity,
            widget: fixture.widget,
            now: fixture.clock.now
        )
        return ViewModelFactory(container: container).makePomodoroViewModel()
    }

    private func makeStartedViewModel(for fixture: PomodoroFixture) async -> PomodoroViewModel {
        let viewModel = makeViewModel(for: fixture)
        await viewModel.loadTasks()
        viewModel.selectedTaskID = fixture.task.id
        await viewModel.start()
        return viewModel
    }

    @Test("Starting without a selected task keeps the timer idle")
    func startRequiresTask() async {
        let fixture = PomodoroFixture()
        let viewModel = makeViewModel(for: fixture)
        await viewModel.loadTasks()

        await viewModel.start()

        #expect(viewModel.isIdle)
        #expect(!viewModel.canStart)
        #expect(fixture.repository.sessions.isEmpty)
    }

    @Test("Loading lists open tasks grouped by project")
    func loadGroupsOpenTasksByProject() async throws {
        let fixture = PomodoroFixture()
        try await fixture.taskRepository.save(TaskItem(title: "Shipped", status: .done, projectID: fixture.project.id))
        let viewModel = makeViewModel(for: fixture)

        await viewModel.loadTasks()

        let section = try #require(viewModel.taskSections.first)
        #expect(viewModel.taskSections.count == 1)
        #expect(section.project == fixture.project)
        #expect(section.tasks == [fixture.task])
    }

    @Test("Starting runs focus session 1 of 4 with 25 minutes left")
    func startRunsFirstFocus() async {
        let fixture = PomodoroFixture()

        let viewModel = await makeStartedViewModel(for: fixture)

        #expect(viewModel.isRunning)
        #expect(viewModel.phase == .focus)
        #expect(viewModel.focusSessionNumber == 1)
        #expect(viewModel.focusSessionCount == 4)
        #expect(viewModel.remainingText == "25:00")
        #expect(viewModel.progress == 0)
        #expect(viewModel.taskTitle == fixture.task.title)
        #expect(viewModel.projectTitle == fixture.project.name)
    }

    @Test("Reaching the end of focus moves to a short break")
    func endOfFocusStartsShortBreak() async {
        let fixture = PomodoroFixture()
        let viewModel = await makeStartedViewModel(for: fixture)

        fixture.clock.advance(by: PomodoroPhase.focus.duration)
        await viewModel.tick()

        #expect(viewModel.isRunning)
        #expect(viewModel.phase == .shortBreak)
        #expect(viewModel.focusSessionNumber == 1)
        #expect(viewModel.remaining == PomodoroPhase.shortBreak.duration)
        #expect(fixture.repository.sessions.first?.status == .completed)
    }

    @Test("Today's focus counts completed focus segments and leaves the running break out")
    func todayFocusCountsCompletedFocus() async {
        let fixture = PomodoroFixture()
        let viewModel = await makeStartedViewModel(for: fixture)
        #expect(viewModel.todayFocus.completedSessions == 0)

        fixture.clock.advance(by: PomodoroPhase.focus.duration)
        await viewModel.tick()

        #expect(viewModel.phase == .shortBreak)
        #expect(viewModel.todayFocus.completedSessions == 1)
        #expect(viewModel.todayFocus.completedFocusDuration == PomodoroPhase.focus.duration)
    }

    @Test("Pausing freezes the remaining time and resuming continues from it")
    func pauseAndResume() async {
        let fixture = PomodoroFixture()
        let viewModel = await makeStartedViewModel(for: fixture)
        fixture.clock.advance(by: 12 * 60)

        await viewModel.pause()
        fixture.clock.advance(by: 10 * 60)
        await viewModel.tick()

        #expect(viewModel.isPaused)
        #expect(viewModel.remainingText == "13:00")

        await viewModel.resume()
        fixture.clock.advance(by: 60)
        await viewModel.tick()

        #expect(viewModel.isRunning)
        #expect(viewModel.remainingText == "12:00")
    }

    @Test("Confirming stop saves the focus as interrupted and returns to idle")
    func confirmStopInterruptsFocus() async throws {
        let fixture = PomodoroFixture()
        let viewModel = await makeStartedViewModel(for: fixture)
        fixture.clock.advance(by: 5 * 60)

        viewModel.requestStop()
        #expect(viewModel.isConfirmingStop)
        await viewModel.confirmStop()

        let session = try #require(fixture.repository.sessions.first)
        #expect(viewModel.isIdle)
        #expect(!viewModel.isConfirmingStop)
        #expect(session.status == .interrupted)
        #expect(session.accumulatedFocusDuration == 5 * 60)
        #expect(fixture.notifications.pending.isEmpty)
    }

    @Test("Denied notifications show the notice only once and the timer still runs")
    func deniedNotificationsShowNoticeOnce() async {
        let fixture = PomodoroFixture(notificationsAuthorized: false)
        let viewModel = await makeStartedViewModel(for: fixture)

        #expect(viewModel.isRunning)
        #expect(viewModel.isShowingNotificationsDeniedNotice)

        viewModel.dismissNotificationsDeniedNotice()
        await viewModel.confirmStop()
        viewModel.selectedTaskID = fixture.task.id
        await viewModel.start()

        #expect(viewModel.isRunning)
        #expect(!viewModel.isShowingNotificationsDeniedNotice)
    }

    @Test("A failing Live Activity doesn't block the timer")
    func failingLiveActivityDoesNotBlock() async {
        let fixture = PomodoroFixture(liveActivityMode: .failing)

        let viewModel = await makeStartedViewModel(for: fixture)

        #expect(viewModel.isRunning)
        #expect(!viewModel.isShowingError)
        #expect(fixture.repository.sessions.count == 1)
    }

    @Test("With 15:00 shown, ten minutes locked without ticks shows 5:00 on return")
    func lockedTenMinutesShowsFiveLeft() async {
        let fixture = PomodoroFixture()
        let viewModel = await makeStartedViewModel(for: fixture)
        fixture.clock.advance(by: 10 * 60)
        await viewModel.tick()
        #expect(viewModel.remainingText == "15:00")

        fixture.clock.advance(by: 10 * 60)
        await viewModel.reconcile()

        #expect(viewModel.isRunning)
        #expect(viewModel.phase == .focus)
        #expect(viewModel.remaining == 5 * 60)
        #expect(viewModel.remainingText == "5:00")
        #expect(fixture.repository.sessions.count == 1)
    }

    @Test("A failed save shows an error, keeps the timer idle and keeps the selected task")
    func failedSaveShowsError() async {
        let fixture = PomodoroFixture()
        fixture.repository.failsOnSave = true
        let viewModel = makeViewModel(for: fixture)
        await viewModel.loadTasks()
        viewModel.selectedTaskID = fixture.task.id

        await viewModel.start()

        #expect(viewModel.isIdle)
        #expect(viewModel.isShowingError)
        #expect(!viewModel.errorMessage.isEmpty)
        #expect(viewModel.selectedTaskID == fixture.task.id)
        #expect(viewModel.canStart)
        #expect(fixture.liveActivity.shown.isEmpty)
    }

    @Test("Stop confirmed after the cycle ended returns to idle without an error")
    func stopAfterCycleEndedShowsNoError() async {
        let fixture = PomodoroFixture()
        let viewModel = await makeStartedViewModel(for: fixture)
        fixture.clock.advance(by: 135 * 60)

        await viewModel.confirmStop()

        #expect(viewModel.isIdle)
        #expect(!viewModel.isShowingError)
        #expect(fixture.repository.sessions.allSatisfy { $0.status == .completed })
    }

    @Test("Commands sent at the same time run one after another and leave no pending notifications")
    func concurrentCommandsAreSerialized() async {
        let fixture = PomodoroFixture()
        let viewModel = await makeStartedViewModel(for: fixture)
        fixture.clock.advance(by: 60)

        async let pause: Void = viewModel.pause()
        async let stop: Void = viewModel.confirmStop()
        _ = await (pause, stop)

        #expect(viewModel.isIdle)
        #expect(!viewModel.isBusy)
        #expect(!viewModel.isShowingError)
        #expect(fixture.notifications.pending.isEmpty)
    }

    @Test("Reconciling on launch restores the stored cycle")
    func reconcileRestoresStoredCycle() async throws {
        let fixture = PomodoroFixture()
        _ = try await fixture.makeStart()(task: fixture.task)
        fixture.clock.advance(by: 10 * 60)
        let viewModel = makeViewModel(for: fixture)

        await viewModel.reconcile()
        await viewModel.loadTasks()

        #expect(viewModel.isRunning)
        #expect(viewModel.phase == .focus)
        #expect(viewModel.remainingText == "15:00")
        #expect(viewModel.taskTitle == fixture.task.title)
    }
}
