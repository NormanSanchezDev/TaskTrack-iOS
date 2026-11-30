//
//  Spacing.swift
//  TaskTrack
//
//  Created by Norman Sánchez on 29/11/26.
//

import SwiftUI

/**
 * Spacing scale on a 4 pt grid.
 */
nonisolated struct TTSpacing: Sendable {
    let xxs: CGFloat
    let xs: CGFloat
    let sm: CGFloat
    let md: CGFloat
    let lg: CGFloat
    let xl: CGFloat
    let xxl: CGFloat
    let xxxl: CGFloat
}

nonisolated extension TTSpacing {
    static let standard = TTSpacing(
        xxs: 2,
        xs: 4,
        sm: 8,
        md: 12,
        lg: 16,
        xl: 24,
        xxl: 32,
        xxxl: 48
    )
}
