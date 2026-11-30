//
//  Shapes.swift
//  TaskTrack
//
//  Created by Norman Sánchez on 29/11/26.
//

import SwiftUI

/**
 * Corner radii and continuous rounded shapes used across the app.
 */
nonisolated struct TTShapes: Sendable {
    let radiusSmall: CGFloat
    let radiusMedium: CGFloat
    let radiusLarge: CGFloat
    let radiusExtraLarge: CGFloat
    let borderWidth: CGFloat

    var small: RoundedRectangle { rounded(radiusSmall) }
    var medium: RoundedRectangle { rounded(radiusMedium) }
    var large: RoundedRectangle { rounded(radiusLarge) }
    var extraLarge: RoundedRectangle { rounded(radiusExtraLarge) }
    var capsule: Capsule { Capsule(style: .continuous) }

    private func rounded(_ radius: CGFloat) -> RoundedRectangle {
        RoundedRectangle(cornerRadius: radius, style: .continuous)
    }
}

nonisolated extension TTShapes {
    static let standard = TTShapes(
        radiusSmall: 8,
        radiusMedium: 14,
        radiusLarge: 22,
        radiusExtraLarge: 32,
        borderWidth: 0.5
    )
}
