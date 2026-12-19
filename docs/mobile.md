# Android 和 iOS 安装与构建指南

## 安装完整离线版

从[最新发布页](https://github.com/Minor555/tsukihime-remake-web-all-ages/releases/latest)的 **Assets** 中选择安装包。完整离线版已内置影音，安装后可直接游玩。页面中的 Source code 压缩包供开发使用。

- **Android 7.0 及以上** · 下载以 `-offline.apk` 结尾的文件，在设备上打开并按提示安装。v1.9.9 沿用本项目的调试签名。
- **iOS / iPadOS 16 及以上（实验性）** · 下载以 `-offline-unsigned.ipa` 结尾的文件，使用自己的开发签名和描述文件签名后安装。应用横屏运行，更新时请保持签名团队和 Bundle ID 一致。

v1.9.9 已通过 Android 构建和签名校验，iOS 已通过 macOS 云构建。两个平台均未完成本版真机回归测试。

## 存档和迁移

- 游戏内选择「贴上浮签 → 新存档」保存进度，从「寻找浮签」读取。
- 从网页版迁移时，先在原来的浏览器导出 `.thfull`，再在 App 内打开「环境设置 → 进阶设置 → 导入」，选择该文件。
- 覆盖安装更新时，请使用同一签名。重新签名或卸载前，先通过「环境设置 → 进阶设置 → 导出」备份 `.thfull`。自行构建时，保留 `android/build/debug.keystore` 供后续版本使用。

导入会替换当前存档和设置。请先备份目标设备上的进度，并将备份复制到应用目录之外。更新时优先覆盖安装，确认新版本可读档后再清理备份。

## 基础版导入影音

以下步骤仅适用于自行构建的基础版。请下载[上游 v1.9.9 发布页](https://github.com/heruixii/tsukihime-remake-web-all-ages/releases/tag/v1.9.9-all-ages)中的 `-Portable.zip` 完整包，补丁包不含全部影音。

### Android

基础 APK 自带网页和剧本。首次启动时选择上游的完整 `-Portable.zip` 导入影音，或在游戏标题页按系统返回键打开「导入离线资源」。请为解压后的资源预留设备空间。

### iOS / iPadOS

基础版首次启动后，在「文件 → 我的 iPhone 或 iPad → 月姬 → Media」内放入解压后的目录，结构如下。合并 static 和 res 下的对应子目录，避免多套一层 Portable 文件夹。外部文件优先于内置同名文件。

```text
Media/
  remake-assets/
  remake-config/
  remake-voice/
  bilingual/
  static/jp/
  res/flowchart-spritesheets/
```

iOS 基础版不在应用内解压 ZIP。

## 验证离线播放与存档

彻底退出应用，开启飞行模式后重新启动。检查序章背景、语音、配乐和场景切换。新建存档后重启读档，再导出 `.thfull` 并确认文件存在。iOS 可在「文件 → 我的 iPhone 或 iPad → 月姬」根目录查看。

## 从源码构建 APK

在 Windows 上准备 PowerShell、Node.js 22.18 或更新版本、JDK 17 或更新版本、Android SDK Platform 36 和 Build Tools 36.1.0。在仓库根目录运行以下命令。

先执行 `npm ci` 安装依赖。以下命令会生成基础 APK。

```powershell
npm ci
./android/build-apk.ps1
```

安装依赖后，运行以下命令生成完整离线 APK。

```powershell
./android/build-apk.ps1 -PortableZip "D:/Downloads/Tsukihime-Remaster-AllAges-v1.9.9-Portable.zip"
```

将示例 ZIP 路径换成实际下载位置。脚本默认读取 `ANDROID_HOME` 和 `JAVA_HOME`，也会查找默认位置的 Android SDK 和 Android Studio 自带的 JDK。可以用 `-AndroidSdk` 和 `-JavaHome` 指定路径。构建脚本会运行 `npm run build`，并用本地调试密钥签名 APK。

产物位于 `android/build/`，基础版为 `tsukiweb-all-ages.apk`，完整版为 `tsukiweb-all-ages-offline.apk`。

## 从源码构建 IPA

### 在 Windows 上发起云构建

将包含 `.github/workflows/ios.yml` 的代码推送到自己 GitHub 仓库的默认分支后，打开 Actions → Build unsigned iOS IPA → Run workflow。成功后下载 Artifacts 中的 Tsuki-unsigned，解压得到 `Tsuki-unsigned.ipa`。工作流只构建基础版，无需上传影音或签名证书。

### 在 Mac 上构建

准备完整 Xcode（含 iOS SDK）、Python 3.9+、Node.js 22.18+ 和 XcodeGen（`brew install xcodegen`）。在仓库根目录执行 `npm ci`，再选择一条命令。

```sh
# 基础版
python3 ios/build.py
# 内置影音版，替换为自己的 ZIP 路径
python3 ios/build.py --portable "/path/to/Tsukihime-Remaster-AllAges-v1.9.9-Portable.zip"
```

构建会下载并校验 GCDWebServer 3.5.4，生成 Xcode 工程。产物为 `ios/build/Tsuki-unsigned.ipa` 或 `ios/build/Tsuki-offline-unsigned.ipa`。两者均未签名，不能直接安装。可用自己的开发签名和描述文件签名，或打开生成的 `ios/Tsuki.xcodeproj`，在 Signing & Capabilities 选择 Team 和可用的 Bundle Identifier，连接设备运行。后续更新保持标识符一致。重新生成工程会覆盖手动设置。

## 项目结构

- [`src/`](../src/) 和 [`tsukiweb-common/`](../tsukiweb-common/) 包含 React/TypeScript 游戏界面、播放引擎和存档逻辑。
- [`android/`](../android/) 包含 Java 外壳、WebView 和 APK 构建脚本。点击图标后，App 会启动只监听 `127.0.0.1:18889` 的 HTTP 服务，供 WebView 读取游戏页面和媒体。应用还会在原生存储中保留存档快照。
- [`ios/`](../ios/) 使用 WKWebView 访问本机 `127.0.0.1:18890`，并在 Application Support 中保存存档快照。
- [`launchers/`](../launchers/) 保留上游的桌面启动器。网页版本的使用说明见 [上游项目](https://github.com/heruixii/tsukihime-remake-web-all-ages)。

## 致谢与版权

- 《月姬》原作及角色、剧本、音乐版权归 **TYPE-MOON** 所有，请支持官方正版。
- 全年龄网页重制由 **ALTIRKIE** 制作，基于 [tsukiweb-public](https://github.com/requinDr/tsukiweb-public)（MIT License）。
- 中文文本致谢：月姬野人汉化组、假面骑士、朱月临时汉化组。
- 本项目仅供个人技术学习与同人交流，永久免费，严禁用于任何商业用途、收费分发或倒卖。
