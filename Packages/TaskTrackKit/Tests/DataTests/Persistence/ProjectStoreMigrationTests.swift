@testable import Data
import Domain
import Foundation
import SwiftData
import Testing
import TestSupport

@Suite("Project store migration", .tags(.data, .persistence, .projects, .milestones, .slow))
struct ProjectStoreMigrationTests {
    private let directory: URL
    private let projectID = UUID()
    private let taskID = UUID()
    private let createdAt = Date(timeIntervalSinceReferenceDate: 500)

    init() throws {
        directory = FileManager.default.temporaryDirectory
            .appending(path: "ProjectStoreMigrationTests-\(UUID().uuidString)", directoryHint: .isDirectory)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    }

    private var storeURL: URL { directory.appending(path: "TaskTrack.store") }

    private func openStore(_ schema: Schema) throws -> ModelContainer {
        try ModelContainer(for: schema, configurations: [ModelConfiguration(schema: schema, url: storeURL)])
    }

    private func writeLegacyStore() throws {
        let container = try openStore(LegacyStoreSchema.schema)
        let context = container.mainContext
        let project = LegacyStoreSchema.ProjectEntity(
            id: projectID, name: "Work", colorHex: "#000000", emoji: "💼", isDefault: false, createdAt: createdAt
        )
        context.insert(project)
        context.insert(LegacyStoreSchema.TaskEntity(
            id: taskID, title: "Report", statusRaw: TaskStatus.done.rawValue, dueDate: createdAt, createdAt: createdAt, project: project
        ))
        let session = LegacyStoreSchema.PomodoroSessionEntity(id: UUID(), cycleID: UUID(), segmentIndex: 0)
        session.taskID = taskID
        session.projectID = projectID
        session.statusRaw = PomodoroSessionStatus.completed.rawValue
        session.accumulatedFocusDuration = 25 * 60
        context.insert(session)
        try context.save()
    }

    @Test("A store from before milestones opens with every project, task and session kept")
    func legacyStoreMigrates() async throws {
        defer { try? FileManager.default.removeItem(at: directory) }
        try writeLegacyStore()

        let container = try openStore(PersistenceController.schema)
        let context = container.mainContext
        let project = try #require(try await SwiftDataProjectRepository(context: context).fetch(id: projectID))
        let task = try #require(try await SwiftDataTaskRepository(context: context).fetch(id: taskID))
        let milestones = try await SwiftDataMilestoneRepository(context: context).fetchAll(projectID: projectID)
        let sessions = try await SwiftDataPomodoroRepository(context: context).fetchSessions(startedIn: nil)

        #expect(project.name == "Work")
        #expect(project.emoji == "💼")
        #expect(project.details == "")
        #expect(project.updatedAt == createdAt)
        #expect(milestones.isEmpty)
        #expect(task.projectID == projectID)
        #expect(task.status == .done)
        #expect(task.milestoneID == nil)
        #expect(sessions.map(\.taskID) == [taskID])
    }

    @Test("A project with milestones and a linked task saved offline is back after reopening the store")
    func milestonesSurviveReopening() async throws {
        defer { try? FileManager.default.removeItem(at: directory) }
        let project = Project(id: projectID, name: "Work", details: "Office work", colorHex: "#333333", emoji: "💼")
        let alpha = Milestone(projectID: projectID, name: "Alpha", position: 0)
        let beta = Milestone(projectID: projectID, name: "Beta", details: "Public", position: 1)
        do {
            let writer = try openStore(PersistenceController.schema)
            let context = writer.mainContext
            try await SwiftDataProjectRepository(context: context).save(project, milestones: [alpha, beta])
            try await SwiftDataTaskRepository(context: context)
                .save(TaskItem(id: taskID, title: "Ship", projectID: projectID, milestoneID: beta.id))
            withExtendedLifetime(writer) {}
        }

        let reader = try openStore(PersistenceController.schema)
        let context = reader.mainContext
        let stored = try #require(try await SwiftDataProjectRepository(context: context).fetch(id: projectID))
        let milestones = try await SwiftDataMilestoneRepository(context: context).fetchAll(projectID: projectID)
        let task = try #require(try await SwiftDataTaskRepository(context: context).fetch(id: taskID))

        #expect(stored.details == "Office work")
        #expect(stored.colorHex == "#333333")
        #expect(milestones.map(\.id) == [alpha.id, beta.id])
        #expect(milestones.map(\.details) == [nil, "Public"])
        #expect(task.milestoneID == beta.id)
        withExtendedLifetime(reader) {}
    }
}
