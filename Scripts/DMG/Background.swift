import AppKit

let destination = CommandLine.arguments[1]
let version = CommandLine.arguments[2]
for scale in [1, 2] {
    let bitmap = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: 620*scale, pixelsHigh: 360*scale,
        bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
        colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    let ctx = NSGraphicsContext(bitmapImageRep: bitmap)!
    NSGraphicsContext.current = ctx
    ctx.cgContext.scaleBy(x: CGFloat(scale), y: CGFloat(scale))
    func color(_ n: Int) -> NSColor {
        NSColor(srgbRed: CGFloat(n >> 16)/255, green: CGFloat((n >> 8)&255)/255,
                blue: CGFloat(n&255)/255, alpha: 1)
    }
    func text(_ value: String, _ y: CGFloat, _ size: CGFloat, _ weight: NSFont.Weight, _ ink: Int) {
        let t = NSAttributedString(string: value, attributes: [
            .font: NSFont.systemFont(ofSize: size, weight: weight), .foregroundColor: color(ink)])
        t.draw(at: NSPoint(x: round((620 - t.size().width)/2), y: y))
    }
    NSGradient(starting: color(0xe6f0ff), ending: color(0xf6fffe))!.draw(
        in: NSRect(x: 0, y: 0, width: 620, height: 360), angle: 30)
    NSGradient(starting: color(0x11162b), ending: color(0x163962))!.draw(
        in: NSRect(x: 0, y: 250, width: 620, height: 110), angle: 15)
    for (i, height) in [6,12,20,10,5,12,16,9,5].enumerated() {
        let h = CGFloat(height)
        color(i < 5 ? 0x4ef3cb : 0x86baff).setFill()
        NSBezierPath(roundedRect: NSRect(x: 276+CGFloat(i)*8,y: 331-h/2,width: 4,height: h),
                     xRadius: 2,yRadius: 2).fill()
    }
    text("SmartTouchBar", 283, 28, .semibold, 0xffffff)
    text("v\(version)    ·    Apple silicon  /  Intel    ·    macOS 14+", 264, 12, .medium, 0xafd9fa)
    let arrow = NSBezierPath()
    arrow.move(to: NSPoint(x: 269,y: 169))
    arrow.line(to: NSPoint(x: 351,y: 169))
    arrow.move(to: NSPoint(x: 336,y: 184))
    arrow.line(to: NSPoint(x: 351,y: 169))
    arrow.line(to: NSPoint(x: 336,y: 154))
    arrow.lineWidth = 4
    arrow.lineCapStyle = .round
    arrow.lineJoinStyle = .round
    color(0x3476cf).setStroke()
    arrow.stroke()
    text("将 SmartTouchBar 拖入右侧的「应用程序」文件夹", 41, 16, .semibold, 0x172c4e)
    text("Drag SmartTouchBar to Applications", 20, 13, .regular, 0x425e7d)
    let suffix = scale == 1 ? "" : "@2x"
    try bitmap.representation(using: .png, properties: [:])!.write(
        to: URL(fileURLWithPath: destination + "/background" + suffix + ".png"))
}
