//
//  ProjectFormView.swift
//  TaskTrack
//
//  Created by Norman Sánchez on 01/12/26.
//

import Domain
import Shared
import SwiftUI

/// Form to create or edit a project: name, color and emoji chips.
struct ProjectFormView: View {
    @Environment(AppRouter.self) private var router
    @Environment(\.ttThemeApp) private var theme
    @State private var viewModel: ProjectFormViewModel

    init(viewModel: ProjectFormViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        Form {
            Section {
                TextField("Project name", text: $viewModel.name)
                    .font(theme.typography.bodyEmphasized)
            }

            Section("Color") {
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
