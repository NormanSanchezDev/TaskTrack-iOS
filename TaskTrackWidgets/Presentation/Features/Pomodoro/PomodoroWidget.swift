//
//  PomodoroWidget.swift
//  TaskTrackWidgets
//
//  Created by Norman Sánchez on 01/12/26.
//

import SwiftUI
import WidgetKit

struct PomodoroWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "PomodoroWidget", provider: PomodoroTimelineProvider()) { entry in
            PomodoroWidgetView(entry: entry)
                .ttThemed()
        }
        .configurationDisplayName("Pomodoro")
        .description("See your current Pomodoro at a glance.")
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryRectangular, .accessoryCircular])
    }
}
