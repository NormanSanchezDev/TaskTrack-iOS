//
//  ContentView.swift
//  TaskTrack
//
//  Created by Norman Sánchez on 01/12/26.
//

import SwiftUI

/**
 * Root navigation stack. Maps every `AppRoute` to its screen.
 * Keeps one Pomodoro view model alive so the timer survives navigation.
 */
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
                .navigationDestination(for: AppRoute.self, destination: destination)
        }
        .environment(router)
        .task { await factory.ensureDefaultProject() }
    }

    @ViewBuilder
    private func destination(for route: AppRoute) -> some View {
        switch route {
        case .taskList:
            TaskListView(viewModel: factory.makeTaskListViewModel())
        case .taskForm(let taskID, let projectID):
            TaskFormView(viewModel: factory.makeTaskFormViewModel(taskID: taskID, projectID: projectID))
        case .projectList:
            ProjectListView(viewModel: factory.makeProjectListViewModel())
        case .projectDetail(let projectID):
            ProjectDetailView(viewModel: factory.makeProjectDetailViewModel(projectID: projectID))
        case .projectForm(let projectID):
            ProjectFormView(viewModel: factory.makeProjectFormViewModel(projectID: projectID))
        case .pomodoro:
            PomodoroView(viewModel: pomodoro)
        case .settings:
            ComingSoonView(title: "Settings", systemImage: "gear")
        }
    }
}

#Preview {
    ContentView(factory: .preview())
        .ttThemed()
}
