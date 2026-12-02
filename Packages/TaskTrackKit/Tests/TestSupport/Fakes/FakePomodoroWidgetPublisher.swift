//
//  FakePomodoroWidgetPublisher.swift
//  TaskTrackKit
//
//  Created by Norman Sánchez on 01/12/26.
//

import Domain
import Foundation

public final class FakePomodoroWidgetPublisher: PomodoroWidgetPublishing {
    public private(set) var published: [PomodoroSnapshot?] = []

    public init() {}

    public var latest: PomodoroSnapshot? { published.last ?? nil }

    public func publish(_ snapshot: PomodoroSnapshot?) async throws {
        published.append(snapshot)
    }
}
