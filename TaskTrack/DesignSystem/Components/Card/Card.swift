//
//  Card.swift
//  TaskTrack
//
//  Created by Norman Sánchez on 30/11/26.
//

import SwiftUI

public struct CardModel {

    var title: LocalizedStringKey
    var body: LocalizedStringKey
    
    public init() {
        self.title = ""
        self.body = ""
    }
    
    public init(title: LocalizedStringKey, body: LocalizedStringKey) {
        self.title = title
        self.body = body
    }
}

public struct CardView: View {
    
    @Environment(\.ttThemeApp) private var theme
    @Environment(\.colorScheme) private var colorScheme
    
    public var model: CardModel
    
    public init(model: CardModel) {
        self.model = model
    }
    
    public var body: some View {
        ZStack {
            VStack(alignment: .leading) {
                Text(model.title)
                    .font(.title)
                    .foregroundStyle(theme.palette(for: colorScheme).primary)
                Text(model.body)
                    .font(.footnote)
                    .foregroundColor(.secondary)
            }
        }
    }
}
