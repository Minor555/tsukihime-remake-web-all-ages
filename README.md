# 月姬 · 重制版 | Android / iOS 全年龄离线版

[![最新版本](https://img.shields.io/github/v/release/Minor555/tsukihime-remake-web-all-ages)](https://github.com/Minor555/tsukihime-remake-web-all-ages/releases/latest)
[![累计下载量](https://img.shields.io/github/downloads/Minor555/tsukihime-remake-web-all-ages/total)](https://github.com/Minor555/tsukihime-remake-web-all-ages/releases)
![Android 7.0+](https://img.shields.io/badge/Android-7.0%2B-26734d)
![iOS 16+](https://img.shields.io/badge/iOS-16%2B-345080)

在手机和平板上离线阅读 2000 年原版《月姬》的五条剧情路线。本项目将[全年龄网页版](https://github.com/heruixii/tsukihime-remake-web-all-ages)移植到移动端，与 2021 年官方重制版《月姬 R》是不同作品。

## 下载与安装

**[查看最新版本与更新说明](https://github.com/Minor555/tsukihime-remake-web-all-ages/releases/latest)** · [安装与存档指南](docs/mobile.md)

| 系统 | v1.9.9 完整离线版 | 安装方式 |
| --- | --- | --- |
| Android 7.0 及以上 | [下载 APK（1.44 GB）](https://github.com/Minor555/tsukihime-remake-web-all-ages/releases/download/v1.9.9/Tsuki-v1.9.9-offline.apk) | 打开 APK，按系统提示安装 |
| iOS / iPadOS 16 及以上（实验性） | [下载 IPA（1.41 GB）](https://github.com/Minor555/tsukihime-remake-web-all-ages/releases/download/v1.9.9/Tsuki-v1.9.9-offline-unsigned.ipa) | **未签名**，需自行签名后安装 |

两个安装包均已内置影音，无需另下 Portable 资源包。**更新前请先导出存档，保留旧版应用，避免卸载后丢失进度。**

## 游戏画面与功能

![Android 离线版序章截图，月夜背景上的中文对白](docs/android-prologue.png)

- **离线游玩** · 无需联网即可加载背景、配乐和日语角色配音。
- **双语阅读** · 支持双语字幕，方便对照原文。
- **存档迁移** · 可通过 `.thfull` 文件在网页版、Android 和 iOS 之间转移进度。

## 保存与迁移

游戏中选择「贴上浮签 → 新存档」，从「寻找浮签」读档。换设备时，在原设备打开「环境设置 → 进阶设置 → 导出」，将 `.thfull` 文件传到新设备，再从同一菜单选择「导入」。导入会替换目标设备的存档和设置，请先备份。

## 从源码构建

[移动端指南](docs/mobile.md)提供 Windows 构建 APK、GitHub Actions 构建基础 IPA、macOS 构建完整 IPA 的步骤，以及基础版导入影音的方法。

## 来源与致谢

全年龄网页重制由 **ALTIRKIE** 制作，基于 [tsukiweb-public](https://github.com/requinDr/tsukiweb-public)。感谢[上游项目](https://github.com/heruixii/tsukihime-remake-web-all-ages)及月姬野人汉化组、假面骑士、朱月临时汉化组。

原作版权归 **TYPE-MOON** 所有。仅供非商业学习与同人交流，禁止收费分发或倒卖，请支持正版。
