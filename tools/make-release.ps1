param([string]$Version = 'v1.0', [string]$Workspace = (Join-Path $HOME 'Desktop\workspace'))
$ErrorActionPreference = 'Stop'
$lf  = Split-Path -Parent $PSScriptRoot
$pub = Join-Path $Workspace "LARPSTOOP\releases\$Version"
$tpl = Join-Path $Workspace "packages\upstream-v1.2.5-rc.1"
$exe = Join-Path $lf 'target\release\larp.exe'
if (-not (Test-Path $exe)) { throw 'larp.exe not built yet — cargo build --release -p larp first' }
New-Item -ItemType Directory -Force $pub | Out-Null
$stage = Join-Path $env:TEMP "larpstoop-rel"
Remove-Item $stage -Recurse -Force -ErrorAction SilentlyContinue

$upstreamExeHash = 'E2E9F8CC5E0C3CBB48B32E68B7B78756CBDE495DEAFBCB213F80B50961AE5BB1'
$buildTxt = @"
LARPSTOOP $Version - a fork of LarpCity v1.2.4 (GPL-3.0-or-later)
base: LarpCity v1.2.4 (latest stable) plus upstream's v1.2.5-rc.1 stability reverts
(exact commit: cb5d7f63daea6511946979887c7ffceb70fa6669)
deltas: build profile only - fat LTO, codegen-units=1, target-cpu=native (Zen 3),
        local-path remap, fork identity strings. No logic changes.
official upstream builds: github.com/larpcity/larp/releases
"@

$readmeTxt = @"
LARPSTOOP $Version - performance fork of LarpCity v1.2.4
=========================================================
WHAT IT IS
  Same translation layer as LarpCity v1.2.4 (plus upstream's rc1 stability
  reverts), rebuilt with a tuned profile (fat LTO, single codegen unit,
  Zen-3-native codegen) and fork identity. No logic changes in this release.

LAUNCH
  series-s.cmd  (Xbox Series S profile)  or  series-x.cmd (Series X)
  First launch may rebuild part of the shader pipeline cache: slower
  start once, then normal. The window caption and the first line of
  logs\play.log always name the exact build.

CREDITS / LICENSE
  Upstream: github.com/larpcity/larp (VIctory -> CNF larp -> LarpCity)
  License: GPL-3.0-or-later, untouched. Source is published with binaries.
"@

function Make-Package($tplZip, $outZip) {
    $dir = Join-Path $stage ([IO.Path]::GetFileNameWithoutExtension($tplZip))
    Expand-Archive $tplZip $dir -Force
    Copy-Item $exe (Join-Path $dir 'Larp\bin\larp.exe') -Force
    Set-Content (Join-Path $dir 'Larp\BUILD.txt') $buildTxt -Encoding ascii
    Set-Content (Join-Path $dir 'Larp\README.txt') $readmeTxt -Encoding ascii
    # Zip everything at the template root (Larp\ folder + any root-level files) —
    # UPDATE carries INSTALL-UPDATE.txt, FULL may not: keep whatever upstream ships.
    $items = Get-ChildItem $dir | ForEach-Object { $_.FullName }
    Compress-Archive -Path $items -DestinationPath $outZip -Force
    Remove-Item $dir -Recurse -Force
}

Make-Package "$tpl\larp-v1.2.5-rc.1-windows-UPDATE.zip" "$pub\larp-$Version-windows-UPDATE.zip"
Make-Package "$tpl\larp-v1.2.5-rc.1-windows-FULL.zip"   "$pub\larp-$Version-windows-FULL.zip"

$hF = (Get-FileHash "$pub\larp-$Version-windows-FULL.zip" -Algorithm SHA256).Hash
$hU = (Get-FileHash "$pub\larp-$Version-windows-UPDATE.zip" -Algorithm SHA256).Hash
$hE = (Get-FileHash $exe -Algorithm SHA256).Hash
Set-Content "$pub\sha256.txt" "larp-$Version-windows-FULL.zip  $hF`nlarp-$Version-windows-UPDATE.zip  $hU`nlarp.exe  $hE" -Encoding ascii
Set-Content "$pub\BUILD.txt" ($buildTxt + "larp.exe SHA-256: $hE`nupstream rc1 larp.exe reference: $upstreamExeHash`n") -Encoding ascii

git -C $lf archive --format=zip -o "$pub\source-code.zip" HEAD
git -C $lf archive --format=tar.gz -o "$pub\source-code.tar.gz" HEAD

# MFG helper zip: instructions + reference ini only (external unlocker never shipped)
$mfgSrc = Join-Path $PSScriptRoot 'mfg-helper'
$mfgStage = Join-Path $env:TEMP 'larpstoop-mfg'
Remove-Item $mfgStage -Recurse -Force -ErrorAction SilentlyContinue
New-Item -ItemType Directory $mfgStage | Out-Null
Copy-Item "$mfgSrc\*" $mfgStage
Compress-Archive -Path (Get-ChildItem $mfgStage | ForEach-Object { $_.FullName }) -DestinationPath "$pub\mfg-unlocker-helper.zip" -Force
Remove-Item $mfgStage -Recurse -Force

Get-ChildItem $pub | Select-Object Name, @{n='MB';e={[math]::Round($_.Length / 1MB, 1)}} | Format-Table -AutoSize
Write-Host 'RELEASE DONE'
