import CoreGraphics

public struct RunningApp: Equatable {
    public let pid: pid_t
    public let bundleID: String

    public init(pid: pid_t, bundleID: String) {
        self.pid = pid
        self.bundleID = bundleID
    }
}

/// What the click logic needs to know about the screen. The app implements it with the
/// Accessibility API, the tests with plain values.
public protocol Desktop {
    associatedtype Window: Equatable

    /// Bundle ID of the app whose Dock icon is at `point`, or nil when there is none.
    func dockIcon(at point: CGPoint) -> String?
    func activeApp() -> RunningApp?
    func windows(of app: RunningApp) -> [Window]
    func focusedWindow(of app: RunningApp) -> Window?
    func isMinimized(_ window: Window) -> Bool
}
