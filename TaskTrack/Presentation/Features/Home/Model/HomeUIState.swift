//
//  HomeUIState.swift
//  TaskTrack
//
//  Created by Norman Sánchez on 30/11/26.
//

import SwiftUI

/**
 * Everything the home screen renders.
 */
struct HomeUIState {
    var isLoading: Bool
    var isNetworkAvailable: Bool
    var headerTitle: CardModel
    var options: [CardModel]
}
