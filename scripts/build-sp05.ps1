param([string]$SolidWorksInteropDir)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$dotnet = (Get-Command dotnet.exe -CommandType Application -ErrorAction Stop | Select-Object -First 1).Source
Push-Location -LiteralPath $root
try {
    $version = & $dotnet --version
    if ($LASTEXITCODE -ne 0 -or $version -ne '10.0.405') { throw 'Install .NET SDK 10.0.405 as pinned in global.json.' }
} finally { Pop-Location }
$SolidWorksInteropDir = & (Join-Path $PSScriptRoot 'find-solidworks.ps1') -SolidWorksInteropDir $SolidWorksInteropDir
Push-Location -LiteralPath $root
try {
    & python (Join-Path $root 'scripts\check-plugin-contract.py')
    if ($LASTEXITCODE -ne 0) { throw 'Capability contract synchronization failed.' }
    & (Join-Path $root 'scripts\build.ps1') -SolidWorksInteropDir $SolidWorksInteropDir
    if ($LASTEXITCODE -ne 0) { throw "Native build failed with exit code $LASTEXITCODE." }
    & python (Join-Path $root 'scripts\check-plugin-contract.py') --runtime
    if ($LASTEXITCODE -ne 0) { throw 'Built plugin contract verification failed.' }
} finally { Pop-Location }
