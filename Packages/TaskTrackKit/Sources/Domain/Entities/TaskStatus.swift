import Foundation

public enum TaskStatus: String, CaseIterable, Identifiable, Sendable {
    case backlog
    case todo
    case inProgress
    case review
    case done

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .backlog: "Backlog"
        case .todo: "To do"
        case .inProgress: "In progress"
        case .review: "Review"
        case .done: "Done"
        }
    }

    public var systemImage: String {
        switch self {
        case .backlog: "tray"
        case .todo: "circle"
        case .inProgress: "circle.lefthalf.filled"
        case .review: "eye"
        case .done: "checkmark.circle.fill"
        }
    }
}
