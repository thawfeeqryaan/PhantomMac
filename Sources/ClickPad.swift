import SwiftUI
final class TestArea: NSView {
    var report: (Int) -> Void = { _ in }
    override func mouseDown(with event: NSEvent) { report(1) }
    override func rightMouseDown(with event: NSEvent) { report(2) }
    override func otherMouseDown(with event: NSEvent) { report(event.buttonNumber+1) }
}
struct ClickPad: NSViewRepresentable {
    let report: (Int) -> Void
    func makeNSView(context: Context) -> TestArea { TestArea() }
    func updateNSView(_ view: TestArea, context: Context) { view.report = report }
}
