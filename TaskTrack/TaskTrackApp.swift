//
//  TaskTrackApp.swift
//  TaskTrack
//
//  Created by Norman Sánchez on 25/11/26.
//

import SwiftUI

@main
struct TaskTrackApp: App {


    var body: some Scene {
        WindowGroup {
            HomeView(viewModel: HomeViewModel())
                .ttThemed()
        }
    }
}
