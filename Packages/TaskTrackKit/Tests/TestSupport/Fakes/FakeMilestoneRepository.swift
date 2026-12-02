import Domain
import Foundation

/// Dictionary-backed ``MilestoneRepository`` that tests can read and seed directly.
///
/// Pass a ``FakeTaskRepository`` to clear the milestone of its tasks on delete, like SwiftData does.
public final class FakeMilestoneRepository: MilestoneRepository {
    public struct SaveFailed: Error {}

    public var milestones: [UUID: Milestone] = [:]
    public var failsOnSave = false
    public private(set) var saveCount = 0
    private let tasks: FakeTaskRepository?

    public init(milestones: [Milestone] = [], tasks: FakeTaskRepository? = nil) {
        self.milestones = Dictionary(uniqueKeysWithValues: milestones.map { ($0.id, $0) })
        self.tasks = tasks
    }

    public func fetchAll(projectID: UUID) async throws -> [Milestone] {
        milestones.values.filter { $0.projectID == projectID }
    }

    public func save(_ newMilestones: [Milestone]) async throws {
        guard !failsOnSave else { throw SaveFailed() }
        saveCount += 1
        for milestone in newMilestones {
            milestones[milestone.id] = milestone
        }
    }

    public func delete(id: UUID, keeping remaining: [Milestone]) async throws {
        guard !failsOnSave else { throw SaveFailed() }
        saveCount += 1
        milestones[id] = nil
        for milestone in remaining {
            milestones[milestone.id] = milestone
        }
        guard let tasks else { return }
        for task in tasks.tasks.values where task.milestoneID == id {
            tasks.tasks[task.id]?.milestoneID = nil
        }
    }
}
