//
//  TaskFormView.swift
//  TaskTrack
//
//  Created by Norman Sánchez on 01/12/26.
//

import Domain
import SwiftUI

struct TaskFormView: View {
    @Environment(AppRouter.self) private var router
    @Environment(\.ttThemeApp) private var theme
    @State private var viewModel: TaskFormViewModel

    init(viewModel: TaskFormViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        Form {
            Section {
                TextField("Task name", text: $viewModel.title)
                    .font(theme.typography.bodyEmphasized)
            }

            Section {
                Picker("Status", selection: $viewModel.status) {
                    ForEach(TaskStatus.allCases) { status in
                        Label(status.title, systemImage: status.systemImage)
                            .tag(status)
                    }
                }
                DatePicker(
                    "Due date",
                    selection: $viewModel.dueDate,
                    displayedComponents: [.date, .hourAndMinute]
                )
            }

            Section {
                Picker("Project", selection: $viewModel.projectID) {
                    ForEach(viewModel.projects) { project in
                        Text("\(project.emoji) \(project.name)")
                            .tag(Optional(project.id))
                    }
                }
                Picker(LocalizedStringKey("task_form_milestone"), selection: $viewModel.milestoneID) {
                    Text(LocalizedStringKey("task_form_milestone_none"))
                        .tag(UUID?.none)
                    ForEach(viewModel.selectableMilestones) { milestone in
                        Text(milestone.name)
                            .tag(Optional(milestone.id))
                    }
                }
                .disabled(viewModel.selectableMilestones.isEmpty)
                Toggle(isOn: $viewModel.isAssigned) {
                    VStack(alignment: .leading, spacing: theme.spacing.xxs) {
                        Text("Assign to")
                        Text(viewModel.assigneeName)
                            .font(theme.typography.footnote)
                            .foregroundStyle(theme.colors.textSecondary)
                    }
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(theme.colors.background)
        .navigationTitle(viewModel.isEditing ? "Edit task" : "New task")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button(viewModel.isEditing ? "Update" : "Save", systemImage: "checkmark", action: save)
                    .disabled(!viewModel.canSave)
            }
        }
        .task { await viewModel.load() }
        .task(id: viewModel.projectID) { await viewModel.loadMilestones() }
        .alert("Couldn't save", isPresented: $viewModel.isShowingError) {
        } message: {
            Text(viewModel.errorMessage)
        }
    }

    private func save() {
        Task {
            if await viewModel.save() {
                router.pop()
            }
        }
    }
}

#Preview {
    NavigationStack {
        TaskFormView(viewModel: ViewModelFactory.preview().makeTaskFormViewModel(taskID: nil, projectID: nil))
    }
    .environment(AppRouter())
    .ttThemed()
}
