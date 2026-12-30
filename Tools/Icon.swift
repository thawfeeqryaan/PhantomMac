import CoreGraphics
import ImageIO
import Foundation

let source = CGImageSourceCreateWithURL(URL(fileURLWithPath:"Assets/Fox.png") as CFURL,nil)!
let fox = CGImageSourceCreateImageAtIndex(source,0,nil)!
let space = CGColorSpaceCreateDeviceRGB()
for side in [16,32,128,256,512] {
    for scale in [1,2] {
        let width = side * scale
        let c = CGContext(data:nil,width:width,height:width,bitsPerComponent:8,bytesPerRow:0,space:space,bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)!
        let unit = CGFloat(width)/1024
        c.scaleBy(x:unit,y:unit)
        func box(_ x:CGFloat,_ y:CGFloat,_ w:CGFloat,_ h:CGFloat,_ r:CGFloat) -> CGPath {
            CGPath(roundedRect:CGRect(x:x,y:y,width:w,height:h),cornerWidth:r,cornerHeight:r,transform:nil)
        }
        let tile = box(92,92,840,840,190)
        c.saveGState()
        c.addPath(tile)
        c.clip()
        c.interpolationQuality = .high
        c.draw(fox,in:tile.boundingBox)
        c.restoreGState()
        let suffix = scale == 2 ? "@2x" : ""
        let path = "build/Phantom.iconset/icon_\(side)x\(side)\(suffix).png"
        let target = CGImageDestinationCreateWithURL(URL(fileURLWithPath:path) as CFURL,"public.png" as CFString,1,nil)!
        CGImageDestinationAddImage(target,c.makeImage()!,nil)
        precondition(CGImageDestinationFinalize(target))
    }
}

func chunk(_ type: String, _ data: Data) -> Data {
    var size = UInt32(data.count + 8).bigEndian
    return Data(type.utf8) + withUnsafeBytes(of: &size) { Data($0) } + data
}
var payload = Data()
for (key, size) in [("icp4","16x16"),("icp5","32x32"),("ic11","16x16@2x"),("ic12","32x32@2x"),("ic07","128x128"),("ic08","256x256"),("ic09","512x512"),("ic13","128x128@2x"),("ic14","256x256@2x"),("ic10","512x512@2x")] {
    let url = URL(fileURLWithPath:"build/Phantom.iconset/icon_\(size).png")
    payload.append(chunk(key, try Data(contentsOf:url)))
}
try chunk("icns",payload).write(to:URL(fileURLWithPath:"build/Phantom.icns"))
