import SwiftUI

public struct TTTextStyle: Sendable {
    public var font: Font
    public var weight: Font.Weight

    public init(font: Font, weight: Font.Weight) {
        self.font = font
        self.weight = weight
    }
}
