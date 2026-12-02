import Domain
import Foundation

/// Milestone being typed in the project form before it's added to the list.
struct MilestoneDraft: Equatable {
    var name = ""
    var details = ""
    var hasDueDate = false
    var dueDate = Date.now

    var hasText: Bool {
        !ProjectValidation.trimmed(name).isEmpty || !ProjectValidation.trimmed(details).isEmpty
    }

    /// `nil` while the draft is blank, so an untouched draft never blocks saving.
    var error: DomainError? {
        guard hasText else { return nil }
        return ProjectValidation.nameError(name) ?? ProjectValidation.descriptionError(details, isRequired: false)
    }
}
