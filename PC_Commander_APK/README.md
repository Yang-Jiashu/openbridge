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

当前 `app/build.gradle` 没有 Release 签名配置：

```bash
gradle assembleRelease
```

生成的是未签名包：

```text
app/build/outputs/apk/release/app-release-unsigned.apk
```

不要把它描述为可直接正式分发的签名版本。发布前请使用自己的 keystore 配置签名，并通过本地安全的 Gradle 属性或 CI Secrets 提供凭据；不要提交 `keystore.jks`、密码或别名配置。

## 安装 Debug 包

将 APK 复制到手机后安装，或使用 ADB：

```bash
adb install app/build/outputs/apk/debug/app-debug.apk
```

首次使用时，在应用配置中填写电脑局域网地址和 API Key。服务端启动与配置见仓库根目录 README。

## 安全说明

该客户端用于连接你自己运行的服务端。默认局域网服务使用 HTTP，不提供端到端加密，不应直接暴露到不可信网络。
