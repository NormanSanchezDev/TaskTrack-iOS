import SwiftUI

public struct TTTextModel {
    public var text: String
    public var type: TTTextType
    public var alignment: TextAlignment

    public init(text: String, type: TTTextType, alignment: TextAlignment = .leading) {
        self.text = text
        self.type = type
        self.alignment = alignment
    }
}
