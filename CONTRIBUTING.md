# Contributing · 参与开发

Run `Scripts/build.sh test` on macOS before submitting a change. Fixtures use a temporary directory and require no account or proxy. Format Swift files with `xcrun swift-format format -ir Sources Tests Scripts`.

提交前先运行本地测试。测试使用临时文件，不需要登录或连接代理。请说明 macOS 版本、CPU 架构、ChatGPT 版本、代理类型、复现步骤和预期行为。

## Manual smoke test · 手工验证

- Verify automatic and manual port selection. Try a closed port and make sure the running ChatGPT session is preserved.
- Check menu actions with ChatGPT in the background. Save work before testing the restart action. Confirm cancellation never force-quits the app.
- Check the white, orange and red states, then quit monitoring without closing ChatGPT.
- 请分别测试端口识别、后台唤起、重启取消、三种状态和退出监控。测试重启前请保存工作。

## Privacy · 隐私

Include only sanitized error categories and relative timings. Never attach raw logs, process environments, subscription URLs, cookies, credentials, account identifiers, IP addresses or conversation content. Do not report secrets in public issues.

请只提交脱敏的错误类型与相对耗时，勿上传完整日志、进程环境、订阅、令牌、IP、账户信息或对话内容。
