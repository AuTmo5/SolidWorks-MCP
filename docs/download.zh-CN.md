# 上游 Auto SolidWorks v1222 归档说明

下方下载链接仅供查阅上游 .NET 9 版本。安装本仓库的 SolidWorks MCP 1228.1.0 请按 [.NET 10 构建说明](development.md)操作。

**简体中文** | [English](download.en.md) · [返回 README](../README.md)

上游归档版本为 **1222**，发布于 2026 年 12 月 22 日。

[Windows x64 安装包](https://github.com/qdaia/Auto-SolidWorks/releases/download/v1222/auto-solidworks-1222-windows-x64.zip) · [SHA-256](https://github.com/qdaia/Auto-SolidWorks/releases/download/v1222/auto-solidworks-1222-windows-x64.zip.sha256) · [源码包](https://github.com/qdaia/Auto-SolidWorks/archive/refs/tags/v1222.zip) · [Release](https://github.com/qdaia/Auto-SolidWorks/releases/tag/v1222) · [更新说明](release-1222.zh-CN.md)

准备 Windows x64、已激活的本机 SolidWorks、.NET 9 Windows Desktop Runtime x64 和支持插件的 Codex。核对SHA-256，解压到长期保留的目录后运行：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\install.ps1
```

打开新的 Codex 聊天并启用 Auto SolidWorks。自定义SolidWorks路径使用 -SolidWorksInteropDir 参数，详见[安装说明](installation.md)。

ZIP包含运行时、技能、文档、许可与逐文件SHA256SUMS.json；Interop从本机SolidWorks准备。AI实际读图，不运行OCR。PDF 栅格化使用本机依赖。默认四步工作流，不自动追加独立交付审核。
