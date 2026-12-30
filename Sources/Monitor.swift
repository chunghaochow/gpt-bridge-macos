import Cocoa

class Monitor: NSObject, NSApplicationDelegate {
  var window: NSWindow?
  let auto = NSButton(checkboxWithTitle: "自动识别 Clash Verge 混合端口", target: nil, action: nil)
  let start = NSButton(checkboxWithTitle: "代理不可用时，启动 Clash Verge", target: nil, action: nil)
  let hideIcon = NSButton(checkboxWithTitle: "ChatGPT 退出后隐藏菜单栏 G", target: nil, action: nil)
  let port = NSTextField(), interval = NSPopUpButton(), status = NSTextField(labelWithString: "")
  var timer: Timer?
  func prepare(_ ready: @escaping () -> Void) {
    guard !launching && !restarting else { return }
    guard FileManager.default.fileExists(atPath: path) else {
      failure()
      return
    }
    launching = true
    DispatchQueue.global().async {
      var ok = listening(Endpoint())
      if !ok && prefs.bool(forKey: "start"), let clash = locate(clashID, "Clash Verge") {
        if NSRunningApplication.runningApplications(withBundleIdentifier: clashID).isEmpty {
          _ = run("/usr/bin/open", ["-g", clash])
        }
        for _ in 0..<20 {
          Thread.sleep(forTimeInterval: 0.5)
          ok = listening(Endpoint())
          if ok { break }
        }
      }
      let success = ok
      DispatchQueue.main.async {
        self.launching = false
        if success {
          ready()
        } else {
          self.settings()
          self.status.stringValue = "无法连接 " + Endpoint().address + "，请检查 Clash Verge。"
        }
      }
    }
  }
  var item: NSStatusItem?, busy = false, launching = false, restarting = false
  func applicationDidFinishLaunching(_ n: Notification) {
    if mainApp() == nil { launch() } else { refresh() }
    schedule()
    NSWorkspace.shared.notificationCenter.addObserver(
      self, selector: #selector(change(_:)), name: NSWorkspace.didLaunchApplicationNotification,
      object: nil)
    NSWorkspace.shared.notificationCenter.addObserver(
      self, selector: #selector(change(_:)), name: NSWorkspace.didTerminateApplicationNotification,
      object: nil)
  }
  @objc func change(_ n: Notification) {
    if (n.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication)?.bundleURL?.path
      == path
    {
      DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { self.refresh() }
    }
  }
  func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool
  {
    launch()
    return true
  }
  @objc func proxyRestart() { prepare { self.quitThenLaunch() } }
  func quitThenLaunch() {
    guard !restarting && !launching else { return }
    guard let old = mainApp() else {
      startWithProxy()
      return
    }
    restarting = true
    item?.button?.toolTip = "正在等待 ChatGPT 退出"
    guard old.terminate() else {
      restartFailed()
      return
    }
    let limit = ProcessInfo.processInfo.systemUptime + 30
    Timer.scheduledTimer(withTimeInterval: 0.25, repeats: true) { timer in
      if old.isTerminated {
        timer.invalidate()
        self.restarting = false
        if mainApp() == nil { self.startWithProxy() } else { self.refresh() }
      } else if ProcessInfo.processInfo.systemUptime >= limit {
        timer.invalidate()
        self.restartFailed()
      }
    }
  }
  func restartFailed() {
    restarting = false
    refresh()
    let a = NSAlert()
    a.messageText = "ChatGPT 未退出，已停止重启"
    a.informativeText = "请检查 ChatGPT 是否有待处理的退出提示。原进程不会被强制关闭。"
    a.runModal()
  }
  @objc func launch() {
    guard !restarting else { return }
    guard mainApp() != nil else {
      startWithProxy()
      return
    }
    // Wait for the status menu to relinquish focus before sending a reopen event.
    DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
      guard !self.restarting else { return }
      guard let target = mainApp() else {
        self.startWithProxy()
        return
      }
      if target.isHidden { target.unhide() }
      let config = NSWorkspace.OpenConfiguration()
      config.activates = true
      config.createsNewApplicationInstance = false
      config.environment = environment(for: Endpoint())
      NSWorkspace.shared.openApplication(at: URL(fileURLWithPath: path), configuration: config) {
        running, error in
        DispatchQueue.main.async {
          if error != nil || running?.isActive != true {
            (running ?? target).activate(options: [.activateAllWindows])
          }
          self.refresh()
        }
      }
    }
  }
  func startWithProxy() { prepare { self.openProxy() } }
  func openProxy() {
    if mainApp() != nil {
      refresh()
      return
    }
    let env = environment(for: Endpoint())
    guard !launching else { return }
    launching = true
    let task = Process()
    task.executableURL = URL(fileURLWithPath: "/usr/bin/open")
    task.arguments =
      ["-a", path] + env.sorted { $0.key < $1.key }.flatMap { ["--env", "\($0.key)=\($0.value)"] }
    do {
      try task.run()
      task.waitUntilExit()
    } catch {
      failure()
      return
    }
    if task.terminationStatus != 0 {
      failure()
      return
    }
    DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
      self.launching = false
      self.refresh()
    }
  }
  func failure() {
    launching = false
    let a = NSAlert()
    a.messageText = "无法打开 /Applications/ChatGPT.app"
    a.runModal()
    NSApp.terminate(nil)
  }
  @objc func refresh() {
    if restarting { return }
    guard let app = mainApp() else {
      if !prefs.bool(forKey: "hide") {
        show(State(title: "ChatGPT 未运行", color: .systemOrange, lines: [Endpoint().address]))
      } else if let i = item {
        NSStatusBar.system.removeStatusItem(i)
        item = nil
      }
      return
    }
    if busy { return }
    busy = true
    let pid = app.processIdentifier
    DispatchQueue.global(qos: .utility).async {
      let s = inspect(pid)
      DispatchQueue.main.async {
        self.busy = false
        if mainApp()?.processIdentifier == pid { self.show(s) }
      }
    }
  }
  func show(_ s: State) {
    if item == nil { item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength) }
    item?.button?.image = statusG(s.color)
    item?.button?.toolTip = s.title
    let m = NSMenu()
    func row(_ name: String, _ action: Selector? = nil) {
      let r = m.addItem(withTitle: name, action: action, keyEquivalent: "")
      r.target = self
    }
    row(s.title)
    m.addItem(.separator())
    for l in s.lines { row(l) }
    row("检测于 " + DateFormatter.localizedString(from: Date(), dateStyle: .none, timeStyle: .medium))
    m.addItem(.separator())
    if s.color == .white {
      row("打开 ChatGPT", #selector(launch))
    } else {
      row("代理启动ChatGPT", #selector(proxyRestart))
      m.items.last?.toolTip = "正常退出 ChatGPT 后，使用代理重新启动。进行中的任务可能中断。"
    }
    row("重新检测", #selector(refresh))
    row("测试代理连接…", #selector(testMenu))
    m.addItem(.separator())
    row("设置…", #selector(settings))
    m.items.last?.keyEquivalent = ","
    row("关于 GPT Bridge", #selector(about))
    m.addItem(.separator())
    row("退出监控（保留 ChatGPT）", #selector(stop))
    item?.menu = m
  }
  @objc func stop() { NSApp.terminate(nil) }
}
