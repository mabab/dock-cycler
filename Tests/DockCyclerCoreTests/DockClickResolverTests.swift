import XCTest
@testable import DockCyclerCore

/// Windows are strings, front to back. The only Dock icon is at x = 0.
private final class FakeDesktop: Desktop {
    var icon = "editor"
    var active: RunningApp? = RunningApp(pid: 1, bundleID: "editor")
    var windows: [String] = []
    var minimized: Set<String> = []

    func dockIcon(at point: CGPoint) -> String? { point.x == 0 ? icon : nil }
    func activeApp() -> RunningApp? { active }
    func windows(of app: RunningApp) -> [String] { windows }
    func focusedWindow(of app: RunningApp) -> String? { windows.first { !minimized.contains($0) } }
    func isMinimized(_ window: String) -> Bool { minimized.contains(window) }

    func focus(_ window: String) {
        minimized.remove(window)
        windows.removeAll { $0 == window }
        windows.insert(window, at: 0)
    }
}

final class DockClickResolverTests: XCTestCase {
    private let desktop = FakeDesktop()
    private lazy var resolver = DockClickResolver(desktop: desktop)

    private func click(x: CGFloat = 0) -> ClickAction<String> {
        resolver.action(forClickAt: CGPoint(x: x, y: 0))
    }

    func testCyclesThroughEveryWindowIncludingMinimized() {
        desktop.windows = ["a", "b", "c"]
        desktop.minimized = ["c"]
        var visited: [String] = []
        for _ in 0..<4 {
            guard case .focus(let window) = click() else { return XCTFail("expected focus") }
            visited.append(window)
            desktop.focus(window)
        }
        XCTAssertEqual(visited, ["b", "c", "a", "b"])
        XCTAssertTrue(desktop.minimized.isEmpty)
    }

    func testMinimizesTheOnlyWindow() {
        desktop.windows = ["a"]
        XCTAssertEqual(click(), .minimize("a"))
    }

    func testLeavesTheOnlyMinimizedWindowToTheDock() {
        desktop.windows = ["a"]
        desktop.minimized = ["a"]
        XCTAssertEqual(click(), .passThrough)
    }

    func testIgnoresAppWithoutWindows() {
        XCTAssertEqual(click(), .passThrough)
    }

    func testIgnoresIconOfInactiveApp() {
        desktop.windows = ["a", "b"]
        desktop.icon = "browser"
        XCTAssertEqual(click(), .passThrough)
    }

    func testIgnoresClickOutsideDockIcons() {
        desktop.windows = ["a", "b"]
        XCTAssertEqual(click(x: 100), .passThrough)
    }

    func testForgetsOrderOfAppThatQuit() {
        desktop.windows = ["a", "b", "c"]
        XCTAssertEqual(click(), .focus("b"))
        resolver.forget(pid: 1)
        desktop.windows = ["a", "c", "b"]
        XCTAssertEqual(click(), .focus("c"))
    }
}
