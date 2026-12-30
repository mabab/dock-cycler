import AppKit
import DockCyclerCore

/// Connects mouse clicks to the click logic and carries out its decision.
final class DockCycler {
    private var resolver = DockClickResolver(desktop: MacDesktop())
    private lazy var tap = LeftClickTap { [unowned self] in handle($0) }

    var isEnabled: Bool {
        get { tap.isEnabled }
        set { tap.isEnabled = newValue }
    }

    init() {
        AccessibilityElement.limitResponseTime(to: 0.25)
        NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.didTerminateApplicationNotification, object: nil, queue: .main
        ) { [weak self] note in
            let app = note.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication
            if let app { self?.resolver.forget(pid: app.processIdentifier) }
        }
    }

    /// Returns false while the Accessibility permission is missing.
    func start() -> Bool { AXIsProcessTrusted() && tap.start() }

    private func handle(_ click: CGEvent) -> Bool {
        let modifiers: CGEventFlags = [.maskCommand, .maskControl, .maskAlternate, .maskShift]
        guard click.flags.isDisjoint(with: modifiers) else { return false }

        // Windows change after the click is answered, so it is never held up by the animation.
        switch resolver.action(forClickAt: click.location) {
        case .passThrough: return false
        case .minimize(let window): DispatchQueue.main.async { window.minimize() }
        case .focus(let window): DispatchQueue.main.async { window.focus() }
        }
        return true
    }
}
