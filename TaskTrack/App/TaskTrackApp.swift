//
//  TaskTrackApp.swift
//  TaskTrack
//
//  Created by Norman Sánchez on 25/11/26.
//

import SwiftUI

@main
struct TaskTrackApp: App {
    private let dependencies = Result { try AppDependencies.live() }

    var body: some Scene {
        WindowGroup {
            root
                .ttThemed()
        }
    }

    @ViewBuilder
    private var root: some View {
        switch dependencies {
        case .success(let dependencies):
            ContentView(factory: ViewModelFactory(dependencies: dependencies))
        case .failure(let error):
            StartupErrorView(message: error.localizedDescription)
        }
    }
}
