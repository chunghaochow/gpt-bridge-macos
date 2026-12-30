import Cocoa

// Draw a folded G at each macOS icon scale.
let folder = URL(fileURLWithPath: CommandLine.arguments[1])
for size in [16, 32, 128, 256, 512] {
  for scale in [1, 2] {
    let pixels = size * scale
    let canvas = NSBitmapImageRep(
      bitmapDataPlanes: nil, pixelsWide: pixels, pixelsHigh: pixels,
      bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
      colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: canvas)
    let transform = NSAffineTransform()
    transform.scale(by: CGFloat(pixels) / 100)
    transform.concat()
    let base = NSBezierPath(roundedRect: NSMakeRect(9, 9, 82, 82), xRadius: 19, yRadius: 19)
    NSGraphicsContext.saveGraphicsState()
    let shadow = NSShadow()
    shadow.shadowOffset = NSSize(width: 0, height: -1)
    shadow.shadowBlurRadius = 2.2
    shadow.shadowColor = NSColor.black.withAlphaComponent(0.23)
    shadow.set()
    NSColor.white.setFill()
    base.fill()
    NSGraphicsContext.restoreGraphicsState()
    NSGradient(starting: NSColor(white: 0.95, alpha: 1), ending: .white)!.draw(in: base, angle: 90)
    let ink = NSColor(srgbRed: 0.12, green: 0.13, blue: 0.19, alpha: 1)
    let silver = NSColor(srgbRed: 0.42, green: 0.44, blue: 0.53, alpha: 1)
    func ribbon(_ p: NSBezierPath, _ width: CGFloat) {
      p.lineCapStyle = .round
      p.lineJoinStyle = .round
      p.lineWidth = width
      ink.setStroke()
      p.stroke()
      if pixels >= 48 {
        NSGraphicsContext.saveGraphicsState()
        let t = NSAffineTransform()
        t.translateX(by: 0, yBy: 0.6)
        t.concat()
        p.lineWidth = width * 0.57
        silver.setStroke()
        p.stroke()
        NSGraphicsContext.restoreGraphicsState()
      }
    }
    let g = NSBezierPath()
    func line(_ x: CGFloat, _ y: CGFloat) { g.line(to: NSPoint(x: x, y: y)) }
    func bend(_ x: CGFloat, _ y: CGFloat, _ a: CGFloat, _ b: CGFloat, _ c: CGFloat, _ d: CGFloat) {
      g.curve(
        to: NSPoint(x: x, y: y), controlPoint1: NSPoint(x: a, y: b),
        controlPoint2: NSPoint(x: c, y: d))
    }
    g.move(to: NSPoint(x: 75, y: 63))
    bend(69, 70, 74, 66, 72, 68)
    line(56, 77.5)
    bend(44, 77.5, 52, 80, 48, 80)
    line(30, 69.4)
    bend(24, 59, 26, 67, 24, 64)
    line(24, 41)
    bend(30, 30.6, 24, 36, 26, 33)
    line(44, 22.5)
    bend(56, 22.5, 48, 20, 52, 20)
    line(70, 30.6)
    bend(76, 41, 74, 33, 76, 36)
    line(76, 51)
    line(52, 51)
    ribbon(g, pixels < 32 ? 8 : 5.6)
    if pixels >= 32 {
      let fold = NSBezierPath()
      fold.move(to: NSPoint(x: 65, y: 51))
      fold.line(to: NSPoint(x: 65, y: 40))
      fold.line(to: NSPoint(x: 50, y: 31.5))
      fold.line(to: NSPoint(x: 35, y: 40))
      fold.line(to: NSPoint(x: 35, y: 57))
      fold.line(to: NSPoint(x: 50, y: 65.5))
      fold.line(to: NSPoint(x: 62, y: 58.6))
      ribbon(fold, 5.2)
      let joint = NSBezierPath()
      joint.move(to: NSPoint(x: 35, y: 57))
      joint.line(to: NSPoint(x: 35, y: 72))
      joint.move(to: NSPoint(x: 35, y: 40))
      joint.line(to: NSPoint(x: 27, y: 35))
      joint.move(to: NSPoint(x: 50, y: 31.5))
      joint.line(to: NSPoint(x: 62, y: 24.6))
      ribbon(joint, 5.2)
    }
    NSGraphicsContext.restoreGraphicsState()
    let suffix = scale == 2 ? "@2x" : ""
    try canvas.representation(using: .png, properties: [:])!.write(
      to: folder.appendingPathComponent("icon_\(size)x\(size)\(suffix).png"))
  }
}

// Pack the ten PNG representations, including the 32 and 64 point variants.
func chunk(_ type: String, _ contents: Data) -> Data {
  let length = UInt32(contents.count + 8).bigEndian
  return Data(type.utf8) + withUnsafeBytes(of: length) { Data($0) } + contents
}
var payload = Data()
let types = ["icp4", "ic11", "icp5", "ic12", "ic07", "ic13", "ic08", "ic14", "ic09", "ic10"]
for (i, type) in types.enumerated() {
  let size = [16, 32, 128, 256, 512][i / 2]
  let suffix = i % 2 == 0 ? "" : "@2x"
  let file = folder.appendingPathComponent("icon_\(size)x\(size)\(suffix).png")
  payload.append(chunk(type, try Data(contentsOf: file)))
}
try chunk("icns", payload).write(to: URL(fileURLWithPath: CommandLine.arguments[2]))
