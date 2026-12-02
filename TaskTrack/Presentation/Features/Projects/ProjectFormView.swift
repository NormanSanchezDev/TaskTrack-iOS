//
//  ProjectFormView.swift
//  TaskTrack
//
//  Created by Norman Sánchez on 01/12/26.
//

import Domain
import Shared
import SwiftUI

/// Form to create or edit a project: name, description, color and emoji chips, plus first milestones when creating.
struct ProjectFormView: View {
    @Environment(AppRouter.self) private var router
    @Environment(\.ttThemeApp) private var theme
    @State private var viewModel: ProjectFormViewModel

    init(viewModel: ProjectFormViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        contentForm()
    }
    
    private func contentForm() -> some View {
        Form {
            Section {
                TextField(
                    LocalizedStringKey("project_form_project_name"),
                    text: $viewModel.name
                ).font(theme.typography.bodyEmphasized)
            } footer: {
                fieldFooter(error: viewModel.nameError, count: viewModel.nameCount, limit: viewModel.nameLimit)
            }

            Section {
                TextField(
                    LocalizedStringKey("project_form_project_description"),
                    text: $viewModel.details,
                    axis: .vertical
                )
                .font(theme.typography.body)
                .lineLimit(3...8)
            } header: {
                Text(LocalizedStringKey("project_form_title_description"))
            } footer: {
                fieldFooter(error: viewModel.detailsError, count: viewModel.detailsCount, limit: viewModel.detailsLimit)
            }

            Section(
                LocalizedStringKey("project_form_title_color_selectable")
            ) {
                LazyVGrid(columns: columns, spacing: theme.spacing.md) {
                    ForEach(ProjectColor.all, id: \.self) { hex in
                        colorChip(hex)
                    }
                }
                .padding(.vertical, theme.spacing.sm)
            }

            Section("Emoji") {
                LazyVGrid(columns: columns, spacing: theme.spacing.md) {
                    ForEach(ProjectEmoji.all, id: \.self) { emoji in
                        emojiChip(emoji)
                    }
                }
                .padding(.vertical, theme.spacing.sm)
            }

            if viewModel.canAddMilestones {
                ProjectFormMilestonesSection(
                    draft: $viewModel.milestoneDraft,
                    milestones: viewModel.milestones,
                    errorMessage: viewModel.milestoneDraftError,
                    canAdd: viewModel.canAddMilestoneDraft,
                    add: viewModel.addMilestoneDraft,
                    remove: viewModel.removeMilestones
                )
            }
        }
        .scrollContentBackground(.hidden)
        .background(theme.colors.background)
        .navigationTitle(viewModel.isEditing ? "Edit project" : "New project")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button(viewModel.isEditing ? "Update" : "Save", systemImage: "checkmark", action: save)
                    .disabled(!viewModel.canSave)
            }
        }
        .task { await viewModel.load() }
        .alert("Couldn't save", isPresented: $viewModel.isShowingError) {
        } message: {
            Text(viewModel.errorMessage)
        }
    }

    private func fieldFooter(error: String?, count: Int, limit: Int) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: theme.spacing.sm) {
            if let error {
                Label {
                    Text(verbatim: error)
                } icon: {
                    Image(systemName: "exclamationmark.circle.fill")
                }
                .foregroundStyle(theme.colors.textPrimary)
            }
            Spacer(minLength: theme.spacing.sm)
            Text(verbatim: "\(count)/\(limit)")
                .font(theme.typography.monospacedNumber)
                .foregroundStyle(count > limit ? theme.colors.textPrimary : theme.colors.textSecondary)
                .accessibilityLabel(Text("project_form_character_count \(count) \(limit)"))
        }
        .font(theme.typography.footnote)
    }

    private var columns: [GridItem] {
        [GridItem(.adaptive(minimum: theme.spacing.xxxl), spacing: theme.spacing.md)]
    }

    private func colorChip(_ hex: String) -> some View {
        let isSelected = viewModel.colorHex == hex
        return Button {
            viewModel.colorHex = hex
        } label: {
            Circle()
                .fill(Color(hex: hex))
                .frame(width: theme.spacing.xxl, height: theme.spacing.xxl)
                .padding(theme.spacing.xs)
                .overlay {
                    Circle()
                        .stroke(isSelected ? theme.colors.primary : .clear, lineWidth: theme.spacing.xxs)
                }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(ProjectColor.name(for: hex))
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private func emojiChip(_ emoji: String) -> some View {
        let isSelected = viewModel.emoji == emoji
        return Button {
            viewModel.emoji = emoji
        } label: {
            Text(emoji)
                .font(theme.typography.title2)
                .frame(width: theme.spacing.xxxl, height: theme.spacing.xxxl)
                .background(isSelected ? theme.colors.surfaceElevated : .clear, in: theme.shapes.medium)
                .overlay {
                    theme.shapes.medium
                        .stroke(isSelected ? theme.colors.primary : .clear, lineWidth: theme.spacing.xxs)
                }
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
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
        ProjectFormView(viewModel: ViewModelFactory.preview().makeProjectFormViewModel(projectID: nil))
    }
    .environment(AppRouter())
    .ttThemed()
}
