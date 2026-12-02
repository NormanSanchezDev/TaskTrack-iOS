//
//  RouteDestination.swift
//  TaskTrackWatch Watch App
//
//  Created by Norman Sánchez on 01/12/26.
//

import SwiftUI

/// Maps each ``AppRoute`` to its screen.
struct RouteDestination: View {
    let route: AppRoute
    let factory: ViewModelFactory

    var body: some View {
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
            ComingSoonView(title: HomeDestination.pomodoro.title, systemImage: HomeDestination.pomodoro.systemImage)
        case .settings:
            ComingSoonView(title: HomeDestination.settings.title, systemImage: HomeDestination.settings.systemImage)
        }
    }
}
