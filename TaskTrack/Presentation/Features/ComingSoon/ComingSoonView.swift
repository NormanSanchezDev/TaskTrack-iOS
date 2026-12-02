//
//  ComingSoonView.swift
//  TaskTrack
//
//  Created by Norman Sánchez on 01/12/26.
//

import SwiftUI

/**
 * Placeholder for features that are not built yet.
 */
struct ComingSoonView: View {
    let title: LocalizedStringKey
    let systemImage: String

    var body: some View {
        ContentUnavailableView {
            Label("Coming Soon", systemImage: systemImage)
        } description: {
            Text("This feature is on its way.")
        }
        .navigationTitle(title)
    }
}

#Preview {
    NavigationStack {
        ComingSoonView(title: "Settings", systemImage: "gear")
    }
    .ttThemed()
}
