import Cocoa

final class Engine: ObservableObject {
    @Published var available = buttons()
    @Published var active = false
    @Published var status = "Paused"
    @Published var last = "—"
    @Published var profile = UserDefaults.standard.string(forKey: "profile") ?? "Everyday" {
        didSet { UserDefaults.standard.set(profile, forKey: "profile") }
    }
    private var tap: CFMachPort?
    private var mapping = Mapping()

    func action(_ button: Int) -> Action {
        Action(rawValue: UserDefaults.standard.string(forKey: "\(profile).\(button)") ?? "") ?? .standard
    }
    func set(_ button: Int, _ value: Action) {
        objectWillChange.send()
        UserDefaults.standard.set(value.rawValue, forKey: "\(profile).\(button)")
    }
    func refresh() {
        let found = buttons()
        if found != available {
            available = found
            if found.isEmpty { stop() }
        }
    }
    func stop() {
        if let tap { CFMachPortInvalidate(tap) }
        tap = nil
        mapping = Mapping()
        active = false
        status = "Paused"
    }
    func start() {
        refresh()
        guard !active, !available.isEmpty else { return }
        guard AXIsProcessTrusted() else {
            status = "Allow Accessibility, then retry"
            NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility")!)
            return
        }
        let mask: CGEventMask = (1 << CGEventType.otherMouseDown.rawValue) | (1 << CGEventType.otherMouseUp.rawValue)
        guard let port = CGEvent.tapCreate(tap: .cgSessionEventTap, place: .headInsertEventTap,
            options: .defaultTap, eventsOfInterest: mask, callback: { _, type, event, context in
                let engine = Unmanaged<Engine>.fromOpaque(context!).takeUnretainedValue()
                if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
                    engine.stop()
                } else if engine.process(type, event) { return nil }
                return Unmanaged.passUnretained(event)
            }, userInfo: Unmanaged.passUnretained(self).toOpaque()) else {
            status = "Check Accessibility and reopen"
            return
        }
        tap = port
        CFRunLoopAddSource(CFRunLoopGetMain(), CFMachPortCreateRunLoopSource(nil, port, 0), .commonModes)
        CGEvent.tapEnable(tap: port, enable: true)
        active = true
        status = "Listening"
    }
    private func process(_ type: CGEventType, _ event: CGEvent) -> Bool {
        let button = Int(event.getIntegerValueField(.mouseEventButtonNumber)) + 1
        guard available.contains(button) else { return false }
        let down = type == .otherMouseDown
        let selected = action(button)
        if down { last = "Button \(button)  ·  \(selected.rawValue)" }
        return mapping.handle(button, down: down, action: selected) { key in
            guard let press = CGEvent(keyboardEventSource: nil, virtualKey: key, keyDown: true),
                  let release = CGEvent(keyboardEventSource: nil, virtualKey: key, keyDown: false) else { return false }
            press.flags = .maskCommand
            release.flags = .maskCommand
            press.post(tap: .cgSessionEventTap)
            release.post(tap: .cgSessionEventTap)
            return true
        }
    }
}
