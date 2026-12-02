//
//  PomodoroPhase+Presentation.swift
//  TaskTrack
//
//  Created by Norman Sánchez on 01/12/26.
//

import Domain
import SwiftUI

extension PomodoroPhase {
    var title: LocalizedStringKey {
        switch self {
        case .focus: "Focus"
        case .shortBreak: "Short break"
        case .longBreak: "Long break"
        }
    }

    var systemImage: String {
        switch self {
        case .focus: "brain.head.profile"
        case .shortBreak: "cup.and.saucer"
        case .longBreak: "figure.walk"
        }
    }
}
