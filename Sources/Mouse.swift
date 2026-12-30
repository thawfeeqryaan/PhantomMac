import SwiftUI

let iris = Color(red: 0.73, green: 0.69, blue: 1)
let ink = Color(red: 0.082, green: 0.084, blue: 0.102)
let names = ["Left click", "Right click", "Wheel click", "Rear side", "Front side", "DPI +", "DPI −", "Fire"]

// Fixed coordinates keep the switch numbers anchored to the drawing.
struct MouseDiagram: View {
    let chosen: Int
    var select: (Int) -> Void
    private let points: [CGPoint] = [
        .init(x:119,y:76), .init(x:229,y:76), .init(x:174,y:99),
        .init(x:65,y:208), .init(x:65,y:154), .init(x:174,y:162),
        .init(x:174,y:204), .init(x:73,y:107)
    ]
    var body: some View {
        ZStack(alignment: .topLeading) {
            MouseShell().allowsHitTesting(false)
            ForEach(1...8, id: \.self) { n in
                Button { select(n) } label: {
                    Text(String(n)).font(.system(size: 12,weight: .bold,design: .rounded))
                        .frame(width: 25,height: 25)
                        .foregroundStyle(chosen == n ? ink : .white)
                        .background(chosen == n ? iris : Color(white: 0.13), in: Circle())
                        .overlay(Circle().stroke(chosen == n ? iris : .white.opacity(0.47)))
                        .shadow(color: chosen == n ? iris.opacity(0.7) : .black, radius: chosen == n ? 9 : 3)
                        .frame(width: 36,height: 36).contentShape(Circle())
                }.buttonStyle(.plain).position(points[n-1])
                .accessibilityLabel("Button \(n), \(names[n-1])").help(names[n-1])
            }
        }.frame(width: 348,height: 386)
    }
}

struct MouseShell: View {
    var body: some View {
        Canvas { c, _ in
            func rect(_ x: CGFloat,_ y: CGFloat,_ w: CGFloat,_ h: CGFloat,_ r: CGFloat) -> Path {
                Path(roundedRect: CGRect(x:x,y:y,width:w,height:h), cornerRadius:r)
            }
            func paint(_ path: Path,_ shades: [Double],_ a: CGPoint,_ b: CGPoint) {
                c.fill(path, with: .linearGradient(Gradient(colors: shades.map { Color(white:$0) }),startPoint:a,endPoint:b))
                c.stroke(path,with:.color(.white.opacity(0.19)),lineWidth:0.8)
            }
            paint(rect(169,-20,10,70,4),[0.02,0.2,0.04],.init(x:169,y:0),.init(x:179,y:0))
            var shell = Path()
            shell.move(to:.init(x:174,y:24))
            for (x,y,a,b,d,e) in [(274,93,241,24,269,43),(270,203,280,144,263,164),(276,309,278,246,287,276),(174,370,265,353,222,370),(72,309,126,370,83,353),(78,203,61,276,70,246),(74,93,85,164,68,144),(174,24,79,43,107,24)] {
                shell.addCurve(to:.init(x:x,y:y),control1:.init(x:a,y:b),control2:.init(x:d,y:e))
            }
            shell.closeSubpath()
            c.drawLayer { layer in
                layer.addFilter(.shadow(color:.black.opacity(0.65),radius:14,y:13))
                layer.fill(shell,with:.color(.black))
            }
            paint(shell,[0.03,0.17,0.07,0.025,0.13,0.02],.init(x:65,y:0),.init(x:283,y:0))
            var cap = Path()
            cap.move(to:.init(x:91,y:171))
            cap.addQuadCurve(to:.init(x:257,y:171),control:.init(x:174,y:201))
            cap.addCurve(to:.init(x:174,y:360),control1:.init(x:247,y:235),control2:.init(x:322,y:354))
            cap.addCurve(to:.init(x:91,y:171),control1:.init(x:26,y:354),control2:.init(x:101,y:235))
            c.fill(cap,with:.radialGradient(Gradient(colors:[Color(white:0.24), Color(white:0.115),Color(white:0.045)]), center:.init(x:144,y:232),startRadius:0,endRadius:143))
            c.stroke(cap,with:.color(.white.opacity(0.22)),lineWidth:0.9)
            for mirrored in [false,true] {
                var key = Path()
                key.move(to:.init(x:169,y:28))
                key.addCurve(to:.init(x:91,y:166),control1:.init(x:58,y:27),control2:.init(x:77,y:101))
                key.addLine(to:.init(x:156,y:178))
                key.addLine(to:.init(x:158,y:66))
                key.addLine(to:.init(x:170,y:58))
                key.closeSubpath()
                if mirrored { key = key.applying(.init(a:-1,b:0,c:0,d:1,tx:348,ty:0)) }
                paint(key,[0.25,0.15,0.06],.init(x:125,y:29),.init(x:175,y:177))
            }
            paint(rect(157,59,34,166,15),[0.03,0.12,0.02],.init(x:157,y:0),.init(x:191,y:0))
            c.fill(rect(162,69,24,60,11),with:.color(iris))
            c.fill(rect(165,69,18,60,8),with:.color(.black))
            for y in stride(from:75,through:123,by:4) {
                c.fill(rect(167,CGFloat(y),14,2,1),with:.color(Color(white:0.29)))
            }
            for y: CGFloat in [144,185] { c.fill(rect(160,y,28,37,7),with:.color(.black)) }
            for y: CGFloat in [88,134,186] {
                paint(rect(y == 88 ? 69 : 73,y,10,38,5),[0.3,0.05],.init(x:70,y:y),.init(x:79,y:y))
            }
            var rim = Path()
            rim.move(to:.init(x:78,y:311))
            rim.addCurve(to:.init(x:270,y:311),control1:.init(x:99,y:383),control2:.init(x:249,y:383))
            c.drawLayer { l in
                l.addFilter(.shadow(color:iris,radius:5))
                l.stroke(rim,with:.color(iris),lineWidth:2)
            }
            for i in 0...2 {
                let x = CGFloat(149+i*16)
                var line = Path()
                line.move(to:.init(x:x,y:288))
                line.addLine(to:.init(x:x+13,y:267))
                c.stroke(line,with:.color(iris.opacity(0.82)),style:.init(lineWidth:4,lineCap:.round))
            }
        }
    }
}
