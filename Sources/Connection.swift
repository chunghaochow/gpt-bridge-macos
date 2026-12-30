import Cocoa

func mainApp() -> NSRunningApplication? {
  let target = path
  return NSWorkspace.shared.runningApplications.first {
    $0.bundleURL?.path == target && !$0.isTerminated
  }
}
struct State {
  let title: String, color: NSColor, lines: [String]
}
func inspect(_ pid: pid_t) -> State {
  let ep = Endpoint()
  let proxy = ep.url
  let env = run("/bin/ps", ["eww", "-p", String(pid), "-o", "command="]).split(separator: " ")
  let ok = env.contains("NODE_USE_ENV_PROXY=1") && env.contains(Substring("HTTPS_PROXY=" + proxy))
  let helpers = run("/usr/bin/pgrep", ["-x", "Codex \\(Aperitif\\)"]).split(separator: "\n")
    .compactMap { Int32($0) }.filter { id in
      var buf = [CChar](repeating: 0, count: 4096)
      return proc_pidpath(id, &buf, 4096) > 0 && String(cString: buf).hasPrefix(path + "/Contents/")
    }
  let ids = helpers.map { String($0) }.joined(separator: ",")
  let links =
    ids.isEmpty
    ? "" : run("/usr/sbin/lsof", ["-nP", "-a", "-p", ids, "-iTCP", "-sTCP:ESTABLISHED", "-Fn"])
  let count = links.split(separator: "\n").filter { $0.hasSuffix("->\(ep.address)") }.count
  let available = count > 0 || listening(ep)
  let rows = [
    "启动参数    " + (ok ? "已生效" : (env.isEmpty ? "无法读取" : "未检测到")),
    "本地代理    \(ep.address) · \(ep.source)" + (available ? "  ✓" : "  ×"),
    "Codex 连接    " + (ids.isEmpty ? "等待进程" : "\(count) 条连接到代理"),
  ]
  if !available { return State(title: "代理端口不可用", color: .systemRed, lines: rows) }
  if !ok {
    return State(
      title: env.isEmpty ? "无法确认启动方式" : "未检测到代理参数", color: env.isEmpty ? .systemOrange : .systemRed,
      lines: rows)
  }
  if count == 0 { return State(title: "等待 Codex 代理连接", color: .systemOrange, lines: rows) }
  return State(title: "Codex 已连接代理", color: .white, lines: rows)
}
func statusG(_ color: NSColor) -> NSImage {
  let image = NSImage(size: NSSize(width: 20, height: 20), flipped: false) { bounds in
    let font = NSFont.systemFont(ofSize: 18, weight: .heavy)
    let glyph = NSAttributedString(string: "G", attributes: [.font: font, .foregroundColor: color])
    let size = glyph.size()
    glyph.draw(
      at: NSPoint(
        x: (bounds.width - size.width) / 2, y: bounds.midY - font.capHeight / 2 + font.descender))
    return true
  }
  image.isTemplate = false
  return image
}
