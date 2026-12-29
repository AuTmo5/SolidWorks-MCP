param([string]$SolidWorksInteropDir, [switch]$SkipCodex)
$ErrorActionPreference = 'Stop'
if (-not (Get-Command pwsh.exe -ErrorAction SilentlyContinue)) { throw 'This plugin needs x64 PowerShell 7.6 or later on PATH.' }
& pwsh.exe -NoProfile -NonInteractive -Command 'if ($PSVersionTable.PSVersion -lt [version]"7.6" -or -not [Environment]::Is64BitProcess -or [Environment]::Version.Major -lt 10) { exit 1 }'
if ($LASTEXITCODE -ne 0) { throw 'This plugin needs x64 PowerShell 7.6 or later with .NET 10+.' }
$root = $PSScriptRoot
$plugin = Join-Path $root 'plugins\auto-solidworks'
$runtime = Join-Path $plugin 'runtime'
foreach ($relative in @('mcp\AutoSolidWorks.ModelingMcp.exe','executor\CadModeling.Executor.SolidWorks.exe')) {
    if (-not (Test-Path -LiteralPath (Join-Path $runtime $relative))) {
        throw 'Compiled runtime is missing. Download the Windows plugin ZIP from Releases, or run scripts\build.ps1 first.'
    }
}
# Both applications are self-contained win-x64 .NET 10 executables; they do not install or modify a machine-wide .NET runtime.
$deps = Get-Content -Raw -LiteralPath (Join-Path $runtime 'executor\CadModeling.Executor.SolidWorks.deps.json') | ConvertFrom-Json
$targetGraph = $deps.targets.PSObject.Properties[$deps.runtimeTarget.name].Value
$executorEntry = @($targetGraph.PSObject.Properties | Where-Object Name -like 'CadModeling.Executor.SolidWorks/*')
if ($executorEntry.Count -ne 1) { throw 'Missing executor dependency information. Rebuild the executor.' }
$dependencies = $executorEntry[0].Value.dependencies
$interop = & (Join-Path $root 'scripts\find-solidworks.ps1') -SolidWorksInteropDir $SolidWorksInteropDir `
    -RequiredVersion $dependencies.'SolidWorks.Interop.sldworks' -RequiredConstantsVersion $dependencies.'SolidWorks.Interop.swconst'
$names = 'SolidWorks.Interop.sldworks.dll','SolidWorks.Interop.swconst.dll'
foreach ($name in $names) {
    $simpleName = [IO.Path]::GetFileNameWithoutExtension($name)
    $required = [version]$executorEntry[0].Value.dependencies.$simpleName
    $local = [Reflection.AssemblyName]::GetAssemblyName((Join-Path $interop $name))
    if (-not $required -or $local.Name -ne $simpleName -or $local.Version.Major -ne $required.Major -or $local.Version -lt $required) {
        throw "SW_INTEROP_MISMATCH: $simpleName requires $required, local version is $($local.Version). Build this source with scripts\build.ps1 -SolidWorksInteropDir pointing to the target installation."
    }
    $source = Join-Path $interop $name
    $target = Join-Path $runtime "executor\$name"
    if (Test-Path -LiteralPath $target) {
        if ((Get-FileHash -LiteralPath $source).Hash -ne (Get-FileHash -LiteralPath $target).Hash) {
            throw "Different local interop already exists at $target. Extract this release into a new directory."
        }
    }
}
# Validate both files before copying either one. A failed preflight is safe to retry.
foreach ($name in $names) {
    $target = Join-Path $runtime "executor\$name"
    if (-not (Test-Path -LiteralPath $target)) {
        Copy-Item -LiteralPath (Join-Path $interop $name) -Destination $target -ErrorAction Stop
    }
}
if ($SkipCodex) { Write-Output 'Runtime prerequisites prepared. Codex configuration was not changed.'; return }
# Prefer the desktop CLI, whose configuration schema matches this installation.
$desktopCliRoot = Join-Path $env:LOCALAPPDATA 'OpenAI\Codex\bin'
$desktopCli = if (Test-Path -LiteralPath $desktopCliRoot) {
    Get-ChildItem -LiteralPath $desktopCliRoot -Directory | ForEach-Object {
        $candidate = Join-Path $_.FullName 'codex.exe'
        if (Test-Path -LiteralPath $candidate) { Get-Item -LiteralPath $candidate }
    } | Sort-Object LastWriteTime -Descending | Select-Object -First 1
}
$codexCommand = if ($desktopCli) { $desktopCli.FullName } else {
    $availableCli = Get-Command codex -ErrorAction SilentlyContinue
    if ($availableCli) { $availableCli.Source }
}
if (-not $codexCommand) { throw 'Codex CLI with plugin support is required. Install it, then run this script again.' }
& $codexCommand plugin marketplace add $root
if ($LASTEXITCODE -ne 0) { throw 'Codex marketplace registration failed.' }
& $codexCommand plugin add 'solidworks-mcp-sp05@solidworks-mcp-local'
if ($LASTEXITCODE -ne 0) { throw 'Codex plugin installation failed.' }
Write-Output 'SolidWorks MCP installed. Configuration was applied; restart Codex before invoking it.'
