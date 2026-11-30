//
//  Glass.swift
//  TaskTrack
//
//  Created by Norman Sánchez on 29/11/26.
//

import SwiftUI

/**
 * Applies a Liquid Glass surface tinted with the current theme.
 */
private struct TTGlassModifier<S: Shape>: ViewModifier {
    @Environment(\.ttThemeApp) private var theme

    let shape: S
    let isInteractive: Bool

    func body(content: Content) -> some View {
        content.glassEffect(
            .regular.tint(theme.colors.glassTint).interactive(isInteractive),
            in: shape
        )
    }
}

extension View {
    /**
     * Wraps the view in a themed Liquid Glass surface clipped to `shape`.
     */
    func ttGlass<S: Shape>(in shape: S, interactive: Bool = false) -> some View {
        modifier(TTGlassModifier(shape: shape, isInteractive: interactive))
    }
}
