<img src="Resources/Bridge.png" width="88" alt="GPT Bridge">

# GPT Bridge

> **[⬇ 下载 GPT Bridge 3.0.1 安装包（.dmg）](https://github.com/chunghaochow/gpt-bridge-macos/releases/download/v3.0.1/GPT-Bridge-3.0.1.dmg)**
>
> Apple Silicon + Intel · [更新说明](https://github.com/chunghaochow/gpt-bridge-macos/releases/tag/v3.0.1) · [SHA-256](https://github.com/chunghaochow/gpt-bridge-macos/releases/download/v3.0.1/GPT-Bridge-3.0.1.sha256)
>
> 本地签名，未经 Apple 公证。

[English](README.md) · **简体中文** · [MIT 许可证](LICENSE)

在 macOS 上为 ChatGPT 单独指定本机代理，并从菜单栏查看 Codex 辅助进程是否实际连接代理。适合浏览器可以使用、桌面端却反复显示「正在重连」的情况。无需开启 TUN 或修改系统代理。

这是独立开发的 Swift/AppKit 菜单栏工具，与 OpenAI、Clash Verge 无隶属关系。界面使用简体中文。

## 从源码启动

启动器要求 macOS 13 或更高版本。请另行安装兼容的 [ChatGPT 桌面应用](https://chatgpt.com/download/)、可信的本机 HTTP 或混合代理，以及包含 Swift 6 的 Xcode 命令行工具。ChatGPT 有自己的系统与处理器要求。

```sh
Scripts/build.sh test
Scripts/build.sh
open ".build/GPT Bridge.app"
```

1. 配置本机代理。GPT Bridge 优先读取 Clash Verge Rev 的混合端口，未找到时尝试 7897。如果端口不同，点击 **G → 设置…**，取消自动识别，手动输入端口。仅支持 127.0.0.1。
2. 打开 GPT Bridge。端口不可用时可自动启动 Clash Verge。若 ChatGPT 已经在无代理参数的情况下运行，先保存工作，点击 **代理启动ChatGPT**。程序会请求正常退出，最多等待 30 秒，随后带代理参数启动。不会强制关闭。
3. 以后完全退出 ChatGPT 后，请从 GPT Bridge 启动。直接打开原版应用会绕过这一步。旧版 GPT Pilot 用户请先退出旧版监控。两个应用的偏好设置相互独立。

| 菜单栏 G | 含义 |
| --- | --- |
| 白色 | 检测到启动参数，且至少一个匹配的 Codex 辅助进程与本地代理建立了 TCP 连接。点击「打开 ChatGPT」可唤起窗口。 |
| 橙色 | 应用空闲、等待辅助进程或暂时无法判断。建议先重新检测。 |
| 红色 | 端口不可达或未检测到对应代理变量。建议先检查代理端口。 |

默认每 10 秒采样一次。白色 G 不能证明云端 WebSocket 持续在线。**测试代理连接…** 会向 codex-cloud-backend.chatgpt.com 发起一次不带登录凭据的 HTTPS 请求。收到 401 只代表服务可达。未来桌面版若更改辅助进程名称或路径，计数可能失准。

## 只配 ~/.codex/.env 可以吗？

我们在一台 Mac 上对比了四种启动方式，观察对象是 **Codex 桌面端云端 WebSocket**。ChatGPT 版本为 26.1218.102019，Clash Verge 使用规则模式，系统代理开启，TUN 关闭，混合端口 7897。各组使用相同的代理和独立于日常会话的 Electron 数据目录，启动前清理继承的代理变量。记录辅助进程的 TCP 目标和应用握手事件。

| 组别 | 配置 | 实际连接路径 | 结果 |
| --- | --- | --- | --- |
| A | 无 .env，无启动参数 | 直连远端 443 | WebSocket 建连失败 |
| B | .env 中仅写入下方三行 | 直连远端 443 | 建连失败 |
| C | B 的基础上在 .env 加入 NODE_USE_ENV_PROXY=1 | 直连远端 443 | 建连失败 |
| D | 无 .env，模拟前身 GPT Pilot 3.0 的启动环境 | 127.0.0.1:7897 | 首次启动出现 ECONNRESET。第二次独立启动握手成功，初始化握手耗时 1,100 毫秒。 |

B 组使用默认 Codex 目录下的以下配置。

```dotenv
HTTP_PROXY=http://127.0.0.1:7897
HTTPS_PROXY=http://127.0.0.1:7897
NO_PROXY=localhost,127.0.0.1,::1
```

D 组在启动应用时直接传入 NODE_USE_ENV_PROXY=1、HTTPS_PROXY 和 NO_PROXY，以及后两项的小写副本，未指定 HTTP_PROXY。测试脚本与[启动器源码](Sources/Proxy.swift)使用相同的五个变量。

**这台 Mac 上单独修改 .env 没有改变该 WebSocket 的连接路径。** CLI 子进程读取配置后，无法反向修改父进程的环境。实验同时改变了变量集合与传入方式，不能断言是哪一个变量起了决定性作用。A、B、C 各启动一次，D 启动两次。这是短时启动测试，无法证明长时间稳定性，也不能推断独立 CLI、Windows 或其他版本的表现。

## 隐私与边界

- 不修改官方应用、系统代理、DNS 或路由。ChatGPT 启动的子进程和工具可能继承代理变量。
- 自动识别会扫描本机 Clash Verge 配置文件开头。监控通过系统工具在本机读取进程环境和 TCP 连接信息。无遥测，无需提供账户凭据或订阅链接。请勿公开完整进程输出。
- 请使用可信的本机代理。检测端口能否连接无法验证监听进程的身份。「退出监控」会保留已运行的 ChatGPT。要清除本次代理环境，请完全退出 ChatGPT，再正常打开原版应用。

## 构建安装包和参与开发

运行 `Scripts/build.sh dmg`，在 `.build/` 中生成包含 arm64 和 x86_64 的 DMG 及 SHA-256 校验文件。[CI 工作流](.github/workflows/build.yml)仅生成构建产物。应用使用本地临时签名，未经 Apple 公证。系统可能阻止打开下载的安装包，建议检查源码后自行构建。

测试步骤和脱敏要求见[贡献指南](CONTRIBUTING.md)。
