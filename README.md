# DCS F-10 / VR Hangar Mod Pack

Removes the DCS World VR main-menu hangar scene (`Scripts/DemoScenes/sceneVR.lua`)
and replaces it with an empty black scene. Result: pressing **F10** (map)
mid-flight no longer loads the hangar + aircraft model — faster map switches,
less VRAM/RAM used, quicker loading.

Source mod: ["FIX VR no hangar, save VRAM"](https://www.digitalcombatsimulator.com/en/files/3319867/)
(freeware — free version, unlimited distribution)

## Files

| File | What it is |
|------|------------|
| `VR_Hangar_VRAM_fix.zip` | The original mod download (the actual game files) |
| `dcs-vr-hangar-fix/sceneVR.lua` | The mod's replacement scene file (payload) |
| `dcs-vr-hangar-fix/dcs-hangar-fix.ps1` | Watchdog: detects when a DCS update overwrote the mod, and re-applies it on command |

## Install — option A (simple, one time)

1. Close DCS.
2. Find your DCS install folder, e.g.:
   - Standalone OpenBeta: `C:\Program Files\Eagle Dynamics\DCS World OpenBeta\`
   - Standalone Stable: `C:\Program Files\Eagle Dynamics\DCS World\`
3. **Back up the original** — copy `Scripts\DemoScenes\sceneVR.lua` to
   `sceneVR.lua.backup` in the same folder. (Keep it; you'll want it to revert.)
4. Extract `VR_Hangar_VRAM_fix.zip` and copy its
   `VR Hangar VRAM fix\Scripts\DemoScenes\sceneVR.lua` over your install's
   `Scripts\DemoScenes\sceneVR.lua`. Windows may ask for admin permission —
   click Continue/Yes.
5. Launch DCS. The main-menu hangar is now an empty black scene; F10 is snappier.

## Install — option B (use the watchdog script)

Put the `dcs-vr-hangar-fix` folder anywhere on your PC.

If your DCS is **not** at the default OpenBeta path, edit the `$Target` line at
the top of `dcs-hangar-fix.ps1` to point at your `sceneVR.lua` (or pass
`-Target <path>` when running).

From PowerShell:

```powershell
# Check whether the mod is still active
powershell -NoProfile -ExecutionPolicy Bypass -File dcs-hangar-fix.ps1

# Re-apply the mod (e.g. after a DCS update overwrote it)
powershell -NoProfile -ExecutionPolicy Bypass -File dcs-hangar-fix.ps1 -Restore
```

`-Restore` writes into Program Files, so Windows shows one UAC prompt — click Yes.

Exit codes: `0` = mod active / restored, `2` = overwritten or missing, `1` = failure.

## Why the watchdog exists

DCS updates and repairs can silently restore the original `sceneVR.lua`,
bringing the hangar back. The script hash-compares your live file against the
mod payload and reports `MOD_ACTIVE` or `OVERWRITTEN`. Re-running with
`-Restore` puts the mod back in seconds.

## Revert

Copy your `sceneVR.lua.backup` (from step 3 of option A) back over
`Scripts\DemoScenes\sceneVR.lua` in your DCS install.
