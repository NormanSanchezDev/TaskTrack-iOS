//
//  TTColors.swift
//  TaskTrack
//
//  Created by Norman Sánchez on 29/11/26.
//

import SwiftUI

nonisolated struct TTColors: Sendable {
    let primary: Color
    let onPrimary: Color
    let secondary: Color
    let onSecondary: Color
    let background: Color
    let surface: Color
    let surfaceElevated: Color
    let textPrimary: Color
    let textSecondary: Color
    let textTertiary: Color
    let border: Color
    let divider: Color
    let glassTint: Color
    let shadow: Color
}

nonisolated extension TTColors {
    static let light = TTColors(
        primary: TTGrayScale.black,
        onPrimary: TTGrayScale.white,
        secondary: TTGrayScale.gray500,
        onSecondary: TTGrayScale.white,
        background: TTGrayScale.gray50,
        surface: TTGrayScale.white,
        surfaceElevated: TTGrayScale.gray100,
        textPrimary: TTGrayScale.gray900,
        textSecondary: TTGrayScale.gray500,
        textTertiary: TTGrayScale.gray400,
        border: TTGrayScale.black.opacity(0.08),
        divider: TTGrayScale.black.opacity(0.06),
        glassTint: TTGrayScale.white.opacity(0.12),
        shadow: TTGrayScale.black.opacity(0.08)
    )

    static let dark = TTColors(
        primary: TTGrayScale.white,
        onPrimary: TTGrayScale.black,
        secondary: TTGrayScale.gray400,
        onSecondary: TTGrayScale.black,
        background: TTGrayScale.black,
        surface: TTGrayScale.gray900,
        surfaceElevated: TTGrayScale.gray800,
        textPrimary: TTGrayScale.gray50,
        textSecondary: TTGrayScale.gray400,
        textTertiary: TTGrayScale.gray600,
        border: TTGrayScale.white.opacity(0.10),
        divider: TTGrayScale.white.opacity(0.08),
        glassTint: TTGrayScale.black.opacity(0.12),
        shadow: TTGrayScale.black.opacity(0.40)
    )
}
