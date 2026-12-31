<img src="Resources/Bridge.png" width="88" alt="GPT Bridge">

# GPT Bridge

> **[⬇ Download GPT Bridge 3.0.1 for macOS (.dmg)](https://github.com/chunghaochow/gpt-bridge-macos/releases/download/v3.0.1/GPT-Bridge-3.0.1.dmg)**
>
> Apple Silicon + Intel · [Release notes](https://github.com/chunghaochow/gpt-bridge-macos/releases/tag/v3.0.1) · [SHA-256](https://github.com/chunghaochow/gpt-bridge-macos/releases/download/v3.0.1/GPT-Bridge-3.0.1.sha256)
>
> Ad-hoc signed, without Apple notarization.

**English** · [简体中文](README.zh-CN.md) · [MIT](LICENSE)

Launch ChatGPT for macOS with a local HTTPS proxy and check whether Codex helpers actually connect to it. Useful when the desktop app keeps reconnecting even though the browser works. No TUN interface or system proxy changes required.

Independent Swift/AppKit menu bar utility. No affiliation with OpenAI or Clash Verge. The current UI is in Simplified Chinese.

## Run from source

You need macOS 13+ for the launcher, a compatible [ChatGPT desktop app](https://chatgpt.com/download/), a trusted loopback HTTP or mixed proxy, and Xcode Command Line Tools with Swift 6. The desktop app has its own OS and CPU requirements.

```sh
Scripts/build.sh test
Scripts/build.sh
open ".build/GPT Bridge.app"
```

1. Start your proxy. GPT Bridge looks for Clash Verge Rev's mixed port and falls back to 7897. For a different port, choose **G → 设置…**, disable auto-detection and enter the port. Only 127.0.0.1 is supported.
2. Launch GPT Bridge. It can start Clash Verge if the port is unavailable. If ChatGPT is already open without the proxy, save your work and click **代理启动ChatGPT**. This requests a normal quit, waits up to 30 seconds and relaunches with the proxy. It never forces a quit.
3. After quitting ChatGPT, open it through GPT Bridge again. Opening the official app directly skips these launch settings. If replacing GPT Pilot, exit its monitor first. The two apps store preferences separately.

| Menu bar G | Interpretation |
| --- | --- |
| White | Launch flags detected and at least one matching Codex helper TCP connection to the local proxy. Click **打开 ChatGPT** to bring the app forward. |
| Orange | Idle, waiting for a helper, or unable to verify. Check again before restarting. |
| Red | Proxy port unreachable or launch flags missing. Check the port first. |

The indicator samples every 10 seconds by default. A local socket does not prove the cloud WebSocket is healthy. **测试代理连接…** sends a credential-free HTTPS request to codex-cloud-backend.chatgpt.com. A 401 demonstrates reachability only. Helper names and paths can change between desktop releases.

## Why not just use ~/.codex/.env?

We tested the **desktop cloud WebSocket** on one Mac with ChatGPT 26.1218.102019, Clash Verge in Rule mode, macOS system proxy enabled, TUN off and a mixed port of 7897. We used a separate Electron data directory, kept the same proxy and removed inherited proxy variables before each launch. We compared helper TCP destinations and application handshake events.

| Group | Configuration | Observed route | Result |
| --- | --- | --- | --- |
| A | No .env or launch flags | Direct TCP to remote port 443 | WebSocket failed before opening |
| B | Three .env entries below | Direct TCP to remote port 443 | Same failure |
| C | B plus NODE_USE_ENV_PROXY=1 in .env | Direct TCP to remote port 443 | Same failure |
| D | No .env, same launch environment as GPT Pilot 3.0 (the predecessor) | 127.0.0.1:7897 | First launch hit ECONNRESET. A separate second launch succeeded, with a 1,100 ms initialization handshake. |

Group B used these entries in the default Codex home.

```dotenv
HTTP_PROXY=http://127.0.0.1:7897
HTTPS_PROXY=http://127.0.0.1:7897
NO_PROXY=localhost,127.0.0.1,::1
```

D passed NODE_USE_ENV_PROXY=1, HTTPS_PROXY and NO_PROXY at app launch, plus lowercase copies of the last two. It omitted HTTP_PROXY. The test harness supplied those values directly. The [launcher](Sources/Proxy.swift) uses the same five variables.

On this build, editing .env alone did not redirect the observed WebSocket. A CLI process reading a file cannot retroactively set its parent's environment. This comparison changed both delivery and variable set, so it cannot isolate a single flag. We ran A–C once each and D twice. These were short startup trials, not a reliability benchmark or a test of the standalone CLI, Windows or every desktop version.

## Privacy and scope

- The launcher leaves the official app, DNS, system routes and proxy settings untouched. Child processes can inherit proxy variables, including tools started from ChatGPT.
- Port discovery scans the beginning of local Clash Verge configuration files. Monitoring reads process environment and TCP metadata locally using macOS tools. No telemetry, account credentials or proxy subscriptions are needed. Never publish raw process dumps.
- Use a trusted local proxy. TCP port detection cannot authenticate the listening process. Exit monitoring via **退出监控**. To clear the launch environment, fully quit ChatGPT and start it normally.

## Packaging and contributions

Run `Scripts/build.sh dmg` to build a universal arm64/x86_64 DMG and SHA-256 checksum under `.build/`. The included [CI workflow](.github/workflows/build.yml) produces artifacts only. Builds are ad-hoc signed and not Apple-notarized. Gatekeeper may block downloaded copies. Build locally from reviewed source if needed.

See [contributing](CONTRIBUTING.md) for testing and safe bug reports.
