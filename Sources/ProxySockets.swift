import Foundation

// A helper can change its process name while keeping its executable path.
// Enumerate descendants of this ChatGPT instance, including nested helpers.
func codexProcesses(root: Int32, bundle: String, processes: String) -> [Int32] {
  var children: [Int32: [(Int32, String)]] = [:]
  for line in processes.split(separator: "\n") {
    let fields = line.split(maxSplits: 2, whereSeparator: { $0.isWhitespace })
    guard fields.count == 3, let pid = Int32(fields[0]), let parent = Int32(fields[1]), pid > 0
    else { continue }
    children[parent, default: []].append((pid, String(fields[2].drop(while: { $0.isWhitespace }))))
  }

  let prefix = bundle + "/Contents/"
  var pending = [root]
  var seen: Set<Int32> = [root]
  var matches: [Int32] = []
  while let parent = pending.popLast() {
    for (pid, executable) in children[parent] ?? [] where seen.insert(pid).inserted {
      guard executable.hasPrefix(prefix) else { continue }
      pending.append(pid)
      let name = executable.split(separator: "/").last?.lowercased() ?? ""
      if name == "codex" || name.hasPrefix("codex ") { matches.append(pid) }
    }
  }
  return matches.sorted()
}

func proxySocketCount(_ records: String, address: String) -> Int {
  // lsof -Fn emits one n record per descriptor. Count distinct endpoint pairs.
  Set(
    records.split(separator: "\n").filter {
      $0.hasPrefix("n") && $0.hasSuffix("->" + address)
    }
  ).count
}
