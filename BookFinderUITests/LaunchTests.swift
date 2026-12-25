//
//  LaunchTests.swift
//  BookFinderUITests
//
//  Created by Mohamed Hassan Nawar on 25/06/2021.
//

import XCTest

final class LaunchTests: XCTestCase {
    func testLaunchShowsSearchScreen() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launch()
        XCTAssertTrue(app.navigationBars["Documents"].waitForExistence(timeout: 10))
        XCTAssertTrue(app.searchFields["searchField"].exists)
    }
}
