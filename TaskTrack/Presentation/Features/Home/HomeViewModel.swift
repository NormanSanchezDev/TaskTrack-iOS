//
//  HomeViewModel.swift
//  TaskTrack
//
//  Created by Norman Sánchez on 30/11/26.
//

import SwiftUI

@Observable
final class HomeViewModel {

    private(set) var uiState: HomeUIState

    init(navigate: @escaping (AppRoute) -> Void) {
        uiState = .init(
            isLoading: false,
            isNetworkAvailable: true,
            headerTitle: .init(
                title: LocalizedStringKey("home_title_card"),
                body: LocalizedStringKey("home_body_card"),
                action: { navigate(.taskForm(taskID: nil, projectID: nil)) }
            ),
            options: [
                .init(
                    id: "pomodoro",
                    title: LocalizedStringKey("home_pomodoro_card_title"),
                    body: LocalizedStringKey("home_pomodoro_card_body"),
                    leadingIcon: "alarm",
                    action: { navigate(.pomodoro) }
                ),
                .init(
                    id: "tasks",
                    title: LocalizedStringKey("home_todo_card_title"),
                    body: LocalizedStringKey("home_todo_card_body"),
                    leadingIcon: "pencil.and.list.clipboard",
                    action: { navigate(.taskList) }
                ),
                .init(
                    id: "projects",
                    title: LocalizedStringKey("home_projects_card_title"),
                    body: LocalizedStringKey("home_projects_card_body"),
                    leadingIcon: "rectangle.stack",
                    action: { navigate(.projectList) }
                ),
                .init(
                    id: "settings",
                    title: LocalizedStringKey("home_settings_title"),
                    body: LocalizedStringKey("home_settings_body"),
                    leadingIcon: "gear",
                    action: { navigate(.settings) }
                )
            ]
        )
    }
}
