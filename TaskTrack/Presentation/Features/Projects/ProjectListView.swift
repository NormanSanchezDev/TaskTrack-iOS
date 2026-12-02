//
//  ProjectListView.swift
//  TaskTrack
//
//  Created by Norman Sánchez on 01/12/26.
//

import Domain
import SwiftUI

/// All projects. Swipe to edit or delete; the default project can't be deleted.
struct ProjectListView: View {
    @Environment(AppRouter.self) private var router
    @Environment(\.ttThemeApp) private var theme
    @State private var viewModel: ProjectListViewModel

    init(viewModel: ProjectListViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        List {
            ForEach(viewModel.summaries) { summary in
                NavigationLink(value: AppRoute.projectDetail(projectID: summary.id)) {
                    ProjectRow(summary: summary)
                }
                .swipeActions(edge: .leading) {
                    Button("Edit", systemImage: "pencil") {
                        router.push(.projectForm(projectID: summary.id))
                    }
                }
                .swipeActions(edge: .trailing) {
                    if !summary.project.isDefault {
                        Button("Delete", systemImage: "trash", role: .destructive) {
                            viewModel.requestDeletion(of: summary)
                        }
                    }
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(theme.colors.background)
        .confirmationDialog(
            "Delete project?",
            isPresented: $viewModel.isConfirmingDeletion,
            titleVisibility: .visible,
            presenting: viewModel.pendingDeletion
        ) { summary in
            Button("Delete \(summary.project.name)", role: .destructive, action: confirmDeletion)
        } message: { summary in
            Text("Its \(summary.taskCount) tasks will be deleted too.")
        }
        .navigationTitle("Projects")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Add project", systemImage: "plus") {
                    router.push(.projectForm(projectID: nil))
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

    private func confirmDeletion() {
        Task { await viewModel.confirmDeletion() }
    }
}

#Preview {
    NavigationStack {
        ProjectListView(viewModel: ViewModelFactory.preview().makeProjectListViewModel())
    }
    .environment(AppRouter())
    .ttThemed()
}
