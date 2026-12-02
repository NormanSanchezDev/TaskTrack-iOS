import Foundation

/// Explicit state set by the user. Never derived from task progress or focused time.
public enum MilestoneStatus: String, Codable, Sendable, CaseIterable, Identifiable {
    case pending
    case inProgress
    case completed
    case canceled

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .pending: "Pending"
        case .inProgress: "In progress"
        case .completed: "Completed"
        case .canceled: "Canceled"
        }
    }

    public var systemImage: String {
        switch self {
        case .pending: "circle.dashed"
        case .inProgress: "circle.lefthalf.filled"
        case .completed: "flag.checkered"
        case .canceled: "xmark.circle"
        }
    }
}
