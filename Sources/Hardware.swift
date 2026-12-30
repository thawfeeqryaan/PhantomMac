import SwiftUI
import IOKit

final class HardwareState: ObservableObject {
    @Published var target = Device().controlID {
        didSet {
            if target != oldValue {
                allowed = false
                blocked = false
                request = nil
                result = "Connection changed. Check access again."
            }
        }
    }
    @Published private(set) var allowed = false
    @Published private(set) var blocked = false
    @Published var section = 0
    @Published var mode = 6
    @Published var speed = 3
    @Published var brightness = 4
    @Published var stage = 1
    @Published var red = 2
    @Published var green = 14
    @Published var blue = 11
    @Published var request: HardwareRequest?
    @Published private(set) var busy = false
    @Published private(set) var result = "Check access before sending a command."

    func checkAccess() {
        guard let target, !busy else { return }
        busy = true
        allowed = false
        result = "Checking USB access…"
        DispatchQueue.global(qos:.userInitiated).async {
            let code = Device().checkAccess(target:target)
            DispatchQueue.main.async {
                self.busy = false
                guard self.target == target else { return }
                self.allowed = code == kIOReturnSuccess
                self.blocked = code == kIOReturnNotPermitted || code == kIOReturnNotPrivileged
                if self.allowed {
                    self.result = "USB opened successfully. No command sent."
                } else if self.blocked {
                    self.result = String(format:"USB blocked (0x%08x). Input Monitoring: %@",code,
                        CGPreflightListenEventAccess() ? "allowed" : "not granted")
                } else {
                    self.result = String(format:"Cannot open mouse (0x%08x). No command sent.",code)
                }
            }
        }
    }

    func review() {
        guard let target, allowed, !busy else { return }
        let command: LiveCommand
        let summary: String
        switch section {
        case 0:
            command = .lights(mode:mode,speed:speed,brightness:brightness)
            summary = "\(hardwareModes[mode]) · speed \(speed)/5 · brightness \(brightness)/5"
        case 1:
            command = .stage(stage)
            summary = "Switch sensitivity to DPI stage \(stage)"
        default:
            command = .indicator(stage:stage,red:red,green:green,blue:blue)
            summary = "Stage \(stage) indicator · RGB \(red), \(green), \(blue)"
        }
        request = HardwareRequest(command:command,target:target,summary:summary)
    }

    func confirm(_ selection: HardwareRequest) {
        guard allowed, selection.target == target, !busy else { return }
        busy = true
        result = "Sending one report…"
        DispatchQueue.global(qos:.userInitiated).async {
            let message = Device().sendConfirmed(selection)
            DispatchQueue.main.async {
                guard self.target == selection.target else { self.busy = false; return }
                if message.hasPrefix("Access denied") {
                    self.allowed = false
                    self.blocked = true
                }
                self.result = message
                self.busy = false
            }
        }
    }
}

struct HardwarePanel: View {
    @ObservedObject var mouse: HardwareState
    var body: some View {
        VStack(alignment:.leading,spacing:16) {
            Text("Mouse controls").font(.title2.bold())
            Picker("Hardware setting",selection:$mouse.section) {
                Text("Lighting").tag(0)
                Text("DPI stage").tag(1)
                Text("Indicator").tag(2)
            }.labelsHidden().pickerStyle(.segmented)
            if mouse.section == 0 {
                LazyVGrid(columns:[GridItem(.flexible()),GridItem(.flexible())],spacing:6) {
                    ForEach(hardwareModes.indices,id:\.self) { i in
                        Button { mouse.mode = i } label: {
                            HStack {
                                Text(hardwareModes[i])
                                Spacer()
                                if mouse.mode == i { Image(systemName:"checkmark").foregroundStyle(iris) }
                            }.padding(.horizontal,12).frame(height:34)
                                .background(mouse.mode == i ? crimson.opacity(0.24) : .white.opacity(0.06),in:RoundedRectangle(cornerRadius:8))
                                .overlay(RoundedRectangle(cornerRadius:8).stroke(mouse.mode == i ? iris : .clear))
                                .contentShape(Rectangle())
                        }.buttonStyle(.plain).accessibilityLabel(hardwareModes[i])
                            .accessibilityAddTraits(mouse.mode == i ? .isSelected : [])
                    }
                }
                Stepper("Speed   \(mouse.speed)/5",value:$mouse.speed,in:0...5)
                Stepper("Brightness   \(mouse.brightness)/5",value:$mouse.brightness,in:1...5)
            } else {
                Text(mouse.section == 1 ? "Select one of the six sensitivity stages stored on your mouse." :
                        "Choose the indicator color for one DPI stage. Each channel ranges from 0 to 15.")
                Picker("Stage",selection:$mouse.stage) {
                    ForEach(1...6,id:\.self) { Text(String($0)) }
                }.pickerStyle(.segmented)
                if mouse.section == 2 {
                    HStack(spacing:20) {
                        Circle().fill(Color(red:Double(mouse.red)/15,green:Double(mouse.green)/15,blue:Double(mouse.blue)/15))
                            .frame(width:58,height:58).overlay(Circle().stroke(.white.opacity(0.3)))
                        VStack(spacing:12) {
                            Stepper("Red   \(mouse.red)",value:$mouse.red,in:0...15)
                            Stepper("Green   \(mouse.green)",value:$mouse.green,in:0...15)
                            Stepper("Blue   \(mouse.blue)",value:$mouse.blue,in:0...15)
                        }
                    }
                }
            }
            Divider()
            Text("Experimental · These are selected values. The mouse does not report its current settings here.")
                .foregroundStyle(.secondary).font(.callout).fixedSize(horizontal:false,vertical:true)
            Text("An earlier transfer was followed by a click failure. The cause is unknown.").font(.callout)
                .foregroundStyle(iris).fixedSize(horizontal:false,vertical:true)
        }.disabled(mouse.busy)
    }
}

struct HardwareFooter: View {
    @ObservedObject var mouse: HardwareState
    var body: some View {
        HStack {
            Image(systemName:"cable.connector").foregroundStyle(iris)
            Text(mouse.target == nil ? "Connect one compatible Phantom 2." : mouse.result)
            Spacer()
            if mouse.blocked {
                Button("Input Monitoring…") {
                    NSWorkspace.shared.open(URL(string:"x-apple.systempreferences:com.apple.preference.security?Privacy_ListenEvent")!)
                }
                Button("Show App") {
                    NSWorkspace.shared.activateFileViewerSelecting([Bundle.main.bundleURL])
                }
            }
            Button("Check Access") { mouse.checkAccess() }
                .disabled(mouse.target == nil || mouse.busy)
                .help("Open and close the mouse control interface without sending any command.")
            if !mouse.blocked {
                Button("Apply to Mouse…") { mouse.review() }
                .buttonStyle(.borderedProminent).tint(crimson).controlSize(.large)
                .disabled(!mouse.allowed || mouse.busy)
            }
        }
        .alert("Send one command to your Phantom 2?",isPresented:Binding(
            get:{ mouse.request != nil },set:{ if !$0 { mouse.request = nil } }),
            presenting:mouse.request) { selection in
                Button("Cancel",role:.cancel) {}
                Button("Send",role:.destructive) { mouse.confirm(selection) }
        } message: { selection in
            let hex = (selection.command.bytes ?? []).map { String(format:"%02X",$0) }.joined(separator:" ")
            Text("\(selection.summary)\n\nOnly send to a confirmed EvoFox Phantom 2. Other mice share this USB ID. A previous transfer was followed by a click failure. The cause is unknown.\n\nUSB report  \(hex)")
        }
    }
}
