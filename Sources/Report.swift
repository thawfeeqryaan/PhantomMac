import Foundation

// Only live commands. No general-purpose byte sender or persistent storage commands.
enum LiveCommand {
    case stage(Int)
    case lights(mode: Int, speed: Int, brightness: Int)
    case indicator(stage: Int, red: Int, green: Int, blue: Int)

    var bytes: [UInt8]? {
        switch self {
        case let .stage(n):
            guard (1...6).contains(n) else { return nil }
            return [7, 16, 1, UInt8(n-1), 0, 0, 0, 0]
        case let .lights(mode, speed, brightness):
            // The reference ORs bit 7 into the mode. Modes 8–12 collide with 0–4.
            guard (0...7).contains(mode), (0...5).contains(speed), (1...5).contains(brightness) else { return nil }
            let effect = UInt8(128 + mode * 16 + speed)
            return [7, 19, 0xbf, effect, 0x7f, UInt8(5-brightness), 0, 2]
        case let .indicator(n, red, green, blue):
            guard (1...6).contains(n), [red, green, blue].allSatisfy({ (0...15).contains($0) }) else { return nil }
            let first = UInt8((n-1)*32 + green)
            let second = UInt8(16*red + blue)
            return [7, 20, first, second, 0, 0, 0, 0]
        }
    }
}

// The order is the original 0.1.0 protocol mapping, independent of app animations.
let hardwareModes = ["DPI breathing", "Cycle breathing", "Solid", "Flowing water",
                     "Mono water", "Comet", "Neon", "Ambilight"]

struct HardwareRequest {
    let command: LiveCommand
    let target: UInt64
    let summary: String

    func transmit(current: UInt64?, writer: ([UInt8]) -> String) -> String {
        guard target != 0, current == target else { return "Mouse changed. Review the settings again." }
        guard let bytes = command.bytes, bytes.count == 8, bytes.first == 7 else {
            return "Invalid settings. Nothing sent."
        }
        return writer(bytes)
    }
}
