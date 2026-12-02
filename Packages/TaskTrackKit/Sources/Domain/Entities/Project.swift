import Foundation

public struct Project: Identifiable, Equatable, Hashable, Sendable {
    public static let inboxName = "Inbox"

    public let id: UUID
    public var name: String
    public var colorHex: String
    public var emoji: String
    public let isDefault: Bool
    public let createdAt: Date

    public init(
        id: UUID = UUID(),
        name: String,
        colorHex: String = ProjectColor.all[0],
        emoji: String = ProjectEmoji.defaultValue,
        isDefault: Bool = false,
        createdAt: Date = .now
    ) {
        self.id = id
        self.name = name
        self.colorHex = colorHex
        self.emoji = emoji
        self.isDefault = isDefault
        self.createdAt = createdAt
    }
}
