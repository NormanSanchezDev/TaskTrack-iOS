//
//  TaskTrackApp.swift
//  TaskTrack
//
//  Created by Norman Sánchez on 25/11/26.
//

import SwiftUI
import UserNotifications

@main
struct TaskTrackApp: App {
    /// UI tests launch with `-ui-testing` to start from an empty in-memory store.
    private let container = Result {
        try ProcessInfo.processInfo.arguments.contains("-ui-testing") ? AppContainer.inMemory() : AppContainer.live()
    }
    private let notificationPresenter = PomodoroNotificationPresenter()

    init() {
        UNUserNotificationCenter.current().delegate = notificationPresenter
    }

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
