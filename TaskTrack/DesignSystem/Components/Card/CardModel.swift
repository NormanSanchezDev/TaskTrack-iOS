//
//  CardModel.swift
//  TaskTrack
//
//  Created by Norman Sánchez on 01/12/26.
//

import SwiftUI

/// Content and tap action of a ``CardView``.
public struct CardModel: Identifiable {
    /// Stable across view updates, so grids keep each card's identity.
    public let id: String
    var title: LocalizedStringKey
    var body: LocalizedStringKey
    var leadingIcon: String?
    var action: () -> Void

    public init(
        id: String = UUID().uuidString,
        title: LocalizedStringKey,
        body: LocalizedStringKey,
        leadingIcon: String? = nil,
        action: @escaping () -> Void
    ) {
        self.id = id
        self.title = title
        self.body = body
        self.leadingIcon = leadingIcon
        self.action = action
    }
}
