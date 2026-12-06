param(
    [Parameter(Mandatory = $true)][string]$Zip,
    [Parameter(Mandatory = $true)][string]$TestkitRoot,
    [string]$Fixture = 'pr740/annotation-smoke.enbx',
    [string]$Checklist = 'pr740/CHECKLIST.md',
    [string]$Report = 'pr740/REPORT-TEMPLATE.md'
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem

$zipPath = (Resolve-Path -LiteralPath $Zip).Path
$root = (Resolve-Path -LiteralPath $TestkitRoot).Path

$entries = @(
    @{ Source = Join-Path $root 'package/README.md'; Entry = 'TESTING/README.md' },
    @{ Source = Join-Path $root $Checklist; Entry = 'TESTING/CHECKLIST.md' },
    @{ Source = Join-Path $root $Report; Entry = 'TESTING/REPORT-TEMPLATE.md' },
    @{ Source = Join-Path $root 'collect-diagnostics.ps1'; Entry = 'TESTING/collect-diagnostics.ps1' },
    @{ Source = Join-Path $root $Fixture; Entry = 'TESTING/annotation-smoke.enbx' },
    @{ Source = Join-Path $root 'package/LICENSE-NOTICE.md'; Entry = 'TESTING/LICENSE-NOTICE.md' },
    @{ Source = Join-Path $root 'package/launcher.cmd'; Entry = '启动 ICC-CE.cmd' }
)

foreach ($item in $entries) {
    if (-not (Test-Path -LiteralPath $item.Source)) {
        throw "Missing testkit source: $($item.Source)"
    }
}

$archive = [System.IO.Compression.ZipFile]::Open($zipPath, 'Update')
try {
    foreach ($item in $entries) {
        $existing = $archive.GetEntry($item.Entry)
        if ($existing) { $existing.Delete() }
        [System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile(
            $archive, $item.Source, $item.Entry,
            [System.IO.Compression.CompressionLevel]::Optimal) | Out-Null
        Write-Host "Added $($item.Entry)"
    }
} finally {
    $archive.Dispose()
}

$hash = (Get-FileHash -Algorithm SHA256 -LiteralPath $zipPath).Hash.ToLowerInvariant()
$zipName = [System.IO.Path]::GetFileName($zipPath)
$sumPath = Join-Path (Split-Path -Parent $zipPath) 'SHA256SUMS.txt'
"$hash *$zipName" | Set-Content -LiteralPath $sumPath -Encoding ascii
Write-Host "SHA256=$hash"
Write-Host "SUMS=$sumPath"
exit 0
