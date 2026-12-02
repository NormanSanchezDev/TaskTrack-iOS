//
//  ProjectDetailViewModel.swift
//  TaskTrack
//
//  Created by Norman Sánchez on 01/12/26.
//

import Domain
import Foundation

@Observable
final class ProjectDetailViewModel {
    let projectID: UUID
    private(set) var project: Project?
    private(set) var tasks: [TaskItem] = []
    private(set) var statistics: ProjectStatistics?
    private(set) var isLoading = false
    private(set) var isSavingMilestones = false
    /// `false` until the stored milestones are loaded, and again whenever a reload fails, so edits never start from a stale list.
    private(set) var hasCurrentMilestones = false
    private(set) var errorMessage = ""
    var isShowingError = false

    var milestones: [MilestoneStatistics] { statistics?.milestones ?? [] }

    var canEditMilestones: Bool { hasCurrentMilestones && !isSavingMilestones }

    private let fetchProject: any FetchProjectUseCase
    private let fetchTasks: any FetchTasksUseCase
    private let deleteTask: any DeleteTaskUseCase
    private let fetchProjectStatistics: any FetchProjectStatisticsUseCase
    private let saveMilestones: any SaveMilestonesUseCase
    private let deleteMilestone: any DeleteMilestoneUseCase

    init(
        projectID: UUID,
        fetchProject: any FetchProjectUseCase,
        fetchTasks: any FetchTasksUseCase,
        deleteTask: any DeleteTaskUseCase,
        fetchProjectStatistics: any FetchProjectStatisticsUseCase,
        saveMilestones: any SaveMilestonesUseCase,
        deleteMilestone: any DeleteMilestoneUseCase
    ) {
        self.projectID = projectID
        self.fetchProject = fetchProject
        self.fetchTasks = fetchTasks
        self.deleteTask = deleteTask
        self.fetchProjectStatistics = fetchProjectStatistics
        self.saveMilestones = saveMilestones
        self.deleteMilestone = deleteMilestone
    }

    func load() async {
        isLoading = true
        defer { isLoading = false }
        do {
            project = try await fetchProject(id: projectID)
            try await reload()
        } catch {
            present(error)
        }
    }

    func focusDuration(of task: TaskItem) -> TimeInterval? {
        statistics?.focusedDurationByTask[task.id]
    }

    /// Keeps the edit toggle reachable while editing, so the list can leave edit mode after its last milestone is deleted.
    func allowsEditing(whileEditing isEditing: Bool) -> Bool {
        isEditing || !milestones.isEmpty
    }

    func newMilestone() -> Milestone {
        Milestone(projectID: projectID, name: "", position: milestones.count)
    }

    func delete(_ task: TaskItem) async {
        do {
            try await deleteTask(id: task.id)
            tasks.removeAll { $0.id == task.id }
            statistics = try await fetchProjectStatistics(projectID: projectID)
        } catch {
            present(error)
        }
    }

    /// Adds the milestone at the end or replaces the stored one with the same id.
    ///
    /// - Returns: The error message, or `nil` once the milestone is stored, so an editor can stay open with its input.
    func save(_ milestone: Milestone) async -> String? {
        guard hasCurrentMilestones else { return String(localized: "project_detail_milestones_unavailable") }
        guard !isSavingMilestones else { return String(localized: "project_detail_milestone_busy") }
        var list = milestones.map(\.milestone)
        if let index = list.firstIndex(where: { $0.id == milestone.id }) {
            list[index] = milestone
        } else {
            list.append(milestone)
        }
        do {
            try await write(list)
            return nil
        } catch {
            return error.localizedDescription
        }
    }

    func setStatus(_ status: MilestoneStatus, of milestone: Milestone) async {
        var updated = milestone
        updated.status = status
        if let message = await save(updated) {
            present(message)
        }
    }

    func moveMilestones(from source: IndexSet, to destination: Int) async {
        guard canEditMilestones else { return }
        let list = milestones.map(\.milestone)
        let moving = source.map { list[$0] }
        var remaining = list.enumerated().filter { !source.contains($0.offset) }.map(\.element)
        let insertion = destination - source.filter { $0 < destination }.count
        remaining.insert(contentsOf: moving, at: insertion)
        do {
            try await write(remaining)
        } catch {
            present(error)
        }
    }

    /// Reloads the stored milestones even when a delete fails, then shows the first error.
    func deleteMilestones(at offsets: IndexSet) async {
        guard canEditMilestones else { return }
        let doomed = offsets.map { milestones[$0].milestone }
        isSavingMilestones = true
        defer { isSavingMilestones = false }
        var failure: Error?
        do {
            for milestone in doomed {
                _ = try await deleteMilestone(milestone)
            }
        } catch {
            failure = error
        }
        do {
            try await reload()
        } catch {
            failure = failure ?? error
        }
        if let failure {
            present(failure)
        }
    }

    private func write(_ list: [Milestone]) async throws {
        isSavingMilestones = true
        defer { isSavingMilestones = false }
        _ = try await saveMilestones(list, projectID: projectID)
        try await reload()
    }

    private func reload() async throws {
        do {
            tasks = try await fetchTasks(projectID: projectID)
            statistics = try await fetchProjectStatistics(projectID: projectID)
            hasCurrentMilestones = true
        } catch {
            hasCurrentMilestones = false
            throw error
        }
    }

    private func present(_ error: Error) {
        present(error.localizedDescription)
    }

    private func present(_ message: String) {
        errorMessage = message
        isShowingError = true
    }
}
