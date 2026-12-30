import SwiftUI

@main
struct PhantomMac: App {
    @StateObject private var engine = Engine()
    var body: some Scene {
        Window("PhantomMac", id: "main") {
            Panel(engine: engine)
                .preferredColorScheme(.dark)
                .tint(iris)
                .onDisappear { engine.stop() }
                .onAppear { NSApp.activate(ignoringOtherApps: true) }
        }.windowResizability(.contentSize)
    }
}

struct DetailLine: View {
    let title: String
    let value: String
    init(_ title: String, value: String) { self.title = title; self.value = value }
    var body: some View {
        HStack { Text(title).foregroundStyle(.secondary); Spacer(); Text(value).monospacedDigit() }
    }
}

struct Panel: View {
    @ObservedObject var engine: Engine
    @StateObject private var hardware = HardwareState()
    @AppStorage("preview.effect") private var effect = Effect.solid
    @AppStorage("preview.hue") private var hue = 0.0
    @AppStorage("preview.brightness") private var brightness = 0.85
    @AppStorage("preview.speed") private var speed = 1.0
    @State private var draft: LightingSettings?
    private var saved: LightingSettings {
        LightingSettings(effect:effect,hue:hue,brightness:brightness,speed:speed)
    }
    private var preview: LightingSettings {
        page == 3 ? draft ?? saved : saved
    }
    private var pending: Bool { preview != saved }
    private var settings: Binding<LightingSettings> {
        Binding(get:{ preview },set:{ draft = $0 })
    }
    private func applyLighting() {
        let choice = preview
        effect = choice.effect
        hue = choice.hue
        brightness = choice.brightness
        speed = choice.speed
        draft = nil
    }
    @State private var page = 0
    @State private var selected = 3
    @State private var history: [Int] = []
    @State private var interval = Device().interval
    @State private var reset = false
    let timer = Timer.publish(every: 2, on: .main, in: .common).autoconnect()
    var connected: Bool { !engine.available.isEmpty }
    var body: some View {
        VStack(spacing:0) {
            HStack {
                artwork("Fox").resizable().frame(width:50,height:50).clipShape(RoundedRectangle(cornerRadius:11))
                VStack(alignment:.leading,spacing:3) {
                    Text("Phantom 2").font(.system(size:21,weight:.bold))
                    HStack(spacing:6) {
                        Circle().fill(connected ? Color.mint : iris).frame(width:6,height:6)
                        Text(connected ? "Connected" : "Disconnected").foregroundStyle(.secondary).font(.callout)
                    }
                }
                Spacer()
                ForEach([0,4,3,1,2],id:\.self) { item in
                    Button { page = item } label: {
                        Label(["Buttons","Test","Device","Preview","Lighting"][item],
                              systemImage:["computermouse","cursorarrow.click","cpu","eye","lightbulb"][item])
                            .font(.system(size:13,weight:.semibold)).padding(.horizontal,10).frame(height:35)
                            .foregroundStyle(page == item ? .white : Color(white:0.73))
                            .background(page == item ? crimson : .clear,in:RoundedRectangle(cornerRadius:9))
                            .contentShape(Rectangle())
                    }.buttonStyle(.plain).accessibilityAddTraits(page == item ? .isSelected : [])
                }
            }.padding(.horizontal,26).frame(height:82)
            Divider()
            HStack(spacing:0) {
                VStack(spacing:0) {
                    if page == 4 {
                        artwork("Phantom2").resizable().scaledToFit().frame(width:390,height:400)
                        Text("Product photo · Live LED state unavailable").font(.callout).foregroundStyle(.secondary).padding(.top,18)
                    } else {
                    MouseDiagram(chosen:selected, showButtons:page != 3, effect:preview.effect, hue:preview.hue, brightness:preview.brightness, speed:preview.speed) { n in selected = n; page = 0 }
                    Text(page == 3 ? "\(preview.effect.rawValue)  ·  \(pending ? "Preview" : "Applied in PhantomMac")" : "Select a number to inspect a switch.").foregroundStyle(.secondary).font(.callout).padding(.top,18)
                    }
                }.frame(width:396,height:490)
                .background(RadialGradient(colors:[crimson.opacity(0.32),.black],center:.center,startRadius:0,endRadius:240))
                Divider()
                VStack(alignment:.leading,spacing:16) {
                    if page == 4 { HardwarePanel(mouse:hardware) }
                    else if page == 0 { assignments }
                    else if page == 1 { test }
                    else if page == 3 {
                        LightingPanel(effect:settings.effect,hue:settings.hue,brightness:settings.brightness,speed:settings.speed)
                    } else { device }
                    Spacer(minLength:0)
                }.padding(30).frame(width:444,height:490,alignment:.topLeading).background(Color(white:0.065))
            }.frame(height:490)
            Divider()
            HStack(spacing:10) {
                if page == 4 { HardwareFooter(mouse:hardware) }
                else if page == 3 {
                    Image(systemName:pending ? "eye" : "checkmark.circle.fill").foregroundStyle(iris)
                    Text(pending ? "\(preview.effect.rawValue) preview · Unsaved" : "\(effect.rawValue) applied in PhantomMac")
                    if engine.active { Button("Pause shortcuts") { engine.stop() } }
                    Spacer()
                    Button("Revert") { draft = nil }.disabled(!pending)
                    Button(pending ? "Apply to App" : "Applied to App") { applyLighting() }
                        .buttonStyle(.borderedProminent).tint(crimson).foregroundStyle(.white)
                        .controlSize(.large).disabled(!pending)
                } else {
                    Image(systemName:engine.active ? "bolt.fill" : "pause.circle").foregroundStyle(iris)
                    Text(engine.active ? "Shortcuts active" : engine.status == "Paused" ? "Shortcuts paused" : engine.status)
                    Spacer()
                    if page == 1 {
                        Text("Shortcuts stay paused during testing.").foregroundStyle(.secondary)
                    } else {
                        Button(engine.active ? "Pause shortcuts" : "Enable shortcuts") {
                            if engine.active { engine.stop() } else { engine.start() }
                        }.buttonStyle(.borderedProminent).tint(crimson).foregroundStyle(.white)
                        .controlSize(.large).disabled(!connected && !engine.active)
                    }
                }
            }.frame(height:62).padding(.horizontal,26)
        }.frame(width:841).background(ink)
        .onChange(of:page) { _,value in
            if value == 4 { engine.stop() }
            if value == 1 { engine.stop(); history = []; selected = 0 }
            else if selected == 0 { selected = 3 }
        }
        .onReceive(timer) { _ in engine.refresh(); let probe = Device(); interval = probe.interval; hardware.target = probe.controlID }
    }

