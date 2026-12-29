# SolidWorks MCP

**1228.1.0 · Windows x64 · Codex / MCP · SOLIDWORKS 2025 SP05**

[English](README.en.md) · [安装说明](docs/installation.md) · [构建与测试](docs/development.md) · [验证范围](docs/sp05-customization.md)

用尺寸、工程图片或 PDF 创建可编辑的参数化零件。你可以先预演建模计划，再通过 COM 连接已打开的 SolidWorks，保存原生模型并读回检查。

本项目基于 [qdaia/Auto-SolidWorks v1222](https://github.com/qdaia/Auto-SolidWorks/tree/f88c49a3117bf926c50825c9b77d6d1302253462)。针对 2025 SP05 增加了实例检查、跨客户端执行锁、中文工程命名规范和零件自动版本号。启用 `autoVersion=true` 后，原生零件及 STEP、STL 共用版号，已有文件会保留。

## 快速开始

准备已授权的 SolidWorks 2025 SP05、.NET SDK 10.0.405、Python 3.10+ 和 64 位 PowerShell 7.6+。在 PowerShell 中运行以下命令。

```powershell
git clone https://github.com/AuTmo5/SolidWorks-MCP.git
Set-Location SolidWorks-MCP
.\scripts\build-sp05.ps1
.\scripts\test-sp05.ps1
```

使用非默认目录时，可先将 `SOLIDWORKS_INTEROP_DIR` 设为安装目录下的 `api\redist`。构建和测试完成后，用 `.\install.ps1` 将插件注册到支持插件的 Codex CLI。重启 Codex，手动打开一个空闲、无文档的 SolidWorks 实例，先调用 `cad_executor_health`。

公开版已通过 15 组托管回归和 143 项 MCP 离线检查。原生装配、工程图和复杂曲面仍需实机验证。下方图片和演示来自上游项目。

## 三耳支座建模示例

上游在 SolidWorks 2025 SP0 中复建了主筒、三处耳板和中心通孔。

| ① 主筒与分层开口 | ② 三个耳板与耳孔 | ③ Ø20 中心通孔 |
| :---: | :---: | :---: |
| ![主筒和分层开口](docs/examples/three-lug-bracket/01-hub.png) | ![三个方向的耳板和耳孔](docs/examples/three-lug-bracket/02-lugs.png) | ![切出中心通孔的三耳支座](docs/examples/three-lug-bracket/03-bore.png) |

[查看建模步骤与尺寸](docs/examples/three-lug-bracket/README.md)

## 原生工程图

> 将已保存的三耳支座导出为 A3 工程图，图号 EX-03。保留三视图和整体轴测图，填写技术要求和标题栏，保存 SLDDRW 和 PDF。

![三耳支座 A3 原生工程图](docs/examples/three-lug-bracket/04-drawing-a3.png)

整机总图可选 A0。装配图支持顶层明细表、可见组件序号和按视图隐藏外罩。出图使用本机 GB 模板，自动尺寸只覆盖可关联的部分几何，制造前需补齐并核对尺寸和公差。

## 从输入到交付

提供工程图片、PDF 或明确尺寸，插件将输入整理为可检查的建模计划，再通过本机 SolidWorks 执行。你可以继续修改驱动尺寸，检查几何与装配关系，并保存可编辑的原生文件。

| 工作内容 | 提供的能力与输出 |
| --- | --- |
| 参数化零件 | 草图与约束、拉伸、旋转、孔、圆角倒角、扫描、放样、阵列、多实体、钣金和焊件；SLDPRT / STEP / STL |
| 设计参数 | 全局变量、尺寸方程、配置表达式、单位检查、特征抑制及保存后的读回 |
| 既有模型 | 副本修改、持久引用、局部及整件几何检查、限定范围的拓扑历史与修复回执 |
| 装配体 | 组件、配合、干涉检查、限定空间树机构自由度检查；SLDASM |
| 执行管理 | 请求状态与结果查询，执行器保留超时、租约和恢复检查 |

## 测试案例

### 拱形支座：建模过程

根据三视图与尺寸创建拱形底座、立板、圆柱凸台、通孔、半圆槽和 R3 圆角。

<p>
<a href="docs/examples/arch-support/modeling-process.gif"><img src="docs/examples/arch-support/modeling-process.gif" width="800" alt="拱形支座的 SolidWorks 原生建模过程"></a>
</p>

### 空心轴

下图为历史示例。

<picture><img src="docs/examples/hollow-shaft/model-preview.png" width="480" alt="空心轴等轴视图"></picture>

<picture><source srcset="docs/examples/hollow-shaft/drawing-preview.svg" type="image/svg+xml"><img src="docs/examples/hollow-shaft/drawing-preview.png" width="1200" alt="空心轴工程图 PDF 矢量预览"></picture>

工程图 PDF：`docs/examples/hollow-shaft/drawing.pdf`

## 本地运行与能力查询

CAD 执行、原生文件和几何检查在本机完成。SolidWorks 由使用者安装并授权。图片和 PDF 由模型判读。PDF 栅格化依赖可按需配置。

<!-- AUTO-SOLIDWORKS-CONTRACT:BEGIN -->
本地版本：`1228.1.0`；修订：`source-four-stage-2`。默认识图、尺寸绑定、编译、建模四步；保留真实参数/单位/源图端点检查和建模保存，详见[能力清单](plugins/auto-solidworks/skills/auto-solidworks/references/capability-manifest.json)。
<!-- Capability manifest SHA256: ffdff0b685b43b7c3d8b894f137ce2fcf610c9e78f72bd73a6d93c62b85fdbab -->
<!-- AUTO-SOLIDWORKS-CONTRACT:END -->

[基础示例](plugins/auto-solidworks/skills/auto-solidworks/basic-examples.md)

## 本地定制说明与反馈

[源码构建与测试](docs/development.md) · [架构说明](docs/architecture.md) · [第三方声明](THIRD_PARTY_NOTICES.md) · [提交问题](https://github.com/AuTmo5/SolidWorks-MCP/issues)

项目使用 MIT 许可证，见 [LICENSE](LICENSE)。SolidWorks 及其他第三方组件遵循各自的授权与许可。
