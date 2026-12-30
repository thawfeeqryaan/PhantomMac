// hdiutil makehybrid adds (-1,-1) Finder positions to every HFS+ record.
// Normalize only these positions in the staging image's catalog leaf entries.
// The mounted app must pass codesign --verify --strict after packaging.
import Foundation
let image = URL(fileURLWithPath: CommandLine.arguments[1])
var data = try Data(contentsOf: image)
func word(_ p: Int) -> Int { Int(data[p]) * 256 + Int(data[p+1]) }
func long(_ p: Int) -> Int { word(p) * 65536 + word(p+2) }
precondition(word(0) == 0x4552)
let sector = word(2)
let partitions = long(sector+4)
let candidates = (1...partitions).map { $0 * sector }.filter {
    data[($0+48)..<($0+57)].elementsEqual("Apple_HFS".utf8)
}
precondition(candidates.count == 1)
let volume = long(candidates[0]+8) * sector
let header = volume + 1024
precondition(word(header) == 0x482b)
let block = long(header+40)
let catalog = header + 272
let base = volume + block * long(catalog+16)
let length = block * long(catalog+20)
let size = word(base+32)
let count = long(base+36)
precondition(size >= 512 && count*size <= length && base+length <= data.count)
var changed = 0
for i in 0..<count {
    let node = base+i*size
    guard data[node+8] == 255 else { continue }
    for index in 0..<word(node+10) {
        let key = node+word(node+size-2*(index+1))
        let record = key+2+word(key)
        guard word(record) == 1 || word(record) == 2 else { continue }
        let position = record + 58
        precondition(position+4 <= node+size)
        if long(position) == 0xffffffff {
            data.replaceSubrange(position..<(position+4), with:[0,0,0,0])
            changed += 1
        }
    }
}
try data.write(to:image,options:.atomic)
print("Normalized Finder positions:",changed)
