# PC Commander Android

OpenBridge 的原生 Android WebView 壳工程。

## 环境要求

- JDK 17
- Android SDK（compileSdk 34）
- Gradle 8
- Android 5.0（API 21）或更新版本的测试设备

## 构建

在本目录运行：

```bash
gradle assembleDebug
```

Debug APK 输出到：

```text
app/build/outputs/apk/debug/app-debug.apk
```

也可以使用 Android Studio 打开本目录，等待同步后选择 **Build → Build Bundle(s) / APK(s) → Build APK(s)**。

## Release 签名

### 本地测试

在本目录用 Bash 执行以下命令。先设置 `ANDROID_HOME`，或将 `ANDROID_BUILD_TOOLS` 指向含有 `zipalign` 和 `apksigner` 的 SDK 目录。密钥库应存放在仓库外。

```bash
gradle assembleRelease
(
  export ANDROID_KEYSTORE_PATH=/path/to/release.jks
  export ANDROID_KEY_ALIAS=your-release-alias
  read -rsp 'Keystore password: ' ANDROID_STORE_PASSWORD && echo
  read -rsp 'Key password: ' ANDROID_KEY_PASSWORD && echo
  export ANDROID_STORE_PASSWORD ANDROID_KEY_PASSWORD
  bash sign-release.sh app/build/outputs/apk/release/app-release-unsigned.apk OpenBridge-release.apk
)
```

脚本会对齐 APK、签名、检查对齐情况并输出签名证书指纹。输出文件必须是新路径。Gradle 原始产物 `app-release-unsigned.apk` 不能直接安装。

### GitHub Actions

普通推送到主分支和涉及 Android 工程的 PR 只使用临时调试密钥自测，保留 Debug 和未签名构建产物。Android PR 还会在全新的 Android 14 模拟器上安装 Debug APK。正式发布需先在 GitHub 仓库的 **Settings → Environments** 创建 `android-release`，将部署限制为受保护的 `v*` 标签，配置发布审核人并添加以下环境 Secrets。

| 名称 | 用途 |
| --- | --- |
| `ANDROID_KEYSTORE_BASE64` | keystore 的单行 Base64 内容，按私钥保管 |
| `ANDROID_KEY_ALIAS` | 签名条目别名 |
| `ANDROID_STORE_PASSWORD` | 密钥库密码 |
| `ANDROID_KEY_PASSWORD` | 条目密码，若与密钥库密码相同也要设置 |

发布前更新 `app/build.gradle` 的 `versionCode` 和 `versionName`。推送 `v*` 标签后，核对待发布的提交和工作流再批准签名。缺少任意凭据、签名验证失败或 Android 14 模拟器安装失败都会阻止发布。工作流仅将签名后的 APK 和 `SHA256SUMS` 上传到 GitHub Releases。

### 安装与更新

下载同一版本的两个文件，在下载目录执行以下命令。

```bash
sha256sum -c SHA256SUMS
adb install -r OpenBridge-release.apk
```

升级需要沿用原签名密钥，请妥善备份。Debug 和正式版使用相同的包名、不同的证书，切换前需先备份数据并卸载旧包。

## 安装 Debug 包

将 APK 复制到手机后安装，或使用 ADB：

```bash
adb install app/build/outputs/apk/debug/app-debug.apk
```

首次使用时，在应用配置中填写电脑局域网地址和 API Key。服务端启动与配置见仓库根目录 README。

## 安全说明

该客户端用于连接你自己运行的服务端。默认局域网服务使用 HTTP，不提供端到端加密，不应直接暴露到不可信网络。
