//
//  ContentView.swift
//  TaskTrack
//
//  Created by Norman Sánchez on 01/12/26.
//

import SwiftUI

/// Root navigation stack.
///
/// Keeps one Pomodoro view model alive so the timer survives navigation, and restores
/// the stored cycle each time the scene becomes active.
struct ContentView: View {
    let factory: ViewModelFactory

    @Environment(\.scenePhase) private var scenePhase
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
        .onOpenURL(perform: open)
        .task { await factory.ensureDefaultProject() }
        .task(id: scenePhase) {
            guard scenePhase == .active else { return }
            await pomodoro.reconcile()
            await pomodoro.trackTime()
        }
    }

    private func open(_ url: URL) {
        guard PomodoroDeepLink.matches(url), router.path.last != .pomodoro else { return }
        router.popToRoot()
        router.push(.pomodoro)
    }
}

#Preview {
    ContentView(factory: .preview())
        .ttThemed()
}
