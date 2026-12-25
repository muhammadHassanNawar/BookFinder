//
//  DebouncerTests.swift
//  BookFinderTests
//

import XCTest
@testable import BookFinder

final class DebouncerTests: XCTestCase {
    func testOnlyTheLastActionRuns() {
        let debouncer = Debouncer(delay: 0.05)
        let finished = expectation(description: "finished")
        var received: [Int] = []
        debouncer.schedule { received.append(1) }
        debouncer.schedule {
            received.append(2)
            finished.fulfill()
        }
        wait(for: [finished], timeout: 2)
        XCTAssertEqual(received, [2])
    }

    func testCancelledActionDoesNotRun() {
        let debouncer = Debouncer(delay: 0.01)
        let quiet = expectation(description: "does not run")
        quiet.isInverted = true
        debouncer.schedule { quiet.fulfill() }
        debouncer.cancel()
        wait(for: [quiet], timeout: 0.1)
    }
}
