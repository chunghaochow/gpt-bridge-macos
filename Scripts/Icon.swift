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
    // The G rises behind the towers. Leave clear sky between the letter and cable.
    let g = NSBezierPath()
    g.move(to: NSPoint(x: 65, y: 71))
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
    g.line(to: NSPoint(x: 67, y: 62))
    g.line(to: NSPoint(x: 51, y: 62))
    ribbon(g, 7.5)
    let cable = NSBezierPath()
    cable.move(to: NSPoint(x: 17, y: 35))
    cable.curve(
      to: NSPoint(x: 29, y: 47), controlPoint1: NSPoint(x: 21, y: 36),
      controlPoint2: NSPoint(x: 27, y: 43))
    cable.curve(
      to: NSPoint(x: 71, y: 47), controlPoint1: NSPoint(x: 39, y: 30),
      controlPoint2: NSPoint(x: 61, y: 30))
    cable.curve(
      to: NSPoint(x: 83, y: 35), controlPoint1: NSPoint(x: 73, y: 43),
      controlPoint2: NSPoint(x: 79, y: 36))
    ribbon(cable, 3.3)
    if pixels >= 48 {
      let wires = NSBezierPath()
      for (x, y) in [(36, 40), (43, 36), (50, 34), (57, 36), (64, 40)] {
        wires.move(to: NSPoint(x: x, y: y))
        wires.line(to: NSPoint(x: x, y: 28))
      }
      ink.setStroke()
      wires.lineWidth = 1.7
      wires.stroke()
    }
    let deck = NSBezierPath()
    for x in [29, 71] {
      deck.move(to: NSPoint(x: x, y: 21))
      deck.line(to: NSPoint(x: x, y: 51))
    }
    deck.move(to: NSPoint(x: 18, y: 28))
    deck.line(to: NSPoint(x: 82, y: 28))
    ribbon(deck, 5.3)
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
