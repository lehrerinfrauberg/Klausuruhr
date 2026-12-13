// Zeichnet das App-Symbol (1024 px): Uhr + Toilettenampel. Aufruf: swift icon.swift ausgabe.png
import Cocoa

let S: CGFloat = 1024
let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(S), pixelsHigh: Int(S), bitsPerSample: 8,
                           samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB,
                           bytesPerRow: 0, bitsPerPixel: 0)!
NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)

// Hintergrund
let bg = NSBezierPath(roundedRect: NSRect(x: 100, y: 100, width: 824, height: 824), xRadius: 185, yRadius: 185)
NSGradient(starting: NSColor(red: 0.18, green: 0.44, blue: 0.87, alpha: 1),
           ending: NSColor(red: 0.08, green: 0.20, blue: 0.48, alpha: 1))!.draw(in: bg, angle: -90)

// Zifferblatt
let c = NSPoint(x: 450, y: 512), r: CGFloat = 270
NSColor.white.setFill()
NSBezierPath(ovalIn: NSRect(x: c.x - r, y: c.y - r, width: 2 * r, height: 2 * r)).fill()
NSColor(red: 0.08, green: 0.20, blue: 0.48, alpha: 1).setStroke()
for i in 0..<12 {
    let a = CGFloat(i) * .pi / 6, inner: CGFloat = i % 3 == 0 ? 205 : 225
    let p = NSBezierPath(); p.lineWidth = i % 3 == 0 ? 18 : 10; p.lineCapStyle = .round
    p.move(to: NSPoint(x: c.x + inner * sin(a), y: c.y + inner * cos(a)))
    p.line(to: NSPoint(x: c.x + 245 * sin(a), y: c.y + 245 * cos(a))); p.stroke()
}
func hand(_ deg: CGFloat, _ len: CGFloat, _ w: CGFloat, _ col: NSColor) {
    let a = deg * .pi / 180, p = NSBezierPath(); p.lineWidth = w; p.lineCapStyle = .round
    p.move(to: c); p.line(to: NSPoint(x: c.x + len * sin(a), y: c.y + len * cos(a))); col.setStroke(); p.stroke()
}
hand(300, 140, 30, NSColor(red: 0.08, green: 0.20, blue: 0.48, alpha: 1))
hand(60, 205, 22, NSColor(red: 0.08, green: 0.20, blue: 0.48, alpha: 1))
NSColor(red: 0.08, green: 0.20, blue: 0.48, alpha: 1).setFill()
NSBezierPath(ovalIn: NSRect(x: c.x - 26, y: c.y - 26, width: 52, height: 52)).fill()

// Ampel rechts
let box = NSBezierPath(roundedRect: NSRect(x: 735, y: 300, width: 130, height: 290), xRadius: 50, yRadius: 50)
NSColor(red: 0.07, green: 0.09, blue: 0.13, alpha: 1).setFill(); box.fill()
NSColor(red: 0.85, green: 0.19, blue: 0.15, alpha: 1).setFill()
NSBezierPath(ovalIn: NSRect(x: 760, y: 465, width: 80, height: 80)).fill()
NSColor(red: 0.10, green: 0.61, blue: 0.29, alpha: 1).setFill()
NSBezierPath(ovalIn: NSRect(x: 760, y: 345, width: 80, height: 80)).fill()

NSGraphicsContext.restoreGraphicsState()
try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: CommandLine.arguments[1]))
