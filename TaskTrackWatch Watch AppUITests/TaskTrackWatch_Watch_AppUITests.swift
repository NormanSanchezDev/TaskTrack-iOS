//
//  TaskTrackWatch_Watch_AppUITests.swift
//  TaskTrackWatch Watch AppUITests
//
//  Created by Norman Sánchez on 25/11/26.
//

import XCTest

final class TaskTrackWatch_Watch_AppUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testExample() throws {
        let app = XCUIApplication()
        app.launch()
    }

    @MainActor
    func testLaunchPerformance() throws {
        measure(metrics: [XCTApplicationLaunchMetric()]) {
            XCUIApplication().launch()
        }
    }
}
