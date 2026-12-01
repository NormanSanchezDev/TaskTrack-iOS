//
//  ContainerView.swift
//  TaskTrack
//
//  Created by Norman Sánchez on 30/11/26.
//

import SwiftUI

public struct Item: Identifiable, Hashable {
    public let id = UUID()
    let name: String
}

public struct ContainerView: View {
    @State private var items = [
        Item(name: "First Note"),
        Item(name: "Second Note"),
        Item(name: "Third Note")
    ]
    @State private var selectedItem: Item?
    public var body: some View {
        NavigationSplitView {
            // Sidebar Column
            List(items, selection: $selectedItem) { item in
                NavigationLink(value: item) {
                    Text(item.name)
                }
            }
            .navigationTitle("Notes")
            // Bottom Bar for the Sidebar
            .toolbar {
                ToolbarItem(placement: .bottomBar) {
                    HStack {
                        Text("\(items.count) Notes")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                        Spacer()
                        Button(action: addItem) {
                            Image(systemName: "square.and.pencil")
                        }
                    }
                }
            }
        } detail: {
            // Detail Column
            if let selectedItem {
                VStack {
                    Text(selectedItem.name)
                        .font(.largeTitle)
                }
                .navigationTitle(selectedItem.name)
                // Bottom Bar for the Detail View
                .toolbar {
                    ToolbarItem(placement: .bottomBar) {
                        Button("Share Note", systemImage: "square.and.arrow.up") {
                            // Share action
                        }
                    }
                }
            } else {
                ContentUnavailableView("Select a Note", systemImage: "note.text")
            }
        }
    }
    
    private func addItem() {
        let newItem = Item(name: "Note \(items.count + 1)")
        items.append(newItem)
        selectedItem = newItem
    }
}
