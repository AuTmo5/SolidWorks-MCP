# 安装与运行 SolidWorks MCP

## 本机目标

- SOLIDWORKS 2025 SP05；API `RevisionNumber=33.5.0`；两份授权本机 interop 版本 `33.5.0.53`。所有 CAD COM 调用仍由安装的 SolidWorks 完成。
- MCP SDK `2.5.0`、Microsoft hosting `11.0.1`；受支持的 .NET 10；由 `global.json` 固定的本地 SDK `10.0.405`。
- 运行入口需要 64 位 PowerShell 7.6 或以上版本，已在 7.7 上测试。请确保客户端能找到 `pwsh.exe`。启动脚本在同一桌面进程内加载 MCP 和执行器，使用仅限当前用户的独立命名管道。
- 原生操作前手动打开一个空闲的 SolidWorks 2025 SP05，和 Codex 保持相同桌面与权限。先调用 `cad_executor_health`。有文档、活动命令、多个实例或版本不符时停止。插件不会自行打开 SolidWorks。可用进程环境变量 `SW_PERSONAL_EXPECTED_PID` 锁定指定实例。
- 插件包含上游建模 skill 和单独的 `solidworks-sp05` skill；后者限定中文工程命名、完全定义草图、独立任务输出目录、V1/V2 版本化且不覆盖原件。

## 源码构建

安装 .NET SDK 10.0.405 和 Python 3.10+。首次构建需访问 NuGet。脚本自动查找授权安装的 Interop。若未找到，将 `SOLIDWORKS_INTEROP_DIR` 设为包含两份 `SolidWorks.Interop.*.dll` 的目录，通常是安装目录下的 `api\redist`。从仓库根目录运行以下命令。

```powershell
.\scripts\build-sp05.ps1
```

构建产物位于 `plugins/auto-solidworks/runtime/`，构建过程不注册 Codex 插件，也不产生 CAD 文件。

完整托管回归（含独立 SW25SP05 修订门正反例）：

```powershell
.\scripts\test-sp05.ps1
```

脚本构建并运行 15 组托管回归和 MCP 离线校验，期间不连接 SolidWorks。

## 注册插件

完成构建和回归后，运行以下命令，将插件注册到本机 Codex。此操作会更新 Codex 插件配置。

```powershell
.\install.ps1
```

注册名是 `solidworks-mcp-local`，插件名是 `solidworks-mcp-sp05`。MCP 仅在 Codex 后续按需调用时启动；构建或注册不关闭、清空、覆盖或重启 SolidWorks 文档。可以运行 `codex plugin list` 查看状态；如修改配置，在使用前重启 Codex。

## 工程输出路径

默认交付目录为 `%USERPROFILE%\Documents\SolidWorks-MCP\deliveries\YYYY-MM-DD\<项目名>\`。可指定其他位置，提交计划前将环境变量展开为绝对路径。后续修改保留原项目路径，新建版次。详见[设计规范](../plugins/auto-solidworks/skills/solidworks-sp05/SKILL.md)。

## 兼容性与失败恢复

本机仅连接 API 修订号为 `33.5.0` 的实例。Boundary 曲面特征编辑读回功能默认关闭，尚未进行原生验收。上游示例的验证记录仅对应原版本。

命令挂起或中断时，先使用原请求 `request_id` 查询 `cad_execution_status`；结果未知或仍 pending 时严禁重放写操作。任何恢复动作仅针对本机状态一致且 PID 退出的 health lease。严禁强杀 SOLIDWORKS 或丢弃尚未验证的模型。
