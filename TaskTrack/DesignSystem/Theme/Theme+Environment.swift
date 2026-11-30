//
//  Theme+Environment.swift
//  TaskTrack
//
//  Created by Norman Sánchez on 29/11/26.
//

import SwiftUI

extension EnvironmentValues {
    @Entry var ttThemeApp: TTTheme = .light
}

/**
 * Resolves the theme from the current color scheme and injects it.
 */
private struct TTThemeProvider: ViewModifier {
    @Environment(\.colorScheme) private var colorScheme

    func body(content: Content) -> some View {
        content.environment(\.ttThemeApp, TTTheme.resolved(for: colorScheme))
    }
}

extension View {
    /**
     * Injects `ttThemeApp` so descendants read it with
     * `@Environment(\.ttThemeApp) private var theme`.
     */
    func ttThemed() -> some View {
        modifier(TTThemeProvider())
    }
}
