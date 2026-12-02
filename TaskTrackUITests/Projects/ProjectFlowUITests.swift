//
//  ProjectFlowUITests.swift
//  TaskTrackUITests
//
//  Created by Norman Sánchez on 02/12/26.
//

import XCTest

@MainActor
final class ProjectFlowUITests: XCTestCase {
    private var app: XCUIApplication!
    private let timeout: TimeInterval = 5

    override func setUp() async throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = ["-ui-testing"]
        app.launch()
        app.staticTexts["Projects"].firstMatch.tap()
        app.buttons["Add project"].tap()
    }

    func testSaveStaysDisabledUntilNameAndDescriptionAreFilled() throws {
        let save = app.buttons["Save"]
        XCTAssertTrue(save.waitForExistence(timeout: timeout))
        XCTAssertFalse(save.isEnabled)

        type("Website", into: field("Write your project name"))
        XCTAssertFalse(save.isEnabled)

        type("Public marketing site", into: field("Describe the project's purpose"))
        XCTAssertTrue(save.isEnabled)
    }

    func testCreatingProjectWithMilestoneShowsItInDetail() throws {
        type("Website", into: field("Write your project name"))
        type("Public marketing site", into: field("Describe the project's purpose"))

        let milestoneName = app.textFields["Milestone name"]
        scrollUntilHittable(milestoneName)
        type("Launch", into: milestoneName)
        let addMilestone = app.buttons["Add milestone"]
        scrollUntilHittable(addMilestone)
        addMilestone.tap()
        XCTAssertTrue(app.staticTexts["Launch"].waitForExistence(timeout: timeout))

        app.buttons["Save"].tap()

        let row = app.staticTexts.containing(NSPredicate(format: "label CONTAINS %@", "Website")).firstMatch
        XCTAssertTrue(row.waitForExistence(timeout: timeout))
        row.tap()

        XCTAssertTrue(app.staticTexts["Public marketing site"].waitForExistence(timeout: timeout))
        XCTAssertTrue(app.staticTexts["Launch"].waitForExistence(timeout: timeout))
    }

    private func field(_ label: String) -> XCUIElement {
        let textField = app.textFields[label]
        return textField.waitForExistence(timeout: timeout) ? textField : app.textViews[label]
    }

    private func type(_ text: String, into element: XCUIElement) {
        element.tap()
        element.typeText(text)
    }

    private func scrollUntilHittable(_ element: XCUIElement) {
        for _ in 0..<6 where !(element.exists && element.isHittable) {
            app.swipeUp()
        }
        XCTAssertTrue(element.isHittable)
    }
}
