import CoreGraphics

/// Sees left clicks before any app does. `onPress` returns true to swallow the click.
final class LeftClickTap {
    var isEnabled = true {
        didSet { if let port { CGEvent.tapEnable(tap: port, enable: isEnabled) } }
    }

    private let onPress: (CGEvent) -> Bool
    private var port: CFMachPort?
    private var swallowsRelease = false

    init(onPress: @escaping (CGEvent) -> Bool) {
        self.onPress = onPress
    }

    deinit {
        if let port { CFMachPortInvalidate(port) }
    }

    /// Returns false while the Accessibility permission is missing.
    func start() -> Bool {
        if port != nil { return true }
        let events: [CGEventType] = [.leftMouseDown, .leftMouseUp]
        guard let port = CGEvent.tapCreate(
            tap: .cgSessionEventTap, place: .headInsertEventTap, options: .defaultTap,
            eventsOfInterest: events.reduce(0) { $0 | 1 << CGEventMask($1.rawValue) },
            callback: { _, type, event, info in
                let tap = Unmanaged<LeftClickTap>.fromOpaque(info!).takeUnretainedValue()
                return tap.swallows(event, type) ? nil : Unmanaged.passUnretained(event)
            },
            userInfo: Unmanaged.passUnretained(self).toOpaque()
        ) else { return false }

        self.port = port
        CFRunLoopAddSource(CFRunLoopGetMain(), CFMachPortCreateRunLoopSource(nil, port, 0), .commonModes)
        CGEvent.tapEnable(tap: port, enable: isEnabled)
        return true
    }

    private func swallows(_ event: CGEvent, _ type: CGEventType) -> Bool {
        switch type {
        case .leftMouseDown:
            swallowsRelease = onPress(event)
            return swallowsRelease
        case .leftMouseUp:
            // Nobody may see a release without the press that was swallowed.
            defer { swallowsRelease = false }
            return swallowsRelease
        default:
            // macOS switched the tap off, for example after a slow response.
            swallowsRelease = false
            if let port, isEnabled { CGEvent.tapEnable(tap: port, enable: true) }
            return false
        }
    }
}
