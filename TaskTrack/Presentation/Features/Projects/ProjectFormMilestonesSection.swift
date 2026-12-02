import Domain
import SwiftUI

/// Milestones added while creating a project, kept in insertion order until the project is saved.
struct ProjectFormMilestonesSection: View {
    @Environment(\.ttThemeApp) private var theme
    @Binding var draft: MilestoneDraft

    let milestones: [Milestone]
    let errorMessage: String?
    let canAdd: Bool
    let add: () -> Void
    let remove: (IndexSet) -> Void

    var body: some View {
        Section {
            ForEach(milestones) { milestone in
                MilestoneDraftRow(milestone: milestone)
            }
            .onDelete(perform: remove)

            TextField(LocalizedStringKey("project_form_milestone_name"), text: $draft.name)
                .font(theme.typography.body)
            TextField(LocalizedStringKey("project_form_milestone_description"), text: $draft.details, axis: .vertical)
                .font(theme.typography.body)
                .lineLimit(1...4)
            Toggle(LocalizedStringKey("project_form_milestone_has_due_date"), isOn: $draft.hasDueDate.animation())
            if draft.hasDueDate {
                DatePicker(LocalizedStringKey("project_form_milestone_due_date"), selection: $draft.dueDate, displayedComponents: .date)
            }
            Button(LocalizedStringKey("project_form_add_milestone"), systemImage: "plus.circle", action: add)
                .disabled(!canAdd)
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
}

#Preview {
    Form {
        ProjectFormMilestonesSection(
            draft: .constant(MilestoneDraft(details: "Notes without a name")),
            milestones: [Milestone(projectID: UUID(), name: "Beta", details: "Public beta", dueDate: .now)],
            errorMessage: DomainError.emptyName.localizedDescription,
            canAdd: false,
            add: {},
            remove: { _ in }
        )
    }
    .ttThemed()
}
