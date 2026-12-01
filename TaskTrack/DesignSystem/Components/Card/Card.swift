//
//  Card.swift
//  TaskTrack
//
//  Created by Norman Sánchez on 30/11/26.
//

import SwiftUI

/**
 * Content shown by a `CardView`.
 */
public struct CardModel {

    var title: LocalizedStringKey
    var body: LocalizedStringKey
    var leadingIcon: String?
    var action: () -> Void

    public init() {
        self.title = ""
        self.body = ""
        self.action = {}
    }

    public init(
        title: LocalizedStringKey,
        body: LocalizedStringKey,
        leadingIcon: String? = nil,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.body = body
        self.leadingIcon = leadingIcon
        self.action = action
    }
}

/**
 * Card with a themed Liquid Glass surface, a title and a supporting body text.
 */
public struct CardView: View {

    @Environment(\.ttThemeApp) private var theme

    public var model: CardModel

    public init(model: CardModel) {
        self.model = model
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.xs) {
            HStack {
                if model.leadingIcon != nil {
                    Image(systemName: model.leadingIcon!)
                }
                Text(model.title)
                    .font(theme.typography.headline)
                    .foregroundStyle(theme.colors.textPrimary)
            }
            .padding(.bottom, 12)
            Text(model.body)
                .font(theme.typography.subheadline)
                .foregroundStyle(theme.colors.textSecondary)
        }
        .frame(maxWidth: .infinity, minHeight: 100, alignment: .leading)
        
        .padding(theme.spacing.lg)
        .ttGlass(in: theme.shapes.large)
        .onTapGesture {
            model.action()
        }
    }
}

/**
 * Preview screen with shapes behind the cards so the glass refraction is visible.
 */
private struct CardPreviewScreen: View {

    @Environment(\.ttThemeApp) private var theme

    var body: some View {
        VStack(spacing: theme.spacing.lg) {
            CardView(model: CardModel(title: "Diseño", body: "Revisar componentes del Design System", action: {
                
            }))
            CardView(model: CardModel(title: "Watch", body: "Probar el selector de fecha", action: {
                
            }))
        }
        .padding(theme.spacing.xl)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(backdrop)
    }

    private var backdrop: some View {
        ZStack {
            theme.colors.background
            VStack(spacing: theme.spacing.xl) {
                Circle()
                    .fill(theme.colors.primary)
                    .frame(width: theme.spacing.xxxl * 3)
                Capsule()
                    .fill(theme.colors.secondary)
                    .frame(width: theme.spacing.xxxl * 4, height: theme.spacing.xxxl)
            }
        }
        .ignoresSafeArea()
    }
}

#Preview("Light") {
    CardPreviewScreen()
        .ttThemed()
}

#Preview("Dark") {
    CardPreviewScreen()
        .ttThemed()
        .preferredColorScheme(.dark)
}
