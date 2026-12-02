import Foundation

/// Field rules for projects and milestones. Text is trimmed of spaces and newlines and
/// measured in characters as the user sees them.
public enum ProjectValidation {
    nonisolated public static let nameLimit = 100
    nonisolated public static let descriptionLimit = 1000

    public static func trimmed(_ text: String) -> String {
        text.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    public static func nameError(_ name: String) -> DomainError? {
        let name = trimmed(name)
        if name.isEmpty { return .emptyName }
        if name.count > nameLimit { return .nameTooLong }
        return nil
    }

    /// - Parameter isRequired: `false` for the Inbox and for optional milestone descriptions.
    public static func descriptionError(_ details: String, isRequired: Bool) -> DomainError? {
        let details = trimmed(details)
        if details.isEmpty { return isRequired ? .emptyDescription : nil }
        if details.count > descriptionLimit { return .descriptionTooLong }
        return nil
    }

    /// - Returns: The project with trimmed text.
    /// - Throws: The first ``DomainError`` found, checking the name first.
    public static func validated(_ project: Project) throws -> Project {
        if let error = nameError(project.name) ?? descriptionError(project.details, isRequired: !project.isDefault) {
            throw error
        }
        var project = project
        project.name = trimmed(project.name)
        project.details = trimmed(project.details)
        return project
    }

    /// - Returns: The milestone with trimmed text and an empty description stored as `nil`.
    public static func validated(_ milestone: Milestone) throws -> Milestone {
        if let error = nameError(milestone.name) ?? descriptionError(milestone.details ?? "", isRequired: false) {
            throw error
        }
        var milestone = milestone
        milestone.name = trimmed(milestone.name)
        let details = trimmed(milestone.details ?? "")
        milestone.details = details.isEmpty ? nil : details
        return milestone
    }
}
