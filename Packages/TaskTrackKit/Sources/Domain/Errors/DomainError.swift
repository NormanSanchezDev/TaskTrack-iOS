import Foundation

/// Business rule violations raised by use cases.
public enum DomainError: LocalizedError, Equatable {
    case emptyName
    case nameTooLong
    case emptyDescription
    case descriptionTooLong
    case projectNotFound
    case cannotDeleteDefaultProject
    case milestoneNotFound
    case milestoneNotInProject

    public var errorDescription: String? {
        switch self {
        case .emptyName: "Name can't be empty."
        case .nameTooLong: "Name can't be longer than \(ProjectValidation.nameLimit) characters."
        case .emptyDescription: "Description can't be empty."
        case .descriptionTooLong: "Description can't be longer than \(ProjectValidation.descriptionLimit) characters."
        case .projectNotFound: "Project not found."
        case .cannotDeleteDefaultProject: "Inbox can't be deleted."
        case .milestoneNotFound: "Milestone not found."
        case .milestoneNotInProject: "The milestone belongs to another project."
        }
    }
}