    @ViewBuilder var assignments: some View {
        HStack {
            Text("Button settings").font(.title2.bold())
            Spacer()
            Button { reset = true } label: { Image(systemName:"arrow.counterclockwise") }
                .help("Reset this profile").accessibilityLabel("Reset profile")
                .alert("Reset \(engine.profile) shortcuts?",isPresented:$reset) {
                    Button("Cancel",role:.cancel) {}
                    Button("Reset",role:.destructive) { for n in 3...5 { engine.set(n,.standard) } }
                }
        }
        Picker("Profile",selection:$engine.profile) {
            ForEach(["Everyday","Coding","Gaming","Custom"],id:\.self) { Text($0) }
        }.labelsHidden().pickerStyle(.segmented)
        VStack(spacing:6) {
            ForEach(3...5,id:\.self) { n in
                HStack(spacing:10) {
                    Button { selected = n } label: {
                        HStack(spacing:10) {
                            Text(String(n)).font(.body.bold()).frame(width:24,height:24)
                                .background(selected == n ? iris : .white.opacity(0.10),in:Circle())
                                .foregroundStyle(selected == n ? ink : .white)
                            Text(names[n-1])
                        }
                    }.buttonStyle(.plain)
                    Spacer()
                    Picker(names[n-1],selection:Binding(get:{engine.action(n)},set:{selected = n; engine.set(n,$0)})) {
                        ForEach(Action.allCases,id:\.self) { Text($0.rawValue) }
                    }.labelsHidden().frame(width:135)
                }.padding(.horizontal,12).frame(height:48)
                .background(selected == n ? iris.opacity(0.13) : .white.opacity(0.045),in:RoundedRectangle(cornerRadius:10))
            }
        }
        if (1...8).contains(selected) {
            VStack(alignment:.leading,spacing:5) {
                Text("\(selected)  ·  \(names[selected-1])").font(.headline).foregroundStyle(iris)
                Text(hint).fixedSize(horizontal:false,vertical:true).foregroundStyle(.secondary)
            }
        }
        Divider()
        DetailLine("Last input",value:engine.last)
        Text("Saved on this Mac. When enabled, these shortcuts affect all connected mice and require Accessibility access.")
            .font(.callout).foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)
    }

    var hint: String {
        switch selected {
        case 1,2: return "Primary clicks always keep their normal function."
        case 3: return "Choose an action for pressing the wheel. Scrolling stays unchanged."
        case 4,5: return "Use Test to confirm which side switch sends this number. Choose Default to keep its usual action."
        case 6,7: return "DPI switch. Sensitivity is handled by the mouse. Your physical layout may vary."
        default: return "Fire switch. It may send repeated left clicks instead of a separate button code."
        }
    }

    @ViewBuilder var test: some View {
        Text("Test your buttons").font(.title2.bold())
        Text("Move the pointer into the pad and press one button at a time. Any pointing device can trigger a click.").foregroundStyle(.secondary)
        ZStack {
            RoundedRectangle(cornerRadius:16).fill(iris.opacity(0.09))
                .overlay(RoundedRectangle(cornerRadius:16).stroke(iris.opacity(0.42),style:StrokeStyle(lineWidth:1,dash:[5,5])))
            VStack(spacing:12) {
                Image(systemName:"cursorarrow.click").font(.title).foregroundStyle(iris)
                Text(history.last.map { "Button \($0)" } ?? "Click here").font(.title3.bold())
            }
            ClickPad { n in
                selected = (1...5).contains(n) ? n : 0
                history = Array((history + [n]).suffix(12))
            }
        }.frame(height:155)
        HStack {
            Text("Recent clicks").font(.headline)
            Spacer()
            Button("Clear") { history = []; selected = 0 }.disabled(history.isEmpty)
        }
        HStack(spacing:5) {
            if history.isEmpty { Text("No clicks yet").foregroundStyle(.secondary) }
            ForEach(history.indices,id:\.self) { i in
                Text(String(history[i])).frame(width:25,height:25).background(iris.opacity(0.15),in:Circle())
            }
        }
        Text("1 Left   ·   2 Right   ·   3 Wheel   ·   4 / 5 Side").font(.callout)
        Text(interval > 0 ? "USB interval   \(interval) µs   ·   nominal \(1000000 / interval) Hz" : "USB interval unavailable").font(.headline)
        Text("DPI switches may send no click. Fire may register as several left clicks.").foregroundStyle(.secondary)
    }

    @ViewBuilder var device: some View {
        Text("Device details").font(.title2.bold())
        VStack(spacing:14) {
            DetailLine("USB identifier",value:connected ? "30FA : 1440" : "—")
            Divider()
            DetailLine("Standard buttons",value:connected ? String(engine.available.count) : "—")
            Divider()
            DetailLine("Reported interval",value:interval > 0 ? "\(interval) µs" : "—")
            Divider()
            DetailLine("Nominal polling rate",value:interval > 0 ? "\(1000000 / interval) Hz" : "—")
        }.padding(16).background(.white.opacity(0.05),in:RoundedRectangle(cornerRadius:14))
        Text("The rate comes from the USB interval. Actual movement events can arrive less often.").foregroundStyle(.secondary)
        Label("Mouse controls",systemImage:"slider.horizontal.3").foregroundStyle(iris).font(.headline)
        Text("Open Lighting for hardware effects, DPI stages and indicator colors. Each transfer requires confirmation. Polling and onboard memory editing are unavailable.").foregroundStyle(.secondary)
        Text("PhantomMac   /   0.4.1").font(.caption.monospaced()).foregroundStyle(.secondary)
    }
}
