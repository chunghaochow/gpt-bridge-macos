import Cocoa

let prefs = UserDefaults.standard
let clashID = "io.github.clash-verge-rev.clash-verge-rev"
func locate(_ id: String, _ name: String) -> String? {
  for file in [
    "/Applications/" + name + ".app", NSHomeDirectory() + "/Applications/" + name + ".app",
  ] {
    if Bundle(path: file)?.bundleIdentifier == id { return file }
  }
  return NSWorkspace.shared.urlForApplication(withBundleIdentifier: id)?.path
}
var path: String {
  NSRunningApplication.runningApplications(withBundleIdentifier: "com.openai.codex").first(where: {
    $0.bundleURL?.lastPathComponent == "ChatGPT.app"
  })?.bundleURL?.path ?? locate("com.openai.codex", "ChatGPT") ?? "/Applications/ChatGPT.app"
}
func detected(in dir: String = NSHomeDirectory() + "/Library/Application Support/" + clashID + "/")
  -> Int?
{
  for (file, key) in [("clash-verge.yaml", "mixed-port:"), ("verge.yaml", "verge_mixed_port:")] {
    guard let f = fopen(dir + file, "r") else { continue }
    defer { fclose(f) }
    var buf = [CChar](repeating: 0, count: 512)
    for _ in 0..<150 {
      guard fgets(&buf, 512, f) != nil else { break }
      guard buf[0] != 32 && buf[0] != 9 else { continue }
      let fields = String(cString: buf).split(whereSeparator: { $0.isWhitespace })
      if fields.count >= 2, fields[0] == Substring(key), let p = Int(fields[1]),
        (1...65535).contains(p)
      {
        return p
      }
    }
  }
  return nil
}
struct Endpoint {
  let port: Int
  let source: String
  var address: String { "127.0.0.1:\(port)" }
  var url: String { "http://" + address }
  init(_ auto: Bool = prefs.bool(forKey: "auto"), _ manual: Int = prefs.integer(forKey: "port")) {
    if auto, let p = detected() {
      port = p
      source = "Clash Verge"
    } else {
      port = auto ? 7897 : manual
      source = auto ? "默认回退" : "手动"
    }
  }
}
// Set these only for the process launched through Launch Services.
func environment(for ep: Endpoint) -> [String: String] {
  let local = "localhost,127.0.0.1,::1"
  return [
    "NODE_USE_ENV_PROXY": "1", "HTTPS_PROXY": ep.url, "https_proxy": ep.url, "NO_PROXY": local,
    "no_proxy": local,
  ]
}
func test(_ ep: Endpoint) -> String {
  let response = run(
    "/usr/bin/curl",
    [
      "-q", "-s", "-o", "/dev/null", "--max-time", "8", "--connect-timeout", "5", "--proxy", ep.url,
      "--noproxy", "", "-w", "%{http_connect} %{http_code} %{time_appconnect}",
      "https://codex-cloud-backend.chatgpt.com/",
    ])
  return describeProbe(response)
}
func describeProbe(_ raw: String) -> String {
  let response = raw.split(separator: " ")
  guard response.count == 3, response[0] == "200" else { return "代理隧道未建立，请检查端口" }
  guard response[1] != "000" else {
    return response[2] == "0.000000" ? "代理已通，TLS 未完成，请换节点重试" : "TLS 已通，后端未响应"
  }
  return "TLS 已连通 · HTTP " + response[1] + " · " + String(Int((Double(response[2]) ?? 0) * 1000))
    + " ms"
}
func listening(_ ep: Endpoint) -> Bool {
  run("/usr/bin/nc", ["-zv", "-G", "1", "127.0.0.1", String(ep.port)]).contains("succeeded")
}
func run(_ bin: String, _ args: [String]) -> String {
  let p = Process()
  let out = Pipe()
  p.executableURL = URL(fileURLWithPath: bin)
  p.arguments = args
  p.standardOutput = out
  p.standardError = bin == "/usr/bin/nc" ? out : FileHandle.nullDevice
  do { try p.run() } catch { return "" }
  let data = out.fileHandleForReading.readDataToEndOfFile()
  p.waitUntilExit()
  return String(decoding: data, as: UTF8.self)
}
