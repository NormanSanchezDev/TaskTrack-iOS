import SwiftUI

public struct TTTypography: Sendable {
    public var title: TTTextStyle
    public var description: TTTextStyle
    public var body: TTTextStyle
    public var caption: TTTextStyle

    public init(title: TTTextStyle, description: TTTextStyle, body: TTTextStyle, caption: TTTextStyle) {
        self.title = title
        self.description = description
        self.body = body
        self.caption = caption
    }

    public func style(for type: TTTextType) -> TTTextStyle {
        switch type {
        case .title: title
        case .description: description
        case .body: body
        case .caption: caption
        }
    }
}
