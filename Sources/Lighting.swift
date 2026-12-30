import SwiftUI

struct LightingPanel: View {
    @Binding var effect: Effect
    @Binding var hue: Double
    @Binding var brightness: Double
    @Binding var speed: Double
    @Environment(\.accessibilityReduceMotion) private var reduced
    private func select(_ mode: Effect) {
        effect = mode
        if brightness == 0 && mode != .off { brightness = 0.85 }
        if mode == .ember { hue = 0 }
        if mode == .aurora { hue = 0.4 }
    }

    var body: some View {
        VStack(alignment:.leading, spacing:14) {
            HStack {
                Text("RGB preview").font(.title2.bold())
                Spacer()
                Button("Reset") { effect = .solid; hue = 0; brightness = 0.85; speed = 1 }
            }
            Text("Choose an effect, then click Apply to App to save it on this Mac.")
                .font(.callout).foregroundStyle(.secondary)
            LazyVGrid(columns:Array(repeating:GridItem(.flexible()),count:4),spacing:8) {
                ForEach(Effect.allCases,id:\.self) { mode in
                    Button { select(mode) } label: {
                        VStack(spacing:5) {
                            Image(systemName:mode.symbol).font(.system(size:16,weight:.medium))
                                .foregroundStyle(mode == effect ? iris : Color(white:0.8))
                            Text(mode.rawValue).font(.callout.weight(.medium))
                        }.frame(maxWidth:.infinity).frame(height:55)
                        .background(mode == effect ? crimson.opacity(0.24) : .white.opacity(0.06),in:RoundedRectangle(cornerRadius:9))
                        .overlay(RoundedRectangle(cornerRadius:9).stroke(mode == effect ? iris : .clear))
                        .contentShape(Rectangle())
                    }.buttonStyle(.plain).accessibilityLabel(mode.rawValue)
                        .accessibilityAddTraits(mode == effect ? .isSelected : [])
                }
            }
            HStack {
                Text("Color")
                Spacer()
                ForEach(0..<8,id:\.self) { i in
                    let h = Double(i)/8
                    Button {
                        hue = h
                        if effect == .off { effect = .solid }
                        if brightness == 0 { brightness = 0.85 }
                    } label: {
                        Circle().fill(Color(hue:h,saturation:0.91,brightness:1))
                            .frame(width:22,height:22).padding(3)
                            .overlay(Circle().stroke(hue == h && effect != .off ? Color.white : .clear,lineWidth:2))
                    }.buttonStyle(.plain)
                        .accessibilityLabel(["Red","Amber","Lime","Green","Cyan","Blue","Violet","Pink"][i])
                }
            }
            Grid(horizontalSpacing:16,verticalSpacing:10) {
                GridRow {
                    Text("Hue").gridColumnAlignment(.leading)
                    Slider(value:$hue).accessibilityLabel("Hue")
                    Text("\(Int(hue*360))°").gridColumnAlignment(.trailing)
                }.disabled(effect == .off)
                GridRow {
                    Text("Brightness")
                    Slider(value:$brightness).accessibilityLabel("Brightness")
                    Text("\(Int(brightness*100))%")
                }.disabled(effect == .off)
                GridRow {
                    Text("Speed")
                    Slider(value:$speed,in:0.5...2,step:0.25).accessibilityLabel("Speed")
                    Text(String(format:"%g×",speed))
                }.disabled(reduced || !effect.animated)
            }.monospacedDigit()
            Divider()
            VStack(alignment:.leading,spacing:6) {
                Text("Preview only. Open Lighting for physical mouse controls.").font(.callout).foregroundStyle(.secondary)
                if reduced { Text("Reduce Motion pauses animation.").font(.callout) }
                Link("Change mouse LEDs with EvoFox software ↗",destination:URL(string:"https://www.amkette.com/pages/evofox-phantom-2-help")!)
            }
        }
    }
}
