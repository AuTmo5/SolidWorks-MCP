# SolidWorks MCP

**1228.1.0 · Windows x64 · Codex / MCP · SOLIDWORKS 2025 SP05**

[简体中文](README.md) · [Build and test](docs/development.en.md)

Create editable, parametric parts from dimensions, drawings or PDF pages. Review the plan and run a dry run before connecting over COM to an existing SolidWorks session.

Based on [qdaia/Auto-SolidWorks v1222](https://github.com/qdaia/Auto-SolidWorks/tree/f88c49a3117bf926c50825c9b77d6d1302253462), this edition adds SP05 session checks, a shared execution lock, Chinese engineering naming conventions and optional part versioning. Set `autoVersion=true` to choose a common unused version for SLDPRT, STEP and STL outputs.

## Quick start

Install a licensed copy of SOLIDWORKS 2025 SP05, .NET SDK 10.0.405, Python 3.10+ and x64 PowerShell 7.6+. Run the following in PowerShell.

```powershell
git clone https://github.com/AuTmo5/SolidWorks-MCP.git
Set-Location SolidWorks-MCP
.\scripts\build-sp05.ps1
.\scripts\test-sp05.ps1
```

For custom installations, set `SOLIDWORKS_INTEROP_DIR` to the local `api\redist` directory before building. Run `.\install.ps1` to register the plugin with a plugin-capable Codex CLI. Restart Codex, open a single idle SolidWorks instance with no documents and call `cad_executor_health`.

This edition passed 15 managed suites and 143 offline MCP checks. Native assemblies, drawings and complex surfaces still require validation. The illustrations below come from the upstream project.

## Three-lug bracket

The upstream example uses SolidWorks 2025 SP0 to model the hub, three lugs and the central bore.

| ① Hub and stepped openings | ② Three lugs and holes | ③ Ø20 through bore |
| :---: | :---: | :---: |
| ![Hub](docs/examples/three-lug-bracket/01-hub.png) | ![Lugs](docs/examples/three-lug-bracket/02-lugs.png) | ![Finished bracket](docs/examples/three-lug-bracket/03-bore.png) |

## Native drawings

> Create an A3 drawing of the saved three-lug bracket with drawing number EX-03. Include three orthographic views, an isometric view, technical notes and a title block. Save both SLDDRW and PDF files.

![A3 drawing of the three-lug bracket exported from SolidWorks](docs/examples/three-lug-bracket/04-drawing-a3.png)

Choose A0 for a general assembly drawing. Assembly drawings support a top-level bill of materials, balloons for visible components and the option to hide covers in orthographic views. Drawing export uses local GB templates. Review and complete dimensions and tolerances before manufacturing.

## From input to deliverable

Provide an engineering image, PDF or explicit dimensions. The plugin turns the input into an inspectable modeling plan and executes it through local SolidWorks. Continue by editing driving dimensions, checking geometry and assembly relationships, and saving editable native files.

| Workflow | Capabilities and outputs |
| --- | --- |
| Parametric parts | Sketches and constraints, extrudes, revolves, holes, fillets/chamfers, sweeps, lofts, patterns, multi-body parts, sheet metal and weldments; SLDPRT / STEP / STL |
| Design parameters | Global variables, dimension equations, configuration expressions, unit checks, feature suppression and saved readback |
| Existing models | Copy-based edits, persistent references, local/whole-model geometry checks, bounded topology history and repair receipts |
| Assemblies | Components, mates, interference checks and bounded spatial-tree mobility checks; SLDASM |
| Execution management | Execution status and results. The executor keeps its timeout, lease and recovery checks. |

## Examples

### Arched support: Modeling process

The three-view drawing and dimensions are used to create the arched base, upright wall, cylindrical boss, through hole, semicircular notch, and R3 fillets.

<p>
<a href="docs/examples/arch-support/modeling-process.gif"><img src="docs/examples/arch-support/modeling-process.gif" width="800" alt="Arched support native SolidWorks modeling process"></a>
</p>

### Hollow shaft

The images below show an earlier example.

<picture><img src="docs/examples/hollow-shaft/model-preview.png" width="480" alt="Hollow shaft, isometric view"></picture>

<picture><source srcset="docs/examples/hollow-shaft/drawing-preview.svg" type="image/svg+xml"><img src="docs/examples/hollow-shaft/drawing-preview.png" width="1200" alt="Hollow shaft engineering drawing, vector PDF preview"></picture>

Engineering drawing PDF: `docs/examples/hollow-shaft/drawing.pdf`

## Local execution and capability queries

CAD execution, native files and geometry checks run locally. Users install and license SolidWorks. The selected model interprets images and PDF pages. PDF rasterization dependencies can be configured as needed.

<!-- AUTO-SOLIDWORKS-CONTRACT:BEGIN -->
Local version `1228.1.0` · Revision `source-four-stage-2`. The default workflow covers drawing recognition, dimension binding, compilation and modeling. The plugin checks model parameters, units and endpoints in the source drawing, then saves the native model. See the [capability manifest](plugins/auto-solidworks/skills/auto-solidworks/references/capability-manifest.json).
<!-- Capability manifest SHA256: ffdff0b685b43b7c3d8b894f137ce2fcf610c9e78f72bd73a6d93c62b85fdbab -->
<!-- AUTO-SOLIDWORKS-CONTRACT:END -->

[Basic examples](plugins/auto-solidworks/skills/auto-solidworks/basic-examples.md)

## Development and feedback

[Build and test](docs/development.en.md) · [Architecture](docs/architecture.en.md) · [Third-party notices](THIRD_PARTY_NOTICES.md) · [Report an issue](https://github.com/AuTmo5/SolidWorks-MCP/issues)

This project uses the MIT license; see [LICENSE](LICENSE). SolidWorks and other third-party components retain their own licenses.
