import Domain
import SwiftUI

/// Sheet to add or edit a milestone. It closes only once the milestone is stored and keeps the input if saving fails.
struct MilestoneEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.ttThemeApp) private var theme
    @State private var milestone: Milestone
    @State private var details: String
    @State private var hasDueDate: Bool
    @State private var dueDate: Date
    @State private var errorMessage: String?
    @State private var isSaving = false

    private let isNew: Bool
    /// Returns the error message, or `nil` once the milestone is stored.
    private let save: (Milestone) async -> String?

    init(milestone: Milestone, isNew: Bool, save: @escaping (Milestone) async -> String?) {
        _milestone = State(initialValue: milestone)
        _details = State(initialValue: milestone.details ?? "")
        _hasDueDate = State(initialValue: milestone.dueDate != nil)
        _dueDate = State(initialValue: milestone.dueDate ?? .now)
        self.isNew = isNew
        self.save = save
    }

    var body: some View {
        Form {
            Section {
                TextField(LocalizedStringKey("project_form_milestone_name"), text: $milestone.name)
                    .font(theme.typography.bodyEmphasized)
                TextField(LocalizedStringKey("project_form_milestone_description"), text: $details, axis: .vertical)
                    .font(theme.typography.body)
                    .lineLimit(2...6)
            } footer: {
                if let errorMessage {
                    Label {
                        Text(verbatim: errorMessage)
                    } icon: {
                        Image(systemName: "exclamationmark.circle.fill")
                    }
                    .foregroundStyle(theme.colors.textPrimary)
                }
            }
            Section {
                Toggle(LocalizedStringKey("project_form_milestone_has_due_date"), isOn: $hasDueDate.animation())
                if hasDueDate {
                    DatePicker(LocalizedStringKey("project_form_milestone_due_date"), selection: $dueDate, displayedComponents: .date)
                }
                Picker(LocalizedStringKey("project_detail_milestone_status"), selection: $milestone.status) {
                    ForEach(MilestoneStatus.allCases) { status in
                        Label(LocalizedStringKey(status.title), systemImage: status.systemImage).tag(status)
                    }
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(theme.colors.background)
        .navigationTitle(LocalizedStringKey(isNew ? "milestone_editor_title_new" : "milestone_editor_title_edit"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel", systemImage: "xmark") { dismiss() }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button("Save", systemImage: "checkmark", action: submit)
                    .disabled(isSaving || ProjectValidation.trimmed(milestone.name).isEmpty)
            }
        }
        .interactiveDismissDisabled(isSaving)
    }

    private func submit() {
        var edited = milestone
        edited.details = details
        edited.dueDate = hasDueDate ? dueDate : nil
        isSaving = true
        Task {
            errorMessage = await save(edited)
            isSaving = false
            if errorMessage == nil {
                dismiss()
            }
        }
    }
}

#Preview {
    NavigationStack {
        MilestoneEditorView(milestone: Milestone(projectID: UUID(), name: "Beta"), isNew: true) { _ in nil }
    }
    .ttThemed()
}
