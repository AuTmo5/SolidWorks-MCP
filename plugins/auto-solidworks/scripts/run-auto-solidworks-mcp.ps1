#requires -Version 7.6
# Launch this script in the same desktop session as SOLIDWORKS. No automatic CAD startup.
$ErrorActionPreference = 'Stop'
$pluginRoot = Split-Path -Parent $PSScriptRoot
$executor = Join-Path $pluginRoot 'runtime\executor'
$server = Join-Path $pluginRoot 'runtime\mcp\AutoSolidWorks.ModelingMcp.dll'
if ([Environment]::Version.Major -lt 10 -or -not [Environment]::Is64BitProcess) { throw 'Requires x64 pwsh with .NET 10 or later.' }
$stateRoot = Join-Path $env:LOCALAPPDATA 'SolidWorks-MCP\sp05'
$offline = $env:SW_PERSONAL_OFFLINE_TEST -eq '1'
if ($offline) { $stateRoot = Join-Path $env:AUTO_SOLIDWORKS_ARTIFACT_DIRECTORY 'offline-state' }
$env:CAD_EXECUTOR_RECEIPTS_DIR = Join-Path $stateRoot 'executor-receipts'
$env:CAD_EXECUTOR_LOG_DIR = Join-Path $stateRoot 'logs'
if (-not $env:AUTO_SOLIDWORKS_ARTIFACT_DIRECTORY) { $env:AUTO_SOLIDWORKS_ARTIFACT_DIRECTORY = Join-Path $stateRoot 'artifacts' }
$env:TEMP = Join-Path $stateRoot 'temp'
$env:TMP = $env:TEMP
$null = New-Item -ItemType Directory -Path $env:CAD_EXECUTOR_RECEIPTS_DIR,$env:CAD_EXECUTOR_LOG_DIR,$env:AUTO_SOLIDWORKS_ARTIFACT_DIRECTORY,$env:TEMP -Force
$env:SW_PERSONAL_DESKTOP_BRIDGE = '1'
$env:CAD_SOLIDWORKS_PIPE = 'sw-sp05-' + [Guid]::NewGuid().ToString('N')
foreach ($name in @('SolidWorks.Interop.sldworks','SolidWorks.Interop.swconst','CadModeling.Ir','CadModeling.Core','CadModeling.Executor.SolidWorks')) {
    $null = [Reflection.Assembly]::LoadFrom((Join-Path $executor ($name + '.dll')))
}
# One non-activating STA endpoint per client. The lease is shared by all clients.
$stop = [Threading.CancellationTokenSource]::new()
$bridge = if (-not $offline) { [SolidWorksDesktopBridge]::ServeAsync($env:CAD_SOLIDWORKS_PIPE,$stop.Token) }
try {
    if (-not $offline -and $bridge.IsCompleted) { $bridge.GetAwaiter().GetResult() | Out-Null; throw 'Desktop bridge terminated early.' }
    # Host stdio on this same desktop; do not cross login sessions or open network ports.
    $mcp = [Reflection.Assembly]::LoadFrom($server)
    $rc = $mcp.EntryPoint.Invoke($null, (,([string[]]@())))
    if ($null -eq $rc) { $rc = 0 }
} finally {
    $stop.Cancel()
    if ($bridge) { $bridge.GetAwaiter().GetResult() | Out-Null }
    $stop.Dispose()
}
exit $rc
