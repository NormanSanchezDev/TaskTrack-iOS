//
//  TaskTrackWidgetsBundle.swift
//  TaskTrackWidgets
//
//  Created by Norman Sánchez on 01/12/26.
//

import SwiftUI
import WidgetKit

@main
struct TaskTrackWidgetsBundle: WidgetBundle {
    var body: some Widget {
        PomodoroWidget()
        PomodoroLiveActivityWidget()
    }
}
