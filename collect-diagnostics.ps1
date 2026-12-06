param(
    [int]$Days = 2,
    [switch]$IncludeConfigs
)

$ErrorActionPreference = 'Stop'
$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$root = $scriptDir
# 允许脚本放在 TESTING/ 子目录；以 bundle-info.json 所在目录为包根目录。
if (-not (Test-Path (Join-Path $root 'bundle-info.json'))) {
    $parent = Split-Path -Parent $scriptDir
    if (Test-Path (Join-Path $parent 'bundle-info.json')) { $root = $parent }
}
$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$out = Join-Path $root "diagnostics-$stamp"
$zip = "$out.zip"

New-Item -ItemType Directory -Path $out | Out-Null

function Copy-RecentFiles {
    param([string]$Source, [string]$Destination)
    if (-not (Test-Path $Source)) { return }
    $cutoff = (Get-Date).AddDays(-$Days)
    Get-ChildItem -LiteralPath $Source -Recurse -File -ErrorAction SilentlyContinue |
        Where-Object { $_.LastWriteTime -ge $cutoff } |
        ForEach-Object {
            $relative = $_.FullName.Substring($Source.Length).TrimStart('\', '/')
            $target = Join-Path $Destination $relative
            New-Item -ItemType Directory -Path (Split-Path -Parent $target) -Force | Out-Null
            Copy-Item -LiteralPath $_.FullName -Destination $target -Force
        }
}

# 基本信息
$info = [ordered]@{
    CollectedAt = (Get-Date).ToString('o')
    ComputerName = $env:COMPUTERNAME
    UserName = $env:USERNAME
    OS = (Get-CimInstance Win32_OperatingSystem | ForEach-Object { "$($_.Caption) $($_.Version) build $($_.BuildNumber)" })
    Is64BitOS = [Environment]::Is64BitOperatingSystem
    PowerShell = $PSVersionTable.PSVersion.ToString()
    BundleInfo = if (Test-Path (Join-Path $root 'bundle-info.json')) { Get-Content (Join-Path $root 'bundle-info.json') -Raw } else { $null }
}
$info | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath (Join-Path $out 'environment.json') -Encoding UTF8

# WebView2 版本
try {
    $webview = Get-ItemProperty 'HKLM:\SOFTWARE\WOW6432Node\Microsoft\EdgeUpdate\Clients\*' -ErrorAction Stop |
        Where-Object { $_.name -like '*WebView2*' } |
        Select-Object -First 1
    if ($webview) {
        "WebView2 Runtime: $($webview.pv)" | Set-Content -LiteralPath (Join-Path $out 'webview2.txt') -Encoding UTF8
    }
} catch { }

# 便携目录信息
if (Test-Path (Join-Path $root 'bundle-info.json')) {
    Copy-Item -LiteralPath (Join-Path $root 'bundle-info.json') -Destination $out -Force
}

# 日志（只收集最近的，避免包过大）
Copy-RecentFiles -Source (Join-Path $root 'Logs') -Destination (Join-Path $out 'Logs')
Copy-RecentFiles -Source (Join-Path $root 'PluginLogs') -Destination (Join-Path $out 'PluginLogs')
Copy-RecentFiles -Source (Join-Path $root 'Crashes') -Destination (Join-Path $out 'Crashes')

if ($IncludeConfigs) {
    Copy-RecentFiles -Source (Join-Path $root 'Configs') -Destination (Join-Path $out 'Configs')
    Copy-RecentFiles -Source (Join-Path $root 'PluginConfigs') -Destination (Join-Path $out 'PluginConfigs')
}

# 包内清单，便于确认测试的是哪个构建
Get-ChildItem -LiteralPath $root -File | Select-Object Name, Length, LastWriteTime |
    Format-Table -AutoSize | Out-String |
    Set-Content -LiteralPath (Join-Path $out 'package-files.txt') -Encoding UTF8

Compress-Archive -LiteralPath $out -DestinationPath $zip -Force
Remove-Item -LiteralPath $out -Recurse -Force

Write-Host ''
Write-Host "已生成: $zip" -ForegroundColor Green
Write-Host '提交前请先解压检查，日志可能包含本地文件路径、课件文件名等信息。' -ForegroundColor Yellow
if (-not $IncludeConfigs) {
    Write-Host '默认不包含 Configs/PluginConfigs，避免带上账号或本机配置。' -ForegroundColor Yellow
}
