//
//  StartupErrorView.swift
//  TaskTrack
//
//  Created by Norman Sánchez on 01/12/26.
//

import SwiftUI

/**
 * Shown when the local store can't be opened.
 */
struct StartupErrorView: View {
    let message: String

    var body: some View {
        ContentUnavailableView {
            Label("Storage unavailable", systemImage: "exclamationmark.triangle")
        } description: {
            Text(message)
        }
    }
}

#Preview {
    StartupErrorView(message: "The store could not be opened.")
        .ttThemed()
}
