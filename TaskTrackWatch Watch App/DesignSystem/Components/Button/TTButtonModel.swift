import SwiftUI

public struct TTButtonModel {
    public var action: () -> Void
    public var trailingIcon: String?
    public var text: String
    public var type: TTButtonType

    public init(
        text: String,
        trailingIcon: String? = nil,
        type: TTButtonType = .filled,
        action: @escaping () -> Void
    ) {
        self.action = action
        self.trailingIcon = trailingIcon
        self.type = type
        self.text = text
    }
}
