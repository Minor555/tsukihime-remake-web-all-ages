# 月姬 · 重制版（Android 全年龄离线版）

这是 [《月姬 · 重制版》全年龄离线网页版](https://github.com/heruixii/tsukihime-remake-web-all-ages) 的 Android 移植分支。点开 App 即可在内置 WebView 中游玩。导入或随包预装影音资源后，背景、配乐和日语配音均可离线加载。游戏沿用上游的全年龄剧本、画风切换、四套配乐和双语字幕。

## 安装和游玩

APK 由下方的构建命令生成，输出位于 `android/build/`。应用的最低安装版本为 Android 7.0，已在 Android 12 模拟器上验证启动、序章影音播放、新建存档和重启后读档。

| APK | 安装后的用法 |
| --- | --- |
| `tsukiweb-all-ages-offline.apk` | 内置背景、配乐和语音，安装后点图标即可游玩。 |
| `tsukiweb-all-ages.apk` | 自带网页和剧本。首次启动时选择上游的完整 `-Portable.zip` 导入影音，或在游戏标题页按系统返回键打开「导入离线资源」。请为解压后的资源预留设备空间。 |

完整 ZIP 可从 [上游 Releases](https://github.com/heruixii/tsukihime-remake-web-all-ages/releases) 获取。

## 存档和迁移

- 游戏内选择「贴上浮签 → 新存档」保存进度，从「寻找浮签」读取。
- 从网页版迁移时，先在原来的浏览器导出 `.thfull`，再在 App 内打开「环境设置 → 进阶设置 → 导入」，选择该文件。
- 覆盖安装更新时，请使用同一签名。重新签名或卸载前，先通过「环境设置 → 进阶设置 → 导出」备份 `.thfull`。自行构建时，保留 `android/build/debug.keystore` 供后续版本使用。

## 从源码构建 APK

在 Windows 上准备 PowerShell、Node.js 22.18 或更新版本、JDK 17 或更新版本、Android SDK Platform 36 和 Build Tools 36.1.0。在仓库根目录运行以下命令。

生成基础 APK：

```powershell
npm ci
./android/build-apk.ps1
```

生成带完整影音的离线 APK：

```powershell
./android/build-apk.ps1 -PortableZip "D:/Downloads/Tsukihime-Remaster-AllAges-v1.9.5-Portable.zip"
```

将示例 ZIP 路径换成实际下载位置。脚本默认读取 `ANDROID_HOME` 和 `JAVA_HOME`，也会查找默认位置的 Android SDK 和 Android Studio 自带的 JDK。可以用 `-AndroidSdk` 和 `-JavaHome` 指定路径。构建脚本会运行 `npm run build`，并用本地调试密钥签名 APK。

## 项目结构

- [`src/`](src/) 和 [`tsukiweb-common/`](tsukiweb-common/) 包含 React/TypeScript 游戏界面、播放引擎和存档逻辑。
- [`android/`](android/) 包含 Java 外壳、WebView 和 APK 构建脚本。点击图标后，App 会启动只监听 `127.0.0.1:18889` 的 HTTP 服务，供 WebView 读取游戏页面和媒体。存档保存在应用内的 WebView 中。
- [`launchers/`](launchers/) 保留上游的桌面启动器。网页版本的使用说明见 [上游项目](https://github.com/heruixii/tsukihime-remake-web-all-ages)。

## 致谢与版权

- 《月姬》原作及角色、剧本、音乐版权归 **TYPE-MOON** 所有，请支持官方正版。
- 全年龄网页重制由 **ALTIRKIE** 制作，基于 [tsukiweb-public](https://github.com/requinDr/tsukiweb-public)（MIT License）。
- 中文文本致谢：月姬野人汉化组、假面骑士、朱月临时汉化组。
- 本项目仅供个人技术学习与同人交流，永久免费，严禁用于任何商业用途、收费分发或倒卖。

## iOS 离线版（实验性）

目标为 iOS / iPadOS 16 及以上，横屏运行。原生编译和真机播放尚待验证。应用通过 WKWebView 访问仅监听本机的 HTTP 服务，固定使用 127.0.0.1:18890 以保持存档来源一致。请在更新、换签或删除应用前备份存档。

### 在 Windows 上发起云构建

将包含 `.github/workflows/ios.yml` 的代码推送到自己 GitHub 仓库的默认分支后，打开 Actions → Build unsigned iOS IPA → Run workflow。成功后下载 Artifacts 中的 Tsuki-unsigned，解压得到 `Tsuki-unsigned.ipa`。工作流只构建基础版，无需上传影音或签名证书。

### 在 Mac 上构建

准备完整 Xcode（含 iOS SDK）、Python 3.9+、Node.js 22.18+ 和 XcodeGen（`brew install xcodegen`）。在仓库根目录执行 `npm ci`，再选择一条命令。

```sh
# 基础版
python3 ios/build.py
# 内置影音版，替换为自己的 ZIP 路径
python3 ios/build.py --portable "/path/to/Tsukihime-Remaster-AllAges-v1.9.5-Portable.zip"
```

构建会下载并校验 GCDWebServer 3.5.4，生成 Xcode 工程。产物为 `ios/build/Tsuki-unsigned.ipa` 或 `ios/build/Tsuki-offline-unsigned.ipa`。两者均未签名，不能直接安装。可用自己的开发签名和描述文件签名，或打开生成的 `ios/Tsuki.xcodeproj`，在 Signing & Capabilities 选择 Team 和可用的 Bundle Identifier，连接设备运行。后续更新保持标识符一致。重新生成工程会覆盖手动设置。

### 导入影音和验证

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

彻底退出应用后开启飞行模式，重新启动，检查序章背景、语音、配乐和场景切换。新建存档后重启读档，再通过环境设置导出 .thfull，检查「文件 → 月姬」根目录并尝试重新导入。基础版不在应用内解压 ZIP。
