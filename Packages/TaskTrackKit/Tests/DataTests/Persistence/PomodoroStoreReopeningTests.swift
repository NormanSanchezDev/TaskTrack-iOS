//
//  PomodoroStoreReopeningTests.swift
//  TaskTrackKit
//
//  Created by Norman Sánchez on 02/12/26.
//

@testable import Data
import Domain
import Foundation
import SwiftData
import Testing
import TestSupport

/// Each container opened here stands for a separate launch of the app over the same on-disk store.
@Suite("Pomodoro store reopening", .tags(.data, .persistence, .pomodoro, .slow))
struct PomodoroStoreReopeningTests {
    private typealias UseCaseInit<UseCase> = (
        any PomodoroRepository,
        any PomodoroNotificationScheduling,
        any PomodoroLiveActivityControlling,
        any PomodoroWidgetPublishing,
        any TaskRepository,
        any ProjectRepository,
        @escaping () -> Date
    ) -> UseCase

    private let directory: URL
    private let clock = FakeClock()
    private let project = Project(name: "Work")
    private let task: TaskItem

    init() throws {
        directory = FileManager.default.temporaryDirectory
            .appending(path: "PomodoroStoreReopeningTests-\(UUID().uuidString)", directoryHint: .isDirectory)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        task = TaskItem(title: "Write report", projectID: project.id)
    }

    private var storeURL: URL { directory.appending(path: "TaskTrack.store") }

    private func openStore(
        models: [any PersistentModel.Type] = [ProjectEntity.self, TaskEntity.self, PomodoroSessionEntity.self]
    ) throws -> ModelContainer {
        let schema = Schema(models)
        let configuration = ModelConfiguration(schema: schema, url: storeURL)
        return try ModelContainer(for: schema, configurations: [configuration])
    }

    private func removeStore() {
        try? FileManager.default.removeItem(at: directory)
    }

    private func storeTaskAndProject(in container: ModelContainer) async throws {
        try await SwiftDataProjectRepository(context: container.mainContext).save(project)
        try await SwiftDataTaskRepository(context: container.mainContext).save(task)
    }

    private func make<UseCase>(
        _ initializer: UseCaseInit<UseCase>,
        in container: ModelContainer,
        notifications: FakePomodoroNotificationScheduler = FakePomodoroNotificationScheduler(),
        liveActivity: FakePomodoroLiveActivityController = FakePomodoroLiveActivityController()
    ) -> UseCase {
        initializer(
            SwiftDataPomodoroRepository(context: container.mainContext),
            notifications,
            liveActivity,
            FakePomodoroWidgetPublisher(),
            SwiftDataTaskRepository(context: container.mainContext),
            SwiftDataProjectRepository(context: container.mainContext),
            clock.now
        )
    }

    private func storedSessions(in container: ModelContainer) async throws -> [PomodoroSession] {
        try await SwiftDataPomodoroRepository(context: container.mainContext).fetchSessions(startedIn: nil)
    }

    @Test("A new reconcile use case restores a running cycle from the reopened store")
    func runningCycleIsRestoredAfterTermination() async throws {
        defer { removeStore() }
        do {
            let firstLaunch = try openStore()
            try await storeTaskAndProject(in: firstLaunch)
            _ = try await make(DefaultStartPomodoroUseCase.init, in: firstLaunch)(task: task)
        }
        clock.advance(by: 10 * 60)

        let secondLaunch = try openStore()
        let notifications = FakePomodoroNotificationScheduler()
        let liveActivity = FakePomodoroLiveActivityController()
        let state = try await make(
            DefaultReconcilePomodoroUseCase.init,
            in: secondLaunch,
            notifications: notifications,
            liveActivity: liveActivity
        )(observing: false)

        let session = try #require(state.session)
        #expect(state.isRunning)
        #expect(state.remaining(at: clock.date) == 15 * 60)
        #expect(session.taskID == task.id)
        #expect(session.projectID == project.id)
        #expect(liveActivity.current?.taskTitle == task.title)
        #expect(liveActivity.current?.projectTitle == project.name)
        #expect(notifications.pending.count == 16)
        #expect(try await storedSessions(in: secondLaunch).count == 1)
    }

