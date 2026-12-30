import CoreGraphics
import Foundation
import ImageIO

// Prepare the shell and LED mask once at build time, at the photo's native scale.
let url = URL(fileURLWithPath:"Assets/Phantom2.png")
let source = CGImageSourceCreateWithURL(url as CFURL,nil)!
let photo = CGImageSourceCreateImageAtIndex(source,0,nil)!
precondition(photo.width == 800 && photo.height == 800)
func context() -> CGContext {
    CGContext(data:nil,width:800,height:800,bitsPerComponent:8,bytesPerRow:3200,
        space:CGColorSpace(name:CGColorSpace.sRGB)!,bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)!
}
let shell = context(), leds = context()
shell.draw(photo,in:CGRect(x:0,y:0,width:800,height:800))
let pixels = shell.data!.assumingMemoryBound(to:UInt8.self)
let mask = leds.data!.assumingMemoryBound(to:UInt8.self)
for (xs,ys) in [(350...450,130...260),(340...450,580...660)] {
    var count = 0
    for y in ys {
        for x in xs {
            let i = (800*y+x)*4
            let low = min(pixels[i],pixels[i+1],pixels[i+2])
            let high = max(pixels[i],pixels[i+1],pixels[i+2])
            guard high-low > 15 else { continue }
            for k in 0...2 { pixels[i+k] = 24 }
            for k in 0...3 { mask[i+k] = high }
            count += 1
        }
    }
    precondition(count > 1000)
}
for (name,layer) in [("Shell",shell),("LEDs",leds)] {
    let output = URL(fileURLWithPath:"build/\(name).png")
    let dest = CGImageDestinationCreateWithURL(output as CFURL,"public.png" as CFString,1,nil)!
    CGImageDestinationAddImage(dest,layer.makeImage()!,nil)
    precondition(CGImageDestinationFinalize(dest))
}
