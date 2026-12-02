import SwiftUI

public struct TTPalette: Sendable {
    public var primary: Color
    public var onPrimary: Color
    public var textPrimary: Color
    public var textSecondary: Color
    public var accent: Color
    public var background: Color

    public init(
        primary: Color,
        onPrimary: Color,
        textPrimary: Color,
        textSecondary: Color,
        accent: Color,
        background: Color
    ) {
        self.primary = primary
        self.onPrimary = onPrimary
        self.textPrimary = textPrimary
        self.textSecondary = textSecondary
        self.accent = accent
        self.background = background
    }
}
