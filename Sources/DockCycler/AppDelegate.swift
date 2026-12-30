import AppKit

final class AppDelegate: NSObject, NSApplicationDelegate {
    private let cycler = DockCycler()
    private lazy var menu = StatusMenu(cycler: cycler)

    func applicationDidFinishLaunching(_ notification: Notification) {
        let prompt = kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String
        _ = AXIsProcessTrustedWithOptions([prompt: true] as CFDictionary)
        startWhenPermitted()
    }

    /// macOS sends no notification when the permission is granted, so check until it is.
    private func startWhenPermitted() {
        menu.hasPermission = cycler.start()
        guard !menu.hasPermission else { return }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) { [weak self] in self?.startWhenPermitted() }
    }
}
