//
//  Home.swift
//  TaskTrack
//
//  Created by Norman Sánchez on 29/11/26.
//

import SwiftUI

public struct HomeView: View {
    
    @Environment(\.ttThemeApp) private var theme
    @State private var viewModel: HomeViewModel
    
    public init(viewModel: HomeViewModel) {
        _viewModel = State(initialValue: viewModel)
    }
    
    public var body: some View {
        VStack(alignment: .leading) {
            CardView(model: viewModel.uiState.headerTitle)
            HStack {
                CardView(model: viewModel.uiState.options[0])
                CardView(model: viewModel.uiState.options[1])
            }
            HStack {
                CardView(model: viewModel.uiState.options[2])
                CardView(model: viewModel.uiState.options[3])
            }
        }.padding(.horizontal, 20)

    }
}

#Preview {
    HomeView(viewModel: HomeViewModel())
}
