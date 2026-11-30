//
//  TTTheme.swift
//  TaskTrack
//
//  Created by Norman Sánchez on 29/11/26.
//

import SwiftUI

/**
 * Full set of design tokens for one color scheme.
 */
nonisolated struct TTTheme: Sendable {
    let colors: TTColors
    let typography: TTTypography
    let spacing: TTSpacing
    let shapes: TTShapes
}

nonisolated extension TTTheme {
    static let light = TTTheme(
        colors: .light,
        typography: .standard,
        spacing: .standard,
        shapes: .standard
    )

    static let dark = TTTheme(
        colors: .dark,
        typography: .standard,
        spacing: .standard,
        shapes: .standard
    )

    static func resolved(for colorScheme: ColorScheme) -> TTTheme {
        colorScheme == .dark ? .dark : .light
    }
}
