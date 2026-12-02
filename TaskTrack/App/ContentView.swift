//
//  ContentView.swift
//  TaskTrack
//
//  Created by Norman Sánchez on 01/12/26.
//

import SwiftUI

/// Root navigation stack.
///
/// Keeps one Pomodoro view model alive so the timer survives navigation.
struct ContentView: View {
    let factory: ViewModelFactory

    @State private var router = AppRouter()
    @State private var pomodoro: PomodoroViewModel

    init(factory: ViewModelFactory) {
        self.factory = factory
        _pomodoro = State(initialValue: factory.makePomodoroViewModel())
    }

    var body: some View {
        NavigationStack(path: $router.path) {
            HomeView(viewModel: factory.makeHomeViewModel(navigate: router.push))
                .navigationDestination(for: AppRoute.self) { route in
                    RouteDestination(route: route, factory: factory, pomodoro: pomodoro)
                }
        }
        .environment(router)
        .task { await factory.ensureDefaultProject() }
    }
}

#Preview {
    ContentView(factory: .preview())
        .ttThemed()
}
