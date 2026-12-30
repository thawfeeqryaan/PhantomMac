import Foundation

enum Action: String, CaseIterable {
    case standard = "Default", back = "Back", forward = "Forward", copy = "Copy", paste = "Paste"
    case undo = "Undo", newTab = "New tab", closeTab = "Close tab", search = "Find", spotlight = "Spotlight"
    var key: UInt16? {
        switch self {
        case .standard: return nil
        case .back: return 33
        case .forward: return 30
        case .copy: return 8
        case .paste: return 9
        case .undo: return 6
        case .newTab: return 17
        case .closeTab: return 13
        case .search: return 3
        case .spotlight: return 49
        }
    }
}

struct Mapping {
    var held = Set<Int>()
    mutating func handle(_ button: Int, down: Bool, action: Action, send: (UInt16) -> Bool) -> Bool {
        guard (3...5).contains(button) else { return false }
        if !down { return held.remove(button) != nil }
        if held.contains(button) { return true }
        guard let key = action.key, send(key) else { return false }
        held.insert(button)
        return true
    }
}
