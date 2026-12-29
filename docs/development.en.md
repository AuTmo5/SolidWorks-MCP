# Building and testing SolidWorks MCP 1228.1.0

[简体中文](development.md) · [Installation](../README.en.md)

Use Windows x64 with .NET SDK 10.0.405, Python 3.10+, 64-bit PowerShell 7.6+ and a licensed installation of SOLIDWORKS 2025 SP05. The initial restore needs access to NuGet. Run these commands from the repository root in PowerShell.

```powershell
.\scripts\build-sp05.ps1
.\scripts\test-sp05.ps1
```

Both scripts look for local Interop 33.5.0.53. For a custom installation, set `SOLIDWORKS_INTEROP_DIR` to the installation's `api\redist` folder or pass `-SolidWorksInteropDir` to both scripts.

The build checks capability contracts and publishes to `plugins/auto-solidworks/runtime/`. The offline test script runs 15 managed regression suites and checks MCP schemas and modeling dry runs. It writes results to `artifacts/offline-sp05-*`. To select a new directory inside the checkout, pass `-OutputDirectory`.

## Repository checks

```powershell
python scripts/check-repository.py
python scripts/check-plugin-contract.py
python tests/final_review_regression.py
```

These steps leave Codex registration untouched and do not call SolidWorks COM. The public version passed 143 offline MCP checks. Native modeling, save and reopen operations, and exports require separate testing on a workstation with SolidWorks.
