import Cocoa

extension Monitor {
  func schedule() {
    timer?.invalidate()
    timer = Timer.scheduledTimer(
      withTimeInterval: Double(prefs.integer(forKey: "interval")), repeats: true
    ) { _ in self.refresh() }
    timer?.tolerance = 1
  }
  @objc func settings() {
    if window == nil {
      let w = NSWindow(
        contentRect: NSMakeRect(0, 0, 456, 440), styleMask: [.titled, .closable],
        backing: .buffered, defer: false)
      window = w
      w.title = "GPT Bridge  ·  设置"
      w.isReleasedWhenClosed = false
      w.center()
      let v = w.contentView!
      func add(_ c: NSView, _ x: Int, _ y: Int, _ width: Int, _ h: Int = 24) {
        c.frame = NSMakeRect(CGFloat(x), CGFloat(y), CGFloat(width), CGFloat(h))
        v.addSubview(c)
      }
      func label(_ t: String, _ y: Int, _ bold: Bool = false) {
        let a = NSTextField(labelWithString: t)
        a.font = bold ? .boldSystemFont(ofSize: 14) : .systemFont(ofSize: 12)
        a.textColor = bold ? .labelColor : .secondaryLabelColor
        add(a, 26, y, 410, 20)
      }
      func button(_ s: String, _ a: Selector, _ x: Int, _ y: Int, _ width: Int) -> NSButton {
        let b = NSButton(title: s, target: self, action: a)
        add(b, x, y, width, 32)
        return b
      }
      label("本地 HTTP 代理", 394, true)
      auto.target = self
      auto.action = #selector(toggle)
      add(auto, 25, 359, 400)
      label("127.0.0.1   :", 320)
      add(port, 111, 319, 78)
      _ = button("测试连接", #selector(testForm), 198, 315, 110)
      status.allowsExpansionToolTips = true
      status.font = .systemFont(ofSize: 12)
      status.textColor = .secondaryLabelColor
      add(status, 26, 282, 410)
      label("测试仅访问 Codex 后端，不带登录凭据。401 表示已连通。", 260)
      let line = NSBox()
      line.boxType = .separator
      add(line, 24, 241, 408, 1)
      label("启动与监控", 206, true)
      add(start, 25, 173, 400)
      add(hideIcon, 25, 143, 400)
      label("检测间隔", 106)
      interval.addItems(withTitles: ["5 秒", "10 秒", "30 秒", "60 秒"])
      add(interval, 104, 107, 100)
      label("修改代理后，需通过菜单重新启动 ChatGPT 才能生效。", 73)
      _ = button("恢复默认", #selector(reset), 18, 19, 104)
      _ = button("取消", #selector(cancel), 248, 19, 88)
      button("保存", #selector(save), 338, 19, 100).keyEquivalent = "\r"
    }
    if window?.isVisible != true {
      auto.state = prefs.bool(forKey: "auto") ? .on : .off
      start.state = prefs.bool(forKey: "start") ? .on : .off
      hideIcon.state = prefs.bool(forKey: "hide") ? .on : .off
      port.integerValue = prefs.integer(forKey: "port")
      interval.selectItem(
        at: [5, 10, 30, 60].firstIndex(of: prefs.integer(forKey: "interval")) ?? 1)
      toggle()
    }
    NSApp.activate(ignoringOtherApps: true)
    window?.makeKeyAndOrderFront(nil)
  }
  @objc func toggle() {
    port.isEnabled = auto.state == .off
    if !port.isEnabled { port.integerValue = Endpoint(true).port }
    status.stringValue =
      port.isEnabled
      ? "输入本机 HTTP 或混合端口（1–65535）" : Endpoint(true).source + " · " + Endpoint(true).address
  }
  func form() -> Endpoint? {
    guard auto.state == .on || (1...65535).contains(Int(port.stringValue) ?? 0) else {
      status.stringValue = "端口应为 1–65535 的整数"
      return nil
    }
    return Endpoint(auto.state == .on, port.integerValue)
  }
  @objc func reset() {
    auto.state = .on
    start.state = .on
    hideIcon.state = .on
    interval.selectItem(at: 1)
    toggle()
  }
  @objc func cancel() { window?.close() }
  @objc func save() {
    guard let ep = form() else { return }
    prefs.set(auto.state == .on, forKey: "auto")
    prefs.set(ep.port, forKey: "port")
    prefs.set(start.state == .on, forKey: "start")
    prefs.set(hideIcon.state == .on, forKey: "hide")
    prefs.set([5, 10, 30, 60][interval.indexOfSelectedItem], forKey: "interval")
    cancel()
    schedule()
    if mainApp() == nil { launch() } else { refresh() }
  }
  @objc func testForm() {
    guard let ep = form() else { return }
    status.stringValue = "正在测试 " + ep.address + " …"
    DispatchQueue.global().async {
      let result = test(ep)
      DispatchQueue.main.async { self.status.stringValue = ep.address + " · " + result }
    }
  }
  @objc func testMenu() {
    settings()
    testForm()
  }
  @objc func about() {
    NSApp.activate(ignoringOtherApps: true)
    NSApp.orderFrontStandardAboutPanel(options: [
      .credits: NSAttributedString(string: "独立的本地代理启动器 · 非 OpenAI 官方产品")
    ])
  }
}