    @Test("A paused cycle survives reopening the store and resumes from its frozen time")
    func pausedCycleSurvivesReopening() async throws {
        defer { removeStore() }
        do {
            let firstLaunch = try openStore()
            try await storeTaskAndProject(in: firstLaunch)
            _ = try await make(DefaultStartPomodoroUseCase.init, in: firstLaunch)(task: task)
            clock.advance(by: 12 * 60)
            _ = try await make(DefaultPausePomodoroUseCase.init, in: firstLaunch)()
        }
        clock.advance(by: 30 * 60)
        do {
            let secondLaunch = try openStore()
            let restored = try await make(DefaultReconcilePomodoroUseCase.init, in: secondLaunch)(observing: false)
            #expect(restored.isPaused)
            #expect(restored.remaining(at: clock.date) == 13 * 60)
            _ = try await make(DefaultResumePomodoroUseCase.init, in: secondLaunch)()
        }
        clock.advance(by: 13 * 60)

        let thirdLaunch = try openStore()
        let state = try await make(DefaultReconcilePomodoroUseCase.init, in: thirdLaunch)(observing: false)

        let focus = try #require(try await storedSessions(in: thirdLaunch).first { $0.segmentIndex == 0 })
        #expect(state.phase == .shortBreak)
        #expect(focus.status == .completed)
        #expect(focus.accumulatedFocusDuration == 25 * 60)
    }

    @Test("Reopening after the cycle ended keeps eight records once and exactly 100 focus minutes")
    func endedCycleIsStoredOnceAcrossLaunches() async throws {
        defer { removeStore() }
        do {
            let firstLaunch = try openStore()
            try await storeTaskAndProject(in: firstLaunch)
            _ = try await make(DefaultStartPomodoroUseCase.init, in: firstLaunch)(task: task)
        }
        clock.advance(by: 4 * 60 * 60)
        for _ in 0..<3 {
            let launch = try openStore()
            #expect(try await make(DefaultReconcilePomodoroUseCase.init, in: launch)(observing: false) == .idle)
            clock.advance(by: 60)
        }

        let lastLaunch = try openStore()
        let sessions = try await storedSessions(in: lastLaunch)
        let statistics = try await DefaultFetchFocusStatisticsUseCase(
            repository: SwiftDataPomodoroRepository(context: lastLaunch.mainContext)
        )(in: nil)

        #expect(sessions.map(\.segmentIndex) == Array(0..<8))
        #expect(sessions.allSatisfy { $0.status == .completed })
        #expect(try await SwiftDataPomodoroRepository(context: lastLaunch.mainContext).fetchActive() == nil)
        #expect(statistics.completedSessions == 4)
        #expect(statistics.completedFocusDuration == 100 * 60)
    }

    @Test("A store created before Pomodoro opens with the new schema and keeps tasks and projects")
    func storeWithoutPomodoroOpensWithNewSchema() async throws {
        defer { removeStore() }
        do {
            let previousVersion = try openStore(models: [ProjectEntity.self, TaskEntity.self])
            try await storeTaskAndProject(in: previousVersion)
        }

        let upgraded = try openStore()
        let storedTask = try await SwiftDataTaskRepository(context: upgraded.mainContext).fetch(id: task.id)
        let storedProject = try await SwiftDataProjectRepository(context: upgraded.mainContext).fetch(id: project.id)
        let result = try await make(DefaultStartPomodoroUseCase.init, in: upgraded)(task: task)

        #expect(storedTask?.title == task.title)
        #expect(storedProject?.name == project.name)
        #expect(result.state.isRunning)
        #expect(try await storedSessions(in: upgraded).count == 1)
    }
}
