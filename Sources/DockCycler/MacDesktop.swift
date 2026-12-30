import AppKit
import DockCyclerCore

/// The real desktop, read through the Accessibility API.
struct MacDesktop: Desktop {
    func dockIcon(at point: CGPoint) -> String? {
        guard let dock = NSRunningApplication.runningApplications(withBundleIdentifier: "com.apple.dock").first,
              let item = AccessibilityElement.application(dock.processIdentifier).descendant(at: point),
              item.subrole == kAXApplicationDockItemSubrole,
              let url = item.url else { return nil }
        return Bundle(url: url)?.bundleIdentifier
    }

    func activeApp() -> RunningApp? {
        guard let app = NSWorkspace.shared.frontmostApplication, let id = app.bundleIdentifier else { return nil }
        return RunningApp(pid: app.processIdentifier, bundleID: id)
    }

    /// Standard windows plus anything minimized. Leaves out palettes, dialogs and the Finder desktop.
    func windows(of app: RunningApp) -> [AccessibilityElement] {
        AccessibilityElement.application(app.pid).windows.filter {
            $0.subrole == kAXStandardWindowSubrole || $0.isMinimized
        }
    }

    func focusedWindow(of app: RunningApp) -> AccessibilityElement? {
        AccessibilityElement.application(app.pid).focusedWindow
    }

    func isMinimized(_ window: AccessibilityElement) -> Bool { window.isMinimized }
}
