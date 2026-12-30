import Foundation

precondition(LiveCommand.stage(1).bytes == [7,16,1,0,0,0,0,0])
precondition(LiveCommand.stage(6).bytes == [7,16,1,5,0,0,0,0])
for i in [-1,0,7,256] { precondition(LiveCommand.stage(i).bytes == nil) }
precondition(LiveCommand.indicator(stage: 3, red: 12, green: 4, blue: 5).bytes == [7,20,68,197,0,0,0,0])
precondition(LiveCommand.indicator(stage: 3, red: 16, green: 4, blue: 5).bytes == nil)
var unique = Set<[UInt8]>()
for m in 0...7 {
    for s in 0...5 {
        for b in 1...5 {
            let packet = LiveCommand.lights(mode: m, speed: s, brightness: b).bytes!
            precondition(packet.count == 8 && packet[0] == 7 && packet[1] == 19)
            unique.insert(packet)
        }
    }
}
precondition(unique.count == 240)
precondition(LiveCommand.lights(mode: 8, speed: 3, brightness: 3).bytes == nil)
precondition(LiveCommand.lights(mode: 1, speed: 7, brightness: 3).bytes == nil)
precondition(LiveCommand.lights(mode: 1, speed: 3, brightness: 0).bytes == nil)
var map = Mapping()
var sent = [UInt16]()
func click(_ button: Int, _ down: Bool, _ action: Action) -> Bool {
    map.handle(button, down: down, action: action) { sent.append($0); return true }
}
for i in [1,2,6,7] { precondition(!click(i,true,.copy)) }
precondition(!click(3,true,.standard))
precondition(click(4,true,.copy))
precondition(click(4,true,.copy))
precondition(click(4,false,.standard))
precondition(!click(4,false,.copy))
precondition(sent == [8])
precondition(!map.handle(5,down: true,action: .paste) { _ in false })
print("PASS: 240 lighting combinations, stage and colour bounds, shortcut safety")
if CommandLine.arguments.contains("--inspect") {
    let device = Device()
    print("Buttons:", device.ids, "Control interface:", device.control != nil, "Interval (µs):", device.interval)
}
