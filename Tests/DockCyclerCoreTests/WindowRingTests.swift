import XCTest
@testable import DockCyclerCore

final class WindowRingTests: XCTestCase {
    func testClosedWindowsLeaveAndNewOnesGoLast() {
        var ring = WindowRing<String>()
        ring.update(with: ["a", "b", "c"])
        ring.update(with: ["d", "c", "a"])
        XCTAssertEqual(ring.windows, ["a", "c", "d"])
    }

    func testUnknownFocusStartsFromFirst() {
        var ring = WindowRing<String>()
        ring.update(with: ["a", "b"])
        XCTAssertEqual(ring.next(after: nil), "a")
        XCTAssertEqual(ring.next(after: "sheet"), "a")
    }

    func testEmptyRingHasNoNext() {
        XCTAssertNil(WindowRing<String>().next(after: nil))
    }
}
