param(
    [string]$OutputDirectory,
    [string]$SolidWorksInteropDir
)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$dotnet = (Get-Command dotnet.exe -CommandType Application -ErrorAction Stop | Select-Object -First 1).Source
Push-Location -LiteralPath $root
try {
    $version = & $dotnet --version
    if ($LASTEXITCODE -ne 0 -or $version -ne '10.0.405') { throw 'Install .NET SDK 10.0.405 as pinned in global.json.' }
} finally { Pop-Location }
$SolidWorksInteropDir = & (Join-Path $PSScriptRoot 'find-solidworks.ps1') -SolidWorksInteropDir $SolidWorksInteropDir
if ([string]::IsNullOrWhiteSpace($OutputDirectory)) {
    $OutputDirectory = Join-Path $root ('artifacts\offline-sp05-' + (Get-Date -Format 'yyyyMMdd-HHmmss'))
} else {
    if (-not [IO.Path]::IsPathRooted($OutputDirectory)) { $OutputDirectory = Join-Path $root $OutputDirectory }
    $OutputDirectory = [IO.Path]::GetFullPath($OutputDirectory)
    if (-not $OutputDirectory.StartsWith($root + [IO.Path]::DirectorySeparatorChar, [StringComparison]::OrdinalIgnoreCase)) {
        throw "Offline regression outputs must remain inside this checkout: $OutputDirectory"
    }
}
if (Test-Path -LiteralPath $OutputDirectory) { throw "Refusing to replace existing regression output: $OutputDirectory" }
Push-Location -LiteralPath $root
try {
    $names = @(
        'PhysicalThreadRegression', 'NativeLifetimeRegression', 'DesignFeatureRegression',
        'DesignExpressionRegression', 'DesignIntentRegression', 'EngineeringHardeningRegression',
        'SurfaceBoundaryRegression', 'OfflineBoundaryRegression', 'AssemblyMobilityRegression',
        'SemanticTopologyRegression', 'FillSupportRegression', 'BoundaryAdapterRegression',
        'TokenEconomyRegression', 'ModelInputRegression', 'InteropAdapterRegression'
    )
    foreach ($name in $names) {
        $project = Join-Path $root "tests\$name\$name.csproj"
        if (-not (Test-Path -LiteralPath $project -PathType Leaf)) { throw "Missing regression: $project" }
        [xml]$xml = Get-Content -LiteralPath $project -Raw -Encoding UTF8
        $framework = $xml.GetElementsByTagName('TargetFramework')[0].InnerText
        if (-not $framework.StartsWith('net10.0', [StringComparison]::Ordinal)) { throw "Unexpected framework $framework in $project" }
        & $dotnet restore $project --configfile (Join-Path $root '.nuget\NuGet.Config') -m:1 -nodeReuse:false "-p:SolidWorksInteropDir=$SolidWorksInteropDir"
        if ($LASTEXITCODE -ne 0) { throw ".NET regression restore failed: $name" }
        & $dotnet build $project --no-restore --configuration Release -m:1 -nodeReuse:false "-p:SolidWorksInteropDir=$SolidWorksInteropDir"
        if ($LASTEXITCODE -ne 0) { throw ".NET regression build failed: $name" }
    }
    & (Join-Path $root 'scripts\verify-local-integration-offline.ps1') -OutputDirectory $OutputDirectory -SolidWorksInteropDir $SolidWorksInteropDir -SkipBuild
    if ($LASTEXITCODE -ne 0) { throw "Offline regressions failed. Review $OutputDirectory." }
    Write-Output "PASS: 15 isolated regression suites plus public MCP schema/dry-run; no native CAD or SolidWorks COM calls. Logs: $OutputDirectory"
} finally { Pop-Location }
