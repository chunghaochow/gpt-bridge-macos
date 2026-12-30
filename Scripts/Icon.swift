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
    let graphite = NSColor(srgbRed: 0.095, green: 0.11, blue: 0.15, alpha: 1)
    let slate = NSColor(srgbRed: 0.27, green: 0.30, blue: 0.36, alpha: 1)
    let mist = NSColor(srgbRed: 0.90, green: 0.936, blue: 0.982, alpha: 1)
    NSGradient(starting: mist, ending: .white)!.draw(in: base, angle: 78)
    func ribbon(
      _ p: NSBezierPath, _ width: CGFloat, _ top: NSColor = slate, _ bottom: NSColor = graphite
    ) {
      let ctx = NSGraphicsContext.current!.cgContext
      ctx.saveGState()
      ctx.setLineWidth(width)
      ctx.setLineCap(.round)
      ctx.setLineJoin(.round)
      var pts = [NSPoint](repeating: .zero, count: 3)
      for i in 0..<p.elementCount {
        switch p.element(at: i, associatedPoints: &pts) {
        case .moveTo: ctx.move(to: pts[0])
        case .lineTo: ctx.addLine(to: pts[0])
        case .curveTo: ctx.addCurve(to: pts[2], control1: pts[0], control2: pts[1])
        default: break
        }
      }
      ctx.replacePathWithStrokedPath()
      ctx.clip()
      NSGradient(starting: bottom, ending: top)!.draw(
        in: p.bounds.insetBy(dx: -5, dy: -5), angle: 78)
      ctx.restoreGState()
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
    ribbon(g, pixels < 32 ? 8 : 5.9)
    if pixels >= 32 {
      let fold = NSBezierPath()
      fold.move(to: NSPoint(x: 65, y: 51))
      fold.line(to: NSPoint(x: 65, y: 40))
      fold.line(to: NSPoint(x: 50, y: 31.5))
      fold.line(to: NSPoint(x: 35, y: 40))
      fold.line(to: NSPoint(x: 35, y: 57))
      fold.line(to: NSPoint(x: 50, y: 65.5))
      fold.line(to: NSPoint(x: 61, y: 59.2))
      ribbon(fold, 5.4, slate, graphite)
      let joint = NSBezierPath()
      joint.move(to: NSPoint(x: 35, y: 57))
      joint.line(to: NSPoint(x: 35, y: 72.3))
      joint.move(to: NSPoint(x: 35, y: 40))
      joint.line(to: NSPoint(x: 27, y: 35))
      joint.move(to: NSPoint(x: 50, y: 31.5))
      joint.line(to: NSPoint(x: 60.5, y: 25.4))
      ribbon(joint, 5.4, graphite, slate)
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
