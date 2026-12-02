//
//  TaskTrackApp.swift
//  TaskTrack
//
//  Created by Norman Sánchez on 25/11/26.
//

import SwiftUI

@main
struct TaskTrackApp: App {
    private let container = Result { try AppContainer.live() }

    var body: some Scene {
        WindowGroup {
            root
                .ttThemed()
        }
    }

    @ViewBuilder
    private var root: some View {
        switch container {
        case .success(let container):
            ContentView(factory: ViewModelFactory(container: container))
        case .failure(let error):
            StartupErrorView(message: error.localizedDescription)
        }
    }
}
