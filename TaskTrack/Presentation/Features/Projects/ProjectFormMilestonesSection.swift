import Domain
import SwiftUI

/// Milestones added while creating a project, kept in insertion order until the project is saved.
struct ProjectFormMilestonesSection: View {
    @Environment(\.ttThemeApp) private var theme
    @State private var name = ""
    @State private var details = ""
    @State private var hasDueDate = false
    @State private var dueDate = Date.now
    @State private var errorMessage: String?

    let milestones: [Milestone]
    /// Returns the validation message, or `nil` when the milestone was added.
    let add: (_ name: String, _ details: String, _ dueDate: Date?) -> String?
    let remove: (IndexSet) -> Void

    var body: some View {
        Section {
            ForEach(milestones) { milestone in
                MilestoneDraftRow(milestone: milestone)
            }
            .onDelete(perform: remove)

            TextField(LocalizedStringKey("project_form_milestone_name"), text: $name)
                .font(theme.typography.body)
            TextField(LocalizedStringKey("project_form_milestone_description"), text: $details, axis: .vertical)
                .font(theme.typography.body)
                .lineLimit(1...4)
            Toggle(LocalizedStringKey("project_form_milestone_has_due_date"), isOn: $hasDueDate.animation())
            if hasDueDate {
                DatePicker(LocalizedStringKey("project_form_milestone_due_date"), selection: $dueDate, displayedComponents: .date)
            }
            Button(LocalizedStringKey("project_form_add_milestone"), systemImage: "plus.circle", action: addDraft)
                .disabled(ProjectValidation.trimmed(name).isEmpty)
        } header: {
            Text(LocalizedStringKey("project_form_title_milestones"))
        } footer: {
            if let errorMessage {
                Label {
                    Text(verbatim: errorMessage)
                } icon: {
                    Image(systemName: "exclamationmark.circle.fill")
                }
                .foregroundStyle(theme.colors.textPrimary)
            } else {
                Text(LocalizedStringKey("project_form_milestones_footer"))
            }
        }
    }

    private func addDraft() {
        errorMessage = add(name, details, hasDueDate ? dueDate : nil)
        guard errorMessage == nil else { return }
        name = ""
        details = ""
        hasDueDate = false
    }
}

#Preview {
    Form {
        ProjectFormMilestonesSection(
            milestones: [Milestone(projectID: UUID(), name: "Beta", details: "Public beta", dueDate: .now)],
            add: { _, _, _ in nil },
            remove: { _ in }
        )
    }
    .ttThemed()
}
