# OpenBridge

[![Build Android](https://github.com/Yang-Jiashu/openbridge/actions/workflows/build-android.yml/badge.svg)](https://github.com/Yang-Jiashu/openbridge/actions/workflows/build-android.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

OpenBridge 是一个局域网远程控制实验项目，包含 Node.js 服务端、Web/PWA 客户端和 Android WebView 壳工程，并可选择连接 OpenCode Agent。

> 当前版本适合本地开发与演示，不是可直接暴露到公网的成熟远程控制产品。

## 当前能力

- **Web/PWA 聊天界面**：支持 Mock 回复；配置 OpenCode 后可连接实际 Agent 服务。
- **API Key 认证**：受保护接口通过 `X-API-Key` 请求头认证。
- **命令接口演示**：`/api/execute` 目前只返回 Mock 结果，不会在电脑上真实执行命令。
- **Android 壳工程**：可通过 Gradle 构建 Debug APK。

当前仓库不包含 Flutter、原生 iOS、文件上传下载、屏幕共享或端到端加密实现。

## 快速开始

### 环境要求

- Node.js 18 或更新版本
- 手机与电脑处于同一局域网（移动端访问时）

### 启动服务端

```bash
git clone https://github.com/Yang-Jiashu/openbridge.git
cd openbridge/remote-commander-node
cp .env.example .env       # Windows: copy .env.example .env
```

编辑 `.env`，将 `API_KEY` 替换为自己的随机密钥。没有显式配置密钥时，服务端会拒绝启动。

```bash
npm ci
npm start
```

默认监听 `0.0.0.0:8000`。打开 `http://localhost:8000`，在页面顶部输入同一个 API Key 后再发送消息。

手机访问时，将 `localhost` 替换为电脑的局域网 IP，例如 `http://192.168.1.5:8000`。

### OpenCode 配置

`.env` 默认使用 `MOCK_MODE=true`，无需外部模型即可检查界面与 API。要连接实际 OpenCode 服务，请设置：

```dotenv
MOCK_MODE=false
OPENCODE_API_URL=http://localhost:12345
OPENCODE_API_KEY=your-opencode-key-if-required
```

OpenCode 的连接参数和可用模型取决于你的本地服务配置。

## Android 构建

需要 JDK 17、Android SDK 和 Gradle 8：

```bash
cd PC_Commander_APK
gradle assembleDebug
```

Debug APK 输出到：

```text
app/build/outputs/apk/debug/app-debug.apk
```

`gradle assembleRelease` 当前生成的是**未签名**包：

```text
app/build/outputs/apk/release/app-release-unsigned.apk
```

正式版由 Android 工作流在推送 `v*` 标签时签名。通过验签和模拟器安装后才会上传到 Releases。未配置发布密钥时仍可构建 Debug 包，发布任务会中止。详见 [签名、安装与更新](PC_Commander_APK/README.md#release-签名)。

## 项目结构

```text
openbridge/
├── PC_Commander_APK/          # 原生 Android WebView 壳工程
├── PC_Commander_PWA/          # 独立 PWA 页面
├── remote-commander-node/     # Node.js 服务端及其内置 Web/PWA 客户端
└── .github/workflows/         # Android 构建与 Flutter 预留工作流
```

Flutter 源码目前不在仓库中，因此 Flutter 工作流只应在 `flutter_app/` 恢复后运行。

## 安全说明

- 默认服务使用 **HTTP**，不是端到端加密；不要把 API Key 或服务端口直接暴露到不可信网络。
- 如需远程访问，请在可信 HTTPS 反向代理或隧道之后部署，并限制来源与访问权限。
- 不要把 `.env`、API Key、签名密钥或个人数据提交到 Git。
- 命令执行接口当前为 Mock；如果未来实现真实执行，必须同时设计授权、审计、参数校验和最小权限隔离。

## 参与贡献

欢迎通过 [Issues](https://github.com/Yang-Jiashu/openbridge/issues) 提交问题，或发送 Pull Request。问题报告请包含运行环境、复现步骤、预期结果和实际结果；不要附带真实密钥或个人数据。

## License

[MIT](LICENSE) · Copyright (c) 2024 PC Commander Contributors
