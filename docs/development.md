# SolidWorks MCP 1228.1.0 构建与测试

[English](development.en.md) · [安装与运行](installation.md)

在 Windows x64 上安装 .NET SDK 10.0.405、Python 3.10+、64 位 PowerShell 7.6+ 和已授权的 SOLIDWORKS 2025 SP05。首次还原依赖需要访问 NuGet。打开 PowerShell，在仓库根目录运行以下命令。

```powershell
.\scripts\build-sp05.ps1
.\scripts\test-sp05.ps1
```

脚本会查找本机 Interop 33.5.0.53。使用自定义安装目录时，将 `SOLIDWORKS_INTEROP_DIR` 设为安装目录下的 `api\redist`，也可以给两个脚本分别传入 `-SolidWorksInteropDir`。

构建脚本检查能力契约并将程序写入 `plugins/auto-solidworks/runtime/`。离线测试运行 15 组托管回归，检查 MCP 接口和建模预演，结果写入 `artifacts/offline-sp05-*`。也可使用 `-OutputDirectory` 指定仓库内尚不存在的目录。

## 仓库检查

```powershell
python scripts/check-repository.py
python scripts/check-plugin-contract.py
python tests/final_review_regression.py
```

以上步骤不会注册插件或调用 SolidWorks COM。公开版已通过 143 项 MCP 离线检查。原生建模、保存重开与导出需要在实机上另行验证，详见[验证范围](sp05-customization.md)。
