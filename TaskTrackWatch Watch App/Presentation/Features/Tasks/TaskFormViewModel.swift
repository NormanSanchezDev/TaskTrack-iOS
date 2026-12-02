import Domain
import Foundation

@Observable
final class TaskFormViewModel {
    var title = ""
    var status: TaskStatus = .todo
    var dueDate: Date = .now
    var isAssigned = true
    var projectID: UUID?
    var isShowingError = false
    private(set) var projects: [Project] = []
    private(set) var isSaving = false
    private(set) var errorMessage = ""

    let assigneeName = Assignee.defaultName

    var isEditing: Bool { taskID != nil }

    var canSave: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && projectID != nil && !isSaving
    }

    private let taskID: UUID?
    private let initialProjectID: UUID?
    private let fetchTask: any FetchTaskUseCase
    private let fetchProjects: any FetchProjectsUseCase
    private let ensureDefaultProject: any EnsureDefaultProjectUseCase
    private let saveTask: any SaveTaskUseCase
    private var existing: TaskItem?
    private var hasLoaded = false

    init(
        taskID: UUID?,
        initialProjectID: UUID?,
        fetchTask: any FetchTaskUseCase,
        fetchProjects: any FetchProjectsUseCase,
        ensureDefaultProject: any EnsureDefaultProjectUseCase,
        saveTask: any SaveTaskUseCase
    ) {
        self.taskID = taskID
        self.initialProjectID = initialProjectID
        self.fetchTask = fetchTask
        self.fetchProjects = fetchProjects
        self.ensureDefaultProject = ensureDefaultProject
        self.saveTask = saveTask
    }

    /// Loads once. Pickers push sub-screens on watchOS, so `.task` runs again
    /// when returning and must not reset what the user already entered.
    func load() async {
        guard !hasLoaded else { return }
        hasLoaded = true
        do {
            let inbox = try await ensureDefaultProject()
            projects = try await fetchProjects()
            if let taskID, let task = try await fetchTask(id: taskID) {
                apply(task)
            } else {
                projectID = initialProjectID ?? inbox.id
            }
        } catch {
            present(error)
        }
    }

    /// Starts from the stored task, so its milestone and other fields this form doesn't show are kept.
    func save() async -> Bool {
        guard let projectID, !isSaving else { return false }
        isSaving = true
        defer { isSaving = false }
        var task = existing ?? TaskItem(id: taskID ?? UUID(), title: title, projectID: projectID)
        task.title = title
        task.status = status
        task.dueDate = dueDate
        task.assignee = isAssigned ? assigneeName : nil
        if task.projectID != projectID {
            task.milestoneID = nil
        }
        task.projectID = projectID
        do {
            try await saveTask(task)
            return true
        } catch {
            present(error)
            return false
        }
    }

    private func apply(_ task: TaskItem) {
        title = task.title
        status = task.status
        dueDate = task.dueDate
        isAssigned = task.assignee != nil
        projectID = task.projectID
        existing = task
    }

    private func present(_ error: Error) {
        errorMessage = error.localizedDescription
        isShowingError = true
    }
}
