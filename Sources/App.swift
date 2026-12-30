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
                Image(systemName:"computermouse.fill").font(.title2).foregroundStyle(iris)
                Text("Phantom 2").font(.system(size:21,weight:.semibold))
                Circle().fill(connected ? Color.mint : .orange).frame(width:7,height:7).padding(.leading,8)
                Text(connected ? "Connected" : "Disconnected").foregroundStyle(.secondary)
                Spacer()
                Picker("Section",selection:$page) {
                    Text("Buttons").tag(0)
                    Text("Test").tag(1)
                    Text("Device").tag(2)
                }.labelsHidden().pickerStyle(.segmented).frame(width:290)
            }.padding(.horizontal,26).frame(height:66)
            Divider()
            HStack(spacing:0) {
                VStack(spacing:0) {
                    MouseDiagram(chosen:selected) { n in selected = n; page = 0 }
                    Text("Select a number to inspect a switch.").foregroundStyle(.secondary).font(.callout).padding(.top,18)
                }.frame(width:354,height:464)
                .background(RadialGradient(colors:[iris.opacity(0.24),iris.opacity(0.045)],center:.center,startRadius:0,endRadius:240))
                Divider()
                VStack(alignment:.leading,spacing:16) {
                    if page == 0 { assignments }
                    else if page == 1 { test }
                    else { device }
                    Spacer(minLength:0)
                }.padding(26).frame(width:410,height:464,alignment:.topLeading)
            }.frame(height:464)
            Divider()
            HStack(spacing:10) {
                Image(systemName:engine.active ? "bolt.fill" : "pause.circle").foregroundStyle(iris)
                Text(engine.active ? "Shortcuts active" : engine.status == "Paused" ? "Shortcuts paused" : engine.status)
                Spacer()
                if page == 1 {
                    Text("Shortcuts stay paused during testing.").foregroundStyle(.secondary)
                } else {
                    Button(engine.active ? "Pause shortcuts" : "Enable shortcuts") {
                        if engine.active { engine.stop() } else { engine.start() }
                    }.buttonStyle(.borderedProminent).tint(iris).foregroundStyle(.black)
                    .controlSize(.large).disabled(!connected && !engine.active)
                }
            }.frame(height:62).padding(.horizontal,26)
        }.frame(width:765).background(ink)
        .onChange(of:page) { _,value in
            if value == 1 { engine.stop(); history = []; selected = 0 }
            else if selected == 0 { selected = 3 }
        }
        .onReceive(timer) { _ in engine.refresh(); interval = Device().interval }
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
        Text("Saved on this Mac. When enabled, these shortcuts affect all connected mice and require Accessibility access.")
            .font(.callout).foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)
    }

    var hint: String {
        switch selected {
        case 1,2: return "Primary clicks always keep their normal function."
        case 3: return "Choose an action for pressing the wheel. Scrolling stays unchanged."
        case 4,5: return "Use Test to confirm which side switch sends this number. Choose Default to keep its usual action."
        case 6,7: return "Illustrated DPI switch. Sensitivity is handled by the mouse. Your physical layout may vary."
        default: return "Illustrated fire switch. It may send repeated left clicks instead of a separate button code."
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
                history = Array((history + [n]).suffix(9))
            }
        }.frame(height:155)
        HStack {
            Text("Recent clicks").font(.headline)
            Spacer()
            Button("Clear") { history = []; selected = 0 }.disabled(history.isEmpty)
        }
        HStack {
            if history.isEmpty { Text("No clicks yet").foregroundStyle(.secondary) }
            ForEach(history.indices,id:\.self) { i in
                Text(String(history[i])).frame(width:27,height:27).background(iris.opacity(0.15),in:Circle())
            }
        }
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
        Label("Read-only hardware",systemImage:"lock.fill").foregroundStyle(iris).font(.headline)
        Text("Lighting, DPI, polling and onboard memory stay under mouse control. This app sends no configuration commands.").foregroundStyle(.secondary)
        Text("PhantomMac   /   0.2.0").font(.caption.monospaced()).foregroundStyle(.secondary)
    }
}
