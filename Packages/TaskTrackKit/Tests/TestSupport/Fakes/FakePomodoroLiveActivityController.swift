//
//  FakePomodoroLiveActivityController.swift
//  TaskTrackKit
//
//  Created by Norman Sánchez on 01/12/26.
//

import Domain
import Foundation

public final class FakePomodoroLiveActivityController: PomodoroLiveActivityControlling {
    public enum Mode {
        case supported
        case unsupported
        case failing
    }

    public struct Unavailable: Error {}

    public var mode: Mode
    public private(set) var current: PomodoroSnapshot?
    public private(set) var shown: [PomodoroSnapshot] = []
    public private(set) var endCount = 0

    public init(mode: Mode = .supported) {
        self.mode = mode
    }

    public func show(_ snapshot: PomodoroSnapshot) async throws {
        guard mode == .supported else { throw Unavailable() }
        current = snapshot
        shown.append(snapshot)
    }

    public func end() async throws {
        guard mode == .supported else { throw Unavailable() }
        current = nil
        endCount += 1
    }
}
