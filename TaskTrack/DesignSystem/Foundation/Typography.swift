//
//  Typography.swift
//  TaskTrack
//
//  Created by Norman Sánchez on 29/11/26.
//

import SwiftUI

/**
 * Type scale built on the system font so it follows Dynamic Type.
 */
nonisolated struct TTTypography: Sendable {
    let largeTitle: Font
    let title: Font
    let title2: Font
    let headline: Font
    let body: Font
    let bodyEmphasized: Font
    let callout: Font
    let subheadline: Font
    let footnote: Font
    let caption: Font
    let monospacedNumber: Font
}

nonisolated extension TTTypography {
    static let standard = TTTypography(
        largeTitle: .system(.largeTitle, weight: .bold),
        title: .system(.title, weight: .semibold),
        title2: .system(.title2, weight: .semibold),
        headline: .system(.headline, weight: .semibold),
        body: .system(.body),
        bodyEmphasized: .system(.body, weight: .medium),
        callout: .system(.callout),
        subheadline: .system(.subheadline),
        footnote: .system(.footnote),
        caption: .system(.caption, weight: .medium),
        monospacedNumber: .system(.body, design: .rounded, weight: .medium).monospacedDigit()
    )
}
