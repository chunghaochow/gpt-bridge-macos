**macOS · Apple Silicon + Intel**

Fixes proxy connection undercounting by tracing bundled Codex helper processes and counting distinct local connections. Includes regression tests for multiple instances.

修复 Codex 代理连接数漏报，按进程树识别辅助进程，排除其他实例并对连接去重。

Download **GPT-Bridge-3.0.1.dmg**, quit the previous monitor, and drag GPT Bridge into Applications. This build is ad-hoc signed and has not been notarized by Apple. macOS may block it.

下载 DMG，先退出旧版监控，再将 GPT Bridge 拖到「应用程序」。本包仅本地签名，未经 Apple 公证，macOS 可能阻止打开。

Verify the downloaded files / 校验下载文件

```sh
shasum -a 256 -c GPT-Bridge-3.0.1.sha256
```
