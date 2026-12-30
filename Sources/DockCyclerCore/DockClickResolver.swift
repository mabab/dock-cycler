import CoreGraphics

public enum ClickAction<Window: Equatable>: Equatable {
    /// Not ours: let macOS handle the click.
    case passThrough
    case minimize(Window)
    case focus(Window)
}

/// Decides what a plain left click should do. Has no side effects on the desktop.
public struct DockClickResolver<D: Desktop> {
    private let desktop: D
    private var rings: [pid_t: WindowRing<D.Window>] = [:]

    public init(desktop: D) {
        self.desktop = desktop
    }

    public mutating func action(forClickAt point: CGPoint) -> ClickAction<D.Window> {
        guard let icon = desktop.dockIcon(at: point),
              let app = desktop.activeApp(),
              app.bundleID == icon else { return .passThrough }

        let windows = desktop.windows(of: app)
        if windows.count == 1 {
            // The Dock restores a single minimized window by itself.
            return desktop.isMinimized(windows[0]) ? .passThrough : .minimize(windows[0])
        }

        rings[app.pid, default: WindowRing()].update(with: windows)
        let next = rings[app.pid]?.next(after: desktop.focusedWindow(of: app))
        return next.map { .focus($0) } ?? .passThrough
    }

    /// Frees what is remembered about an app that has quit.
    public mutating func forget(pid: pid_t) {
        rings[pid] = nil
    }
}
