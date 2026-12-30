/// Keeps an app's windows in a stable order. The system reports them front to back,
/// so without this, cycling would only ever swap the two topmost windows.
struct WindowRing<Window: Equatable> {
    private(set) var windows: [Window] = []

    /// Drops closed windows and appends new ones, keeping the order of the rest.
    mutating func update(with current: [Window]) {
        windows.removeAll { !current.contains($0) }
        for window in current where !windows.contains(window) {
            windows.append(window)
        }
    }

    /// The window after `focused`, or the first one when the focused window is unknown.
    func next(after focused: Window?) -> Window? {
        guard let focused, let index = windows.firstIndex(of: focused) else { return windows.first }
        return windows[(index + 1) % windows.count]
    }
}
