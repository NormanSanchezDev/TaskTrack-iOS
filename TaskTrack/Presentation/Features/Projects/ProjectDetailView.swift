//
//  ProjectDetailView.swift
//  TaskTrack
//
//  Created by Norman Sánchez on 01/12/26.
//

import Domain
import SwiftUI

/// Tasks of one project, with shortcuts to edit the project and add a task to it.
struct ProjectDetailView: View {
    @Environment(AppRouter.self) private var router
    @Environment(\.ttThemeApp) private var theme
    @State private var viewModel: ProjectDetailViewModel

    init(viewModel: ProjectDetailViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        List {
            TaskRows(
                tasks: viewModel.tasks,
                project: { _ in viewModel.project },
                onDelete: delete
            )
        }
        .scrollContentBackground(.hidden)
        .background(theme.colors.background)
        .overlay {
            if viewModel.tasks.isEmpty && !viewModel.isLoading {
                ContentUnavailableView(
                    "No tasks",
                    systemImage: "checklist",
                    description: Text("Tap + to add one")
                )
            }
        }
        .navigationTitle(title)
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                Button("Edit project", systemImage: "pencil") {
                    router.push(.projectForm(projectID: viewModel.projectID))
                }
                Button("Add task", systemImage: "plus") {
                    router.push(.taskForm(taskID: nil, projectID: viewModel.projectID))
                }
            }
        }
        .task { await viewModel.load() }
        .refreshable { await viewModel.load() }
        .alert("Something went wrong", isPresented: $viewModel.isShowingError) {
        } message: {
            Text(viewModel.errorMessage)
        }
    }

    private var title: String {
        guard let project = viewModel.project else { return "Project" }
        return "\(project.emoji) \(project.name)"
    }

    private func delete(_ task: TaskItem) {
        Task { await viewModel.delete(task) }
    }
}

#Preview {
    NavigationStack {
        ProjectDetailView(viewModel: ViewModelFactory.preview().makeProjectDetailViewModel(projectID: UUID()))
    }
    .environment(AppRouter())
    .ttThemed()
}
