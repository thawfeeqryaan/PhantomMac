import SwiftUI

let iris = Color(red:1, green:0.34, blue:0.38)
let crimson = Color(red:0.79,green:0.035,blue:0.12)
let ink = Color(white:0.033)
let names = ["Left click", "Right click", "Wheel click", "Rear side", "Front side", "DPI +", "DPI −", "Fire"]

func artwork(_ name: String) -> Image {
    guard let url = Bundle.main.url(forResource:name,withExtension:"png"),
          let image = NSImage(contentsOf:url) else { return Image(systemName:"computermouse") }
    return Image(nsImage:image)
}

private let shell = artwork("Shell")
private let leds = artwork("LEDs")

struct MouseDiagram: View {
    let chosen: Int
    let showButtons: Bool
    let effect: Effect
    let hue, brightness, speed: Double
    var select: (Int) -> Void
    @Environment(\.accessibilityReduceMotion) private var reduced
    private let points: [CGPoint] = [
        .init(x:150,y:104), .init(x:247,y:104), .init(x:200,y:98),
        .init(x:115,y:253), .init(x:115,y:194), .init(x:200,y:164),
        .init(x:200,y:205), .init(x:118,y:65)
    ]
    var body: some View {
        ZStack(alignment:.topLeading) {
            TimelineView(.animation(minimumInterval:1/30,paused:reduced || !effect.animated)) { clock in
                let phase = reduced ? 0 : clock.date.timeIntervalSinceReferenceDate * speed / 5
                let colors = (0...12).map { index in
                    let sample = effect.sample(Double(index)/12,phase:phase,hue:hue)
                    return Color(hue:sample.hue,saturation:0.94,brightness:1).opacity(brightness * sample.level)
                }
                let light = LinearGradient(colors:colors,startPoint:.top,endPoint:.bottom)
                ZStack {
                    Ellipse().fill(light).frame(width:208,height:355).offset(x:-6,y:14).blur(radius:30).opacity(0.78)
                    shell.resizable().shadow(color:.black.opacity(0.6),radius:6,y:5)
                    light.mask(leds.resizable()).blur(radius:10)
                    light.mask(leds.resizable())
                }
            }.allowsHitTesting(false)
            if showButtons {
                ForEach(1...8,id:\.self) { n in
                    Button { select(n) } label: {
                        Text(String(n)).font(.system(size:13,weight:.bold,design:.rounded))
                            .frame(width:27,height:27).foregroundStyle(.white)
                            .background(chosen == n ? crimson : Color(white:0.085),in:Circle())
                            .overlay(Circle().stroke(chosen == n ? iris : .white.opacity(0.55)))
                            .shadow(color:chosen == n ? crimson : .black,radius:chosen == n ? 9 : 3)
                            .frame(width:36,height:36).contentShape(Circle())
                    }.buttonStyle(.plain).position(points[n-1])
                        .accessibilityLabel("Button \(n), \(names[n-1])").help(names[n-1])
                }
            }
        }.frame(width:400,height:400)
    }
}
