//
//  Home.swift
//  TaskTrack
//
//  Created by Norman Sánchez on 29/11/26.
//

import SwiftUI

/**
 * Home screen: a header card and a two-column grid of feature cards.
 */
struct HomeView: View {

    @Environment(\.ttThemeApp) private var theme
    @State private var viewModel: HomeViewModel

    init(viewModel: HomeViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: theme.spacing.lg) {
                CardView(model: viewModel.uiState.headerTitle)
                LazyVGrid(columns: columns, spacing: theme.spacing.md) {
                    ForEach(viewModel.uiState.options.indices, id: \.self) { index in
                        CardView(model: viewModel.uiState.options[index])
                    }
                }
            }
            .padding(.horizontal, theme.spacing.xl)
            .padding(.vertical, theme.spacing.lg)
        }
        .background(theme.colors.background)
        .navigationTitle("TaskTrack")
    }

    private var columns: [GridItem] {
        [
            GridItem(.flexible(), spacing: theme.spacing.md),
            GridItem(.flexible(), spacing: theme.spacing.md)
        ]
    }
}

#Preview {
    NavigationStack {
        HomeView(viewModel: HomeViewModel(navigate: { _ in }))
    }
    .ttThemed()
}
