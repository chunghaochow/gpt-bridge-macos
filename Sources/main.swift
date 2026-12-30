import Cocoa

prefs.register(defaults: ["auto": true, "start": true, "hide": true, "interval": 10, "port": 7897])
if CommandLine.arguments.contains("--probe") {
  print(
    Endpoint().address, Endpoint().source, locate(clashID, "Clash Verge") ?? "-", test(Endpoint()))
  exit(0)
}
if CommandLine.arguments.contains("--check") {
  guard let a = mainApp() else {
    print("未启动")
    exit(1)
  }
  let s = inspect(a.processIdentifier)
  print(s.title, s.lines)
  exit(0)
}
let app = NSApplication.shared
let delegate = Monitor()
app.setActivationPolicy(.accessory)
app.delegate = delegate
app.run()
