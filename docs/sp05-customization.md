# SolidWorks 2025 SP05 本机定制版 1228.1.0

本地插件 `solidworks-mcp-sp05` 以 [qdaia/Auto-SolidWorks v1222](https://github.com/qdaia/Auto-SolidWorks/tree/f88c49a3117bf926c50825c9b77d6d1302253462) 为基础，保留 MIT 许可。市场名为 `solidworks-mcp-local`。安装步骤见[本机安装说明](installation.md)。

## 使用流程

1. 使用同一桌面、相同权限的 Codex 和 SolidWorks。手动开启一个 2025 SP05 实例，保持无文档、无活动命令。插件使用 64 位 PowerShell 7.6 以上版本加载 .NET 程序，通过 COM 连接已运行的实例，不自行启动软件。
2. 调用 `cad_executor_health`，检查 `available`、PID 和修订号 `33.5.0`。需要固定进程时设置 `SW_PERSONAL_EXPECTED_PID`。多实例、实例繁忙或版本不符时，原生操作会停止。
3. 用 `cad_create_model_plan` 传绝对路径。零件计划传 `autoVersion=true` 后，SLDPRT 和 STEP、STL 导出文件将共用下一个版号。默认关闭此开关以保留显式路径。装配与工程图使用指定的新路径。禁止覆盖已有输出。
4. 核对 `native_output_path` 和 `export_paths`，先用 `cad_build_model` 加 `dryRun=true` 预演，再按计划执行。计划不会预留文件名，若已占用，重新规划。用 `cad_inspect_model` 读回核验。中断后先用 `cad_execution_status` 查询原请求，结果不确定时不要重放。

技能默认采用毫米、中文工程命名、完全定义草图和独立的任务交付目录 `%USERPROFILE%\Documents\SolidWorks-MCP\deliveries\YYYY-MM-DD\项目名`。用户可以指定其他目录。各客户端共享 `%LOCALAPPDATA%\SolidWorks-MCP\sp05` 下的原生执行锁和回执，运行期间不要清理此目录。此锁只协调本插件的客户端。

## 验证范围

公开版通过了构建、15 组托管回归和 143 项 MCP 离线检查。此前的本地定制版曾完成矩形板件原生保存、重开和 STEP 导出。公开版尚未复测原生建模、装配、工程图和复杂曲面。Boundary 编辑器读回仅限 SP05，实验开关 `SW_PERSONAL_EXPERIMENTAL_BOUNDARY` 默认关闭。

源码使用本地 SDK 10.0.405、MCP SDK 2.5.0 和 Hosting 11.0.1。安装包不分发 SolidWorks 的 Interop DLL。运行 `install.ps1 -SkipCodex` 仅从本机补齐授权依赖。常规安装会写入 Codex 插件配置。
