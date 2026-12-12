<#
DCS VR Hangar mod watchdog (installed 2026-12-11)
Mod: "FIX VR no hangar, save VRAM" -> replaces Scripts/DemoScenes/sceneVR.lua
     with an empty-scene version so F10 map doesn't load the hangar.

Usage:
  powershell -NoProfile -ExecutionPolicy Bypass -File dcs-hangar-fix.ps1           # check only
  powershell -NoProfile -ExecutionPolicy Bypass -File dcs-hangar-fix.ps1 -Restore  # check + re-apply if overwritten

Exit codes: 0 = mod active / restored, 2 = overwritten or missing (needs restore), 1 = other failure
Restore writes into Program Files -> needs admin; the script self-elevates (one UAC prompt)
only if a direct write is denied.
#>
param(
    [switch]$Restore,
    [switch]$ElevatedRun,
    [string]$Target = 'C:\Program Files\Eagle Dynamics\DCS World OpenBeta\Scripts\DemoScenes\sceneVR.lua'
)

$ErrorActionPreference = 'Stop'
$ModDir     = Split-Path -Parent $PSCommandPath
$ModFile    = Join-Path $ModDir 'sceneVR.lua'
$ResultFile = Join-Path $ModDir 'last-restore-result.txt'

function Get-Sha([string]$p) { (Get-FileHash -LiteralPath $p -Algorithm SHA256).Hash.ToLower() }

if (-not (Test-Path -LiteralPath $ModFile)) {
    Write-Output "FAIL mod file missing: $ModFile"
    exit 1
}
$modHash = Get-Sha $ModFile

# ---- elevated instance: do the copy, report via result file ----
if ($ElevatedRun) {
    try {
        Copy-Item -LiteralPath $ModFile -Destination $Target -Force
        $h = Get-Sha $Target
        if ($h -eq $modHash) {
            "OK restored sha256=$h at $(Get-Date -Format o)" | Set-Content -LiteralPath $ResultFile -Encoding utf8
        } else {
            "FAIL hash mismatch after copy: $h" | Set-Content -LiteralPath $ResultFile -Encoding utf8
            exit 1
        }
    } catch {
        "FAIL $_" | Set-Content -LiteralPath $ResultFile -Encoding utf8
        exit 1
    }
    exit 0
}

# ---- normal instance ----
if (-not (Test-Path -LiteralPath $Target)) {
    Write-Output "MISSING target not found: $Target (check DCS install path / -Target override)"
    exit 2
}

$curHash = Get-Sha $Target
if ($curHash -eq $modHash) {
    Write-Output "MOD_ACTIVE sceneVR.lua is the hangar-fix version (sha256=$curHash)"
    exit 0
}

Write-Output "OVERWRITTEN sceneVR.lua differs from the mod (sha256=$curHash) - a game update likely restored the original hangar"

if (-not $Restore) {
    Write-Output "Re-run with -Restore to re-apply the mod"
    exit 2
}

# direct copy first (works if the target is user-writable)
try {
    Copy-Item -LiteralPath $ModFile -Destination $Target -Force
    $h = Get-Sha $Target
    if ($h -eq $modHash) { Write-Output "RESTORED sha256=$h"; exit 0 }
    Write-Output "FAIL hash mismatch after copy"; exit 1
} catch {
    Write-Output "ELEVATING target write needs admin - relaunching elevated; approve the UAC prompt on the PC"
    if (Test-Path -LiteralPath $ResultFile) { Remove-Item -LiteralPath $ResultFile -Force }
    try {
        Start-Process powershell -Verb RunAs -Wait -ArgumentList @(
            '-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', "`"$PSCommandPath`"", '-Restore', '-ElevatedRun'
        )
    } catch {
        Write-Output "FAIL elevation declined or blocked: $_"
        exit 1
    }
    if (Test-Path -LiteralPath $ResultFile) {
        $res = (Get-Content -LiteralPath $ResultFile -Raw).Trim()
        Write-Output "ELEVATED_RESULT: $res"
        if ($res -like 'OK*') { exit 0 } else { exit 1 }
    } else {
        Write-Output "FAIL no result from elevated process"
        exit 1
    }
}
