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
    // The G rises behind the towers. Leave clear sky between the letter and cable.
    let g = NSBezierPath()
    g.move(to: NSPoint(x: 64, y: 72))
    g.line(to: NSPoint(x: 54, y: 77.5))
    g.curve(
      to: NSPoint(x: 46, y: 77.5), controlPoint1: NSPoint(x: 51.5, y: 79),
      controlPoint2: NSPoint(x: 48.5, y: 79))
    g.line(to: NSPoint(x: 37, y: 72.3))
    g.curve(
      to: NSPoint(x: 33, y: 65.4), controlPoint1: NSPoint(x: 34.5, y: 71),
      controlPoint2: NSPoint(x: 33, y: 68))
    g.line(to: NSPoint(x: 33, y: 59))
    g.curve(
      to: NSPoint(x: 37, y: 52), controlPoint1: NSPoint(x: 33, y: 56),
      controlPoint2: NSPoint(x: 34.5, y: 53.4))
    g.line(to: NSPoint(x: 46, y: 46.8))
    g.curve(
      to: NSPoint(x: 54, y: 46.8), controlPoint1: NSPoint(x: 48.5, y: 45.3),
      controlPoint2: NSPoint(x: 51.5, y: 45.3))
    g.line(to: NSPoint(x: 63, y: 52))
    g.curve(
      to: NSPoint(x: 67, y: 59), controlPoint1: NSPoint(x: 65.5, y: 53.4),
      controlPoint2: NSPoint(x: 67, y: 56))
    g.line(to: NSPoint(x: 67, y: 61))
    g.line(to: NSPoint(x: 51, y: 61))
    let fit = NSAffineTransform()
    fit.translateX(by: 4, yBy: 6.0)
    fit.scale(by: 0.92)
    g.transform(using: fit as AffineTransform)
    ribbon(g, 6.8)
    let cable = NSBezierPath()
    cable.move(to: NSPoint(x: 19, y: 35))
    cable.curve(
      to: NSPoint(x: 29, y: 47), controlPoint1: NSPoint(x: 21, y: 36),
      controlPoint2: NSPoint(x: 27, y: 43))
    cable.curve(
      to: NSPoint(x: 71, y: 47), controlPoint1: NSPoint(x: 39, y: 30),
      controlPoint2: NSPoint(x: 61, y: 30))
    cable.curve(
      to: NSPoint(x: 81, y: 35), controlPoint1: NSPoint(x: 73, y: 43),
      controlPoint2: NSPoint(x: 79, y: 36))
    let blue = NSColor(srgbRed: 0.22, green: 0.47, blue: 0.72, alpha: 1)
    ribbon(
      cable, pixels < 48 ? 4 : 3, blue, NSColor(srgbRed: 0.12, green: 0.32, blue: 0.56, alpha: 1))
    if pixels >= 48 {
      let wires = NSBezierPath()
      for (x, y) in [(36, 40), (43, 36), (50, 34), (57, 36), (64, 40)] {
        wires.move(to: NSPoint(x: x, y: y))
        wires.line(to: NSPoint(x: x, y: 28))
      }
      blue.setStroke()
      wires.lineWidth = 1.45
      wires.stroke()
    }
    let deck = NSBezierPath()
    for x in [29, 71] {
      deck.move(to: NSPoint(x: x, y: 21))
      deck.line(to: NSPoint(x: x, y: 51))
    }
    deck.move(to: NSPoint(x: 19, y: 28))
    deck.line(to: NSPoint(x: 81, y: 28))
    ribbon(deck, 4.7)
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
