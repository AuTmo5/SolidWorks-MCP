# Historical upstream v1222 download

The downloads below are archived upstream .NET 9 packages. For SolidWorks MCP 1228.1.0, follow the [.NET 10 build instructions](development.en.md).

[简体中文](download.zh-CN.md) | **English** · [README](../README.en.md)

Upstream archive **1222** was released on December 22, 2026.

[Windows x64 package](https://github.com/qdaia/Auto-SolidWorks/releases/download/v1222/auto-solidworks-1222-windows-x64.zip) · [SHA-256](https://github.com/qdaia/Auto-SolidWorks/releases/download/v1222/auto-solidworks-1222-windows-x64.zip.sha256) · [Source ZIP](https://github.com/qdaia/Auto-SolidWorks/archive/refs/tags/v1222.zip) · [Release](https://github.com/qdaia/Auto-SolidWorks/releases/tag/v1222) · [Release notes](https://github.com/qdaia/Auto-SolidWorks/releases/tag/v1222)

Prepare Windows x64, activated local SolidWorks, .NET 9 Windows Desktop Runtime x64 and Codex with plugin support. Verify the checksum, extract to a retained directory and run:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\install.ps1
```

Open a new Codex chat and enable Auto SolidWorks. Custom SolidWorks installations use -SolidWorksInteropDir; see [installation](installation.md).

The ZIP includes runtime, skills, documentation, licenses and SHA256SUMS.json. Interop comes from local SolidWorks. AI reads drawings without OCR. PDF rasterization uses a local dependency. The default four stages do not add a separate delivery audit.
