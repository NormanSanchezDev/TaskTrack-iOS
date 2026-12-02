//
//  TTProgressRing.swift
//  TaskTrack
//
//  Created by Norman Sánchez on 01/12/26.
//

import SwiftUI

/// Circular progress indicator: a border-colored track with a primary arc on top.
struct TTProgressRing: View {
    /// Completed fraction, from `0` to `1`. Values outside that range are clamped.
    let progress: Double

    @Environment(\.ttThemeApp) private var theme

    var body: some View {
        ZStack {
            Circle()
                .stroke(theme.colors.border, lineWidth: theme.spacing.md)
            Circle()
                .trim(from: 0, to: min(max(progress, 0), 1))
                .stroke(theme.colors.primary, style: StrokeStyle(lineWidth: theme.spacing.md, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.linear(duration: 1), value: progress)
        }
        .accessibilityElement()
        .accessibilityValue(Text(progress, format: .percent.precision(.fractionLength(0))))
    }
}

#Preview {
    TTProgressRing(progress: 0.35)
        .padding()
        .ttThemed()
}
