//
//  FakeClock.swift
//  TaskTrackKit
//
//  Created by Norman Sánchez on 01/12/26.
//

import Foundation

/// Manually moved clock so timer tests don't wait in real time.
public final class FakeClock {
    public var date: Date

    public init(date: Date = Date(timeIntervalSinceReferenceDate: 0)) {
        self.date = date
    }

    /// Pass a negative interval to move the clock backwards.
    public func advance(by interval: TimeInterval) {
        date = date.addingTimeInterval(interval)
    }

    public func now() -> Date { date }
}
