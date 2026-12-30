import CoreGraphics
import ImageIO
import Foundation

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
        let grad = CGGradient(colorSpace:space, colorComponents:[0.78,0.75,1,1,0.49,0.44,0.92,1],locations:[0,1],count:2)!
        c.drawLinearGradient(grad,start:CGPoint(x:250,y:915),end:CGPoint(x:700,y:100),options:[.drawsAfterEndLocation,.drawsBeforeStartLocation])
        c.restoreGState()
        c.addPath(box(307,201,410,622,200))
        c.setFillColor(red:0.075,green:0.07,blue:0.11,alpha:1)
        c.fillPath()
        c.setFillColor(red:0.77,green:0.73,blue:1,alpha:1)
        c.addPath(box(481,577,62,148,31))
        c.fillPath()
        c.setLineWidth(32)
        c.setLineCap(.round)
        c.setStrokeColor(red:0.77,green:0.73,blue:1,alpha:1)
        for x in [407,480,553] {
            c.move(to:CGPoint(x:x,y:366))
            c.addLine(to:CGPoint(x:x+64,y:464))
        }
        c.strokePath()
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
