//
//  HomeViewModel.swift
//  TaskTrack
//
//  Created by Norman Sánchez on 30/11/26.
//

import SwiftUI

/**
 * Builds the home cards and routes each one to its destination.
 */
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
                    title: LocalizedStringKey("home_pomodoro_card_title"),
                    body: LocalizedStringKey("home_pomodoro_card_body"),
                    leadingIcon: "alarm",
                    action: { navigate(.pomodoro) }
                ),
                .init(
                    title: LocalizedStringKey("home_todo_card_title"),
                    body: LocalizedStringKey("home_todo_card_body"),
                    leadingIcon: "pencil.and.list.clipboard",
                    action: { navigate(.taskList) }
                ),
                .init(
                    title: LocalizedStringKey("home_projects_card_title"),
                    body: LocalizedStringKey("home_projects_card_body"),
                    leadingIcon: "rectangle.stack",
                    action: { navigate(.projectList) }
                ),
                .init(
                    title: LocalizedStringKey("home_settings_title"),
                    body: LocalizedStringKey("home_settings_body"),
                    leadingIcon: "gear",
                    action: { navigate(.settings) }
                )
            ]
        )
    }
}
