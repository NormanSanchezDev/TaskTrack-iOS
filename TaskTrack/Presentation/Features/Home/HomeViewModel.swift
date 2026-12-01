//
//  HomeViewModel.swift
//  TaskTrack
//
//  Created by Norman Sánchez on 30/11/26.
//

import Foundation
import Combine
import SwiftUI

@MainActor
public final class HomeViewModel: ObservableObject {
    

    var uiState: HomeUIState
    
    public init() {
        uiState = .init(
            isLoading: false,
            isNetworkAvailable: true,
            headerTitle: .init(
                title: LocalizedStringKey("home_title_card"),
                body: LocalizedStringKey("home_body_card"),
                action: {
                    
                }
            ),
            options: [
                .init(
                    title: LocalizedStringKey("home_pomodoro_card_title"),
                    body: LocalizedStringKey("home_pomodoro_card_body"),
                         action: {
                    
                }),
                .init(
                    title: LocalizedStringKey("home_pomodoro_card_title"),
                    body: LocalizedStringKey("home_pomodoro_card_body"),
                    action: {
                        
                    }
                ),
                .init(
                    title: LocalizedStringKey("home_pomodoro_card_title"),
                    body: LocalizedStringKey("home_pomodoro_card_body"), action: {
                        
                    }),
                .init(
                    title: LocalizedStringKey("home_pomodoro_card_title"),
                    body: LocalizedStringKey("home_pomodoro_card_body"),
                action: {
                    
                })
            ]
        )
    }
}
