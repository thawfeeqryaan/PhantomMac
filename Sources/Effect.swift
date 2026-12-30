import Foundation

enum Effect: String, CaseIterable {
    case solid = "Solid", pulse = "Breathe", cycle = "Spectrum", wave = "Wave"
    case aurora = "Aurora", ember = "Ember", duet = "Duet", off = "Off"

    var animated: Bool { self != .solid && self != .off && self != .duet }
    var symbol: String {
        switch self {
        case .solid: "circle.fill"
        case .pulse: "wind"
        case .cycle: "rainbow"
        case .wave: "water.waves"
        case .aurora: "sparkles"
        case .ember: "flame.fill"
        case .duet: "circle.lefthalf.filled"
        case .off: "power"
        }
    }

    // Sample along the wheel-to-logo axis. One cycle lasts five seconds at 1×.
    func sample(_ position: Double, phase: Double, hue: Double) -> (hue: Double, level: Double) {
        let angle = phase * 2 * Double.pi
        var h = hue, level = 1.0
        switch self {
        case .solid: break
        case .pulse: level = 0.55 + 0.45*cos(angle)
        case .cycle: h += phase
        case .wave: h += phase + 0.8*position
        case .aurora:
            h += 0.21*position + 0.09*sin(angle+position*4)
            level = 0.8 + 0.2*cos(angle-position*5)
        case .ember:
            h += 0.045 + 0.04*sin(angle*2+position*5)
            level = 0.77 + 0.14*sin(angle*3+position) + 0.09*cos(angle*5-position)
        case .duet: if position >= 0.5 { h += 0.5 }
        case .off: level = 0
        }
        return (h-floor(h),level)
    }
}

struct LightingSettings: Equatable {
    var effect: Effect
    var hue, brightness, speed: Double
}
