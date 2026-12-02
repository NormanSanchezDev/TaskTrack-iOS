//
//  StartPomodoroUseCaseTests.swift
//  TaskTrackKit
//
//  Created by Norman Sánchez on 01/12/26.
//

import Domain
import Foundation
import Testing
import TestSupport

@Suite("Start Pomodoro use case", .tags(.domain, .useCase, .pomodoro))
struct StartPomodoroUseCaseTests {
    @Test("Starting saves the first focus session for the task's stored project")
    func startPersistsFocusForTaskAndProject() async throws {
        let fixture = PomodoroFixture()
        var task = fixture.task
        task.projectID = UUID()

        let result = try await fixture.makeStart()(task: task)

        let stored = try #require(fixture.repository.sessions.first)
        #expect(result.state == .running(stored))
        #expect(fixture.repository.sessions.count == 1)
        #expect(stored.taskID == fixture.task.id)
        #expect(stored.projectID == fixture.project.id)
        #expect(stored.phase == .focus)
    }

    @Test("Starting schedules the cycle's notifications and shows the Live Activity and widget")
    func startUpdatesPorts() async throws {
        let fixture = PomodoroFixture()

        let result = try await fixture.makeStart()(task: fixture.task)

        let snapshot = try #require(fixture.liveActivity.current)
        #expect(result.notificationsAuthorized)
        #expect(fixture.notifications.authorizationRequestCount == 1)
        #expect(fixture.notifications.pending.count == 16)
        #expect(snapshot.taskTitle == fixture.task.title)
        #expect(snapshot.projectTitle == fixture.project.name)
        #expect(snapshot.focusSessionNumber == 1)
        #expect(fixture.widget.latest == snapshot)
    }

    @Test("Denied notifications don't stop the timer")
    func deniedNotificationsKeepTheTimer() async throws {
        let fixture = PomodoroFixture(notificationsAuthorized: false)

        let result = try await fixture.makeStart()(task: fixture.task)

        #expect(!result.notificationsAuthorized)
        #expect(result.state.isRunning)
        #expect(fixture.notifications.pending.isEmpty)
        #expect(fixture.repository.sessions.count == 1)
        #expect(fixture.liveActivity.current != nil)
    }

    @Test("Unsupported or failing Live Activities don't block the timer", arguments: [
        FakePomodoroLiveActivityController.Mode.unsupported, .failing
    ])
    func unavailableLiveActivityKeepsTheTimer(mode: FakePomodoroLiveActivityController.Mode) async throws {
        let fixture = PomodoroFixture(liveActivityMode: mode)

        let result = try await fixture.makeStart()(task: fixture.task)

        #expect(result.state.isRunning)
        #expect(fixture.repository.sessions.count == 1)
        #expect(fixture.notifications.pending.count == 16)
        #expect(fixture.widget.latest != nil)
    }

    @Test("Starting for a task that isn't stored throws taskNotFound and saves nothing")
    func unknownTaskThrows() async {
        let fixture = PomodoroFixture()
        let stranger = TaskItem(title: "Ghost", projectID: fixture.project.id)

        await #expect(throws: PomodoroError.taskNotFound) {
            try await fixture.makeStart()(task: stranger)
        }
        #expect(fixture.repository.sessions.isEmpty)
    }

    @Test("Starting while a cycle is active throws cycleAlreadyActive")
    func startWhileActiveThrows() async throws {
        let fixture = PomodoroFixture()
        _ = try await fixture.makeStart()(task: fixture.task)

        await #expect(throws: PomodoroError.cycleAlreadyActive) {
            try await fixture.makeStart()(task: fixture.task)
        }
        #expect(fixture.repository.sessions.count == 1)
    }

    @Test("A failed save throws before any notification, Live Activity or widget update")
    func failedSaveSkipsPorts() async {
        let fixture = PomodoroFixture()
        fixture.repository.failsOnSave = true

        await #expect(throws: FakePomodoroRepository.SaveFailed.self) {
            try await fixture.makeStart()(task: fixture.task)
        }
        #expect(fixture.notifications.scheduledIdentifiers.isEmpty)
        #expect(fixture.liveActivity.shown.isEmpty)
        #expect(fixture.widget.published.isEmpty)
    }
}
