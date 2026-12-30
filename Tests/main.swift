import Foundation

let tmp = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
try FileManager.default.createDirectory(at: tmp, withIntermediateDirectories: true)
defer { try? FileManager.default.removeItem(at: tmp) }
func port() -> Int? { detected(in: tmp.path + "/") }
func fixture(_ text: String, _ file: String = "clash-verge.yaml") throws {
  try text.write(to: tmp.appendingPathComponent(file), atomically: true, encoding: .utf8)
}
precondition(port() == nil)
try fixture("verge_mixed_port: 7001\n", "verge.yaml")
precondition(port() == 7001)
for invalid in ["0", "-1", "65536", "abc", ""] {
  try fixture("mixed-port: " + invalid)
  precondition(port() == 7001)
}
try fixture("  mixed-port: 1234\nmixed-port: 65535 # comment")
precondition(port() == 65535)
let ep = Endpoint(false, 8899)
let vars = environment(for: ep)
precondition(vars.count == 5 && vars["NODE_USE_ENV_PROXY"] == "1")
for key in ["HTTPS_PROXY", "https_proxy"] { precondition(vars[key] == "http://127.0.0.1:8899") }
for key in ["NO_PROXY", "no_proxy"] { precondition(vars[key] == "localhost,127.0.0.1,::1") }
precondition(describeProbe("200 401 0.500000").contains("500 ms"))
precondition(describeProbe("200 000 0.000000").contains("TLS 未完成"))
precondition(describeProbe("407 000 0.000000").contains("隧道未建立"))
precondition(describeProbe("").contains("隧道未建立"))
print("PASS: port discovery, launch environment, probe responses")

// Two helpers share a path, while a second ChatGPT instance uses the same bundle.
let bundle = "/Applications/ChatGPT.app"
let helper = bundle + "/Contents/Frameworks/Codex Framework.framework/Helpers/Codex (Aperitif)"
let processes = """
     23    22  \(bundle)/Contents/Resources/CodexCLI.app/Contents/MacOS/codex
     21    20  \(helper)
     22    20  \(helper)
     24    20  /tmp/Codex (Aperitif)
     25    20  \(bundle)/Contents/Resources/native/monitor
     26    99  \(helper)
  """
precondition(codexProcesses(root: 20, bundle: bundle, processes: processes) == [21, 22, 23])
precondition(codexProcesses(root: 99, bundle: bundle, processes: processes) == [26])
let records = """
  p21
  f33
  n127.0.0.1:50001->127.0.0.1:7897
  n127.0.0.1:50001->127.0.0.1:7897
  p22
  n127.0.0.1:50002->127.0.0.1:7897
  n127.0.0.1:7897->127.0.0.1:50002
  n127.0.0.1:50003->127.0.0.1:78970
  """
precondition(proxySocketCount(records, address: "127.0.0.1:7897") == 2)
precondition(proxySocketCount("", address: "127.0.0.1:7897") == 0)
print("PASS: helper discovery, instance isolation, unique proxy sockets")
