//
//  Glass.swift
//  TaskTrack
//
//  Created by Norman Sánchez on 29/11/26.
//

import SwiftUI

/// Applies a Liquid Glass surface tinted with the current theme.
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
    /// Wraps the view in a Liquid Glass surface tinted with the current theme.
    ///
    /// - Parameters:
    ///   - shape: The shape the glass is clipped to.
    ///   - interactive: Pass `true` so the glass reacts to touches, as on buttons.
    /// - Returns: The view on a themed glass surface.
    func ttGlass<S: Shape>(in shape: S, interactive: Bool = false) -> some View {
        modifier(TTGlassModifier(shape: shape, isInteractive: interactive))
    }
}
