# 发布候选验证钩子（verify phase）：只读检查，不修改任何文件。
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing

$root = Split-Path -Parent $PSScriptRoot
$candidatesRoot = Join-Path $root 'dist\workshop-candidates'
$candidates = Get-ChildItem -LiteralPath $candidatesRoot -Directory -ErrorAction Stop
if (-not $candidates) { throw "没有候选目录：$candidatesRoot" }

foreach ($c in $candidates) {
    $metaPath = Join-Path $c.FullName 'metadata.xml'
    if (-not (Test-Path -LiteralPath $metaPath)) { throw "$($c.Name): 缺 metadata.xml" }
    [xml]$m = Get-Content -Raw -LiteralPath $metaPath
    foreach ($field in 'name', 'directory', 'version', 'description') {
        if ([string]::IsNullOrWhiteSpace([string]$m.metadata.$field)) {
            throw "$($c.Name): metadata 缺字段 $field"
        }
    }

    $pngPath = Join-Path $c.FullName 'preview.png'
    if (-not (Test-Path -LiteralPath $pngPath)) { throw "$($c.Name): 缺 preview.png" }
    $img = [System.Drawing.Image]::FromFile($pngPath)
    try {
        if ($img.Width -lt 512 -or $img.Height -lt 288) {
            throw "$($c.Name): 预览图尺寸过小 $($img.Width)x$($img.Height)"
        }
    } finally { $img.Dispose() }

    $luaPath = Join-Path $c.FullName 'main.lua'
    if (-not (Test-Path -LiteralPath $luaPath)) { throw "$($c.Name): 缺 main.lua" }
    if (-not (Select-String -LiteralPath $luaPath -Pattern 'RegisterMod' -Quiet)) {
        throw "$($c.Name): main.lua 里没有 RegisterMod"
    }

    Write-Host "候选验证通过：$($c.Name)"
}
Write-Output 'CANDIDATES-VERIFY=OK'
exit 0
