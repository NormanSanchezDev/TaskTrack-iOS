import Foundation

public struct Project: Identifiable, Equatable, Hashable, Sendable {
    public static let inboxName = "Inbox"

    public let id: UUID
    public var name: String
    /// Purpose of the project. Empty for projects created before descriptions existed, until edited.
    public var details: String
    public var colorHex: String
    public var emoji: String
    public let isDefault: Bool
    public let createdAt: Date
    public var updatedAt: Date

    /// - Parameter updatedAt: Defaults to `createdAt`.
    public init(
        id: UUID = UUID(),
        name: String,
        details: String = "",
        colorHex: String = ProjectColor.all[0],
        emoji: String = ProjectEmoji.defaultValue,
        isDefault: Bool = false,
        createdAt: Date = .now,
        updatedAt: Date? = nil
    ) {
        self.id = id
        self.name = name
        self.details = details
        self.colorHex = colorHex
        self.emoji = emoji
        self.isDefault = isDefault
        self.createdAt = createdAt
        self.updatedAt = updatedAt ?? createdAt
    }
}
