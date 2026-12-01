//
//  Home.swift
//  TaskTrack
//
//  Created by Norman Sánchez on 29/11/26.
//

import SwiftUI

public struct HomeView: View {
    
    @Environment(\.ttThemeApp) private var theme
    
    public var body: some View {
        VStack {
            Text("Hola Norman, ¡bienvenido a TaskTrack!")
                .font(Font.largeTitle.weight(.bold))
                .fontWeight(Font.Weight.bold)
                .foregroundColor(theme.colors.primary)
        
        }
    }
}

#Preview {
    HomeView()
}
