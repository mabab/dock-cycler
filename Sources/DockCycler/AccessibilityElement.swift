import ApplicationServices

/// Thin wrapper over AXUIElement. Equality is CFEqual: two handles to one window are equal.
struct AccessibilityElement: Equatable {
    private let ref: AXUIElement

    private init(_ ref: AXUIElement) { self.ref = ref }

    static func application(_ pid: pid_t) -> AccessibilityElement {
        AccessibilityElement(AXUIElementCreateApplication(pid))
    }

    /// Queries run while a mouse click waits, so a hung app must not hold it for long.
    /// Set on the system-wide element, the timeout applies to every element.
    static func limitResponseTime(to seconds: Float) {
        AXUIElementSetMessagingTimeout(AXUIElementCreateSystemWide(), seconds)
    }

    static func == (a: Self, b: Self) -> Bool { CFEqual(a.ref, b.ref) }

    var subrole: String? { value(kAXSubroleAttribute) as? String }
    var url: URL? { value(kAXURLAttribute) as? URL }
    var isMinimized: Bool { value(kAXMinimizedAttribute) as? Bool ?? false }
    var focusedWindow: Self? { element(kAXFocusedWindowAttribute) ?? element(kAXMainWindowAttribute) }
    var windows: [Self] { (value(kAXWindowsAttribute) as? [AXUIElement] ?? []).map(Self.init) }

    func descendant(at point: CGPoint) -> Self? {
        var result: AXUIElement?
        AXUIElementCopyElementAtPosition(ref, Float(point.x), Float(point.y), &result)
        return result.map(Self.init)
    }

    func minimize() { set(kAXMinimizedAttribute, true) }

    func focus() {
        if isMinimized { set(kAXMinimizedAttribute, false) }
        AXUIElementPerformAction(ref, kAXRaiseAction as CFString)
        set(kAXMainAttribute, true)
    }

    private func value(_ attribute: String) -> CFTypeRef? {
        var result: CFTypeRef?
        AXUIElementCopyAttributeValue(ref, attribute as CFString, &result)
        return result
    }

    private func element(_ attribute: String) -> Self? {
        guard let value = value(attribute), CFGetTypeID(value) == AXUIElementGetTypeID() else { return nil }
        return Self(value as! AXUIElement)
    }

    private func set(_ attribute: String, _ flag: Bool) {
        AXUIElementSetAttributeValue(ref, attribute as CFString, flag as CFBoolean)
    }
}
