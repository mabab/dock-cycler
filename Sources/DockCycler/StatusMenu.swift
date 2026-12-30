import AppKit

/// The menu bar icon and its menu.
final class StatusMenu: NSObject, NSMenuDelegate {
    private let cycler: DockCycler
    private let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    private lazy var permission = item("menu.permission", #selector(openPrivacySettings))
    private lazy var enabled = item("menu.enabled", #selector(toggleEnabled))
    private lazy var login = item("menu.login", #selector(toggleLogin))

    var hasPermission = false {
        didSet { updateIcon() }
    }

    init(cycler: DockCycler) {
        self.cycler = cycler
        super.init()

        let quit = NSMenuItem(title: localized("menu.quit"), action: #selector(NSApplication.terminate), keyEquivalent: "q")
        let menu = NSMenu()
        menu.delegate = self
        menu.items = [permission, enabled, login, .separator(), quit]
        statusItem.menu = menu
        statusItem.button?.image = NSImage(
            systemSymbolName: "macwindow.on.rectangle", accessibilityDescription: "DockCycler")
        updateIcon()
    }

    func menuNeedsUpdate(_ menu: NSMenu) {
        permission.isHidden = hasPermission
        enabled.state = cycler.isEnabled ? .on : .off
        login.state = LoginItem.isEnabled ? .on : .off
    }

    private func item(_ key: String, _ action: Selector) -> NSMenuItem {
        let item = NSMenuItem(title: localized(key), action: action, keyEquivalent: "")
        item.target = self
        return item
    }

    private func updateIcon() {
        statusItem.button?.appearsDisabled = !(hasPermission && cycler.isEnabled)
    }

    @objc private func openPrivacySettings() {
        let url = "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility"
        NSWorkspace.shared.open(URL(string: url)!)
    }

    @objc private func toggleEnabled() {
        cycler.isEnabled.toggle()
        updateIcon()
    }

    @objc private func toggleLogin() {
        do { try LoginItem.toggle() } catch { NSAlert(error: error).runModal() }
    }
}

private func localized(_ key: String) -> String { NSLocalizedString(key, comment: "") }
