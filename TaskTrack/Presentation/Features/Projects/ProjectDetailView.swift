//
//  ProjectDetailView.swift
//  TaskTrack
//
//  Created by Norman Sánchez on 01/12/26.
//

import Domain
import Shared
import SwiftUI

/// One project: its purpose, progress, milestones and tasks, with shortcuts to edit it and add tasks.
struct ProjectDetailView: View {
    @Environment(AppRouter.self) private var router
    @Environment(\.ttThemeApp) private var theme
    @State private var viewModel: ProjectDetailViewModel
    @State private var editingMilestone: Milestone?
    @State private var editMode: EditMode = .inactive

    init(viewModel: ProjectDetailViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        List {
            if let project = viewModel.project {
                ProjectDetailHeader(project: project)
            }
            if let statistics = viewModel.statistics {
                ProjectStatisticsSection(statistics: statistics, tint: tint)
            }
            milestonesSection
            Section(LocalizedStringKey("project_detail_title_tasks")) {
                TaskRows(
                    tasks: viewModel.tasks,
                    project: { _ in viewModel.project },
                    focusDuration: viewModel.focusDuration,
                    onDelete: delete
                )
                if viewModel.tasks.isEmpty && !viewModel.isLoading {
                    Text(LocalizedStringKey("project_detail_no_tasks"))
                        .font(theme.typography.callout)
                        .foregroundStyle(theme.colors.textSecondary)
                }
            }
        }
        .environment(\.editMode, $editMode)
        .onChange(of: viewModel.milestones.isEmpty) { _, isEmpty in
            if isEmpty {
                editMode = .inactive
            }
        }
        .scrollContentBackground(.hidden)
        .background(theme.colors.background)
        .navigationTitle(title)
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                Button(editMode.isEditing ? "Done" : "Edit", action: toggleEditMode)
                    .disabled(!viewModel.allowsEditing(whileEditing: editMode.isEditing))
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
        .sheet(item: $editingMilestone) { milestone in
            NavigationStack {
                MilestoneEditorView(
                    milestone: milestone,
                    isNew: !viewModel.milestones.contains { $0.id == milestone.id },
                    save: viewModel.save
                )
            }
        }
        .alert("Something went wrong", isPresented: $viewModel.isShowingError) {
        } message: {
            Text(viewModel.errorMessage)
        }
    }

    private var milestonesSection: some View {
        Section {
            ForEach(viewModel.milestones) { statistics in
                MilestoneRow(statistics: statistics, tint: tint) { status in
                    Task { await viewModel.setStatus(status, of: statistics.milestone) }
                }
                .contentShape(.rect)
                .onTapGesture { editingMilestone = statistics.milestone }
                .accessibilityAction(named: Text(LocalizedStringKey("project_detail_edit_milestone"))) {
                    editingMilestone = statistics.milestone
                }
            }
            .onMove { source, destination in
                Task { await viewModel.moveMilestones(from: source, to: destination) }
            }
            .onDelete { offsets in
                Task { await viewModel.deleteMilestones(at: offsets) }
            }
            Button(LocalizedStringKey("project_detail_add_milestone"), systemImage: "flag.badge.plus") {
                editingMilestone = viewModel.newMilestone()
            }
            .disabled(!viewModel.canEditMilestones)
        } header: {
            Text(LocalizedStringKey("project_detail_title_milestones"))
        }
    }

    private var tint: Color {
        viewModel.project.map { Color(hex: $0.colorHex) } ?? theme.colors.primary
    }

    private var title: String {
        guard let project = viewModel.project else { return "Project" }
        return "\(project.emoji) \(project.name)"
    }

    private func toggleEditMode() {
        withAnimation {
            editMode = editMode.isEditing ? .inactive : .active
        }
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
