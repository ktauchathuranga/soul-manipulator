# Soul Manipulator

**Quality-of-life keybinds for Wortox in Don't Starve Together.**

| Keybind | Action | Effect |
|---------|--------|--------|
| **Z** | Soul Hop (Blink) | Blink in-place for instant i-frames (consumes 1 soul) |
| **X** | Release Soul | Drop a soul from inventory for instant AoE healing |

> Client-side only. No server installation required.

---

## Project Structure

```
Soul Manipulator/
├── modinfo.lua           # Mod metadata (name, version, compatibility flags, icon)
├── modmain.lua           # Core mod logic (keybind handlers + RPC calls)
├── modicon.tex           # In-game mod list icon (Klei TEX format, 128×128)
├── modicon.xml           # Icon atlas definition
├── preview.png           # Steam Workshop thumbnail image
├── convert_icon.py       # Tool to convert PNG → TEX/XML
├── workshop_upload.vdf   # Steam Workshop upload configuration
└── README.md             # This file
```

---

## How It Works

### Soul Hop (`Z`)
1. Creates a `BufferedAction` with `ACTIONS.BLINK` targeting the player's own position.
2. Sends `RPC.RightClick` with `ACTIONS.BLINK.code` + coordinates to the server.
3. The server validates soul count, range, and executes the hop with i-frames.

### Release Soul (`X`)
1. Searches the player's inventory for a `wortox_soul` item.
2. Sends `RPC.DropItemFromInvTile` to drop it.
3. The server-side `wortox_soul` prefab fires `ondropped` → triggers `DoHeal()` for AoE healing.

> **Note:** There is no separate `RELEASESOUL` action in DST. Healing is triggered automatically when a `wortox_soul` is dropped.

---

## Deploying Changes

### 1. Copy mod files to DST

After editing, copy the mod to the game's mods directory:

```bash
cp modinfo.lua modmain.lua modicon.tex modicon.xml \
   ~/.local/share/Steam/steamapps/common/Don\'t\ Starve\ Together/mods/Soul\ Manipulator/
```

### 2. Update the icon (if changed)

If you modify `preview.png`, regenerate the TEX files:

```bash
python3 convert_icon.py preview.png
```

This produces `modicon.tex` + `modicon.xml`. Then copy them to the DST mods folder (step 1).

**Requirements:** Python 3 + Pillow (`pip install Pillow`)

### 3. Publish to Steam Workshop

```bash
~/steamcmd/steamcmd.sh +login YOUR_STEAM_USERNAME \
  +workshop_build_item "/home/ktauchathuranga/cloned/Soul Manipulator/workshop_upload.vdf" \
  +quit
```

- **Workshop ID:** `3761593579`
- **Workshop URL:** https://steamcommunity.com/sharedfiles/filedetails/?id=3761593579

> **Tip:** Update the `"changenote"` field in `workshop_upload.vdf` before each upload to document what changed.

---

## Configuration Reference

### `modinfo.lua`

| Field | Value | Purpose |
|-------|-------|---------|
| `api_version` | `10` | DST mod API version |
| `dst_compatible` | `true` | Marks as DST mod |
| `client_only_mod` | `true` | No server install needed |
| `all_clients_require_mod` | `false` | Other players don't need it |
| `icon_atlas` / `icon` | `modicon.xml` / `modicon.tex` | In-game icon |

### `workshop_upload.vdf`

| Field | Value | Purpose |
|-------|-------|---------|
| `appid` | `322330` | Don't Starve Together's Steam App ID |
| `contentfolder` | `...mods/Soul Manipulator` | Folder to upload |
| `previewfile` | `...preview.png` | Workshop thumbnail |
| `visibility` | `0` | 0 = Public, 1 = Friends, 2 = Hidden, 3 = Unlisted |
| `publishedfileid` | `3761593579` | Workshop item ID (do NOT change) |
| `changenote` | `...` | Update notes shown to subscribers |

---

## Troubleshooting

| Problem | Solution |
|---------|----------|
| Keybinds don't work | Make sure you're playing as **Wortox** — the mod checks `player.prefab == "wortox"` |
| Keys trigger while typing in chat | Should not happen — the mod checks `HUD:HasInputFocus()` |
| Icon is upside down / wrong color | Re-run `python3 convert_icon.py image.png` and redeploy |
| Workshop upload fails | Make sure Steam is running and SteamCMD can authenticate |
| "Public" visibility missing | Accept the [Steam Workshop Legal Agreement](https://steamcommunity.com/workshop/workshoplegalagreement) and ensure your account has spent ≥ $5 USD |

---

## Version History

| Version | Date | Changes |
|---------|------|---------|
| 1.0.0 | 2025-07-10 | Initial release — Z for blink, X for soul release |

---

## Author

**Ashen Chathuranga**

---

## License

This mod is free to use and modify. Attribution appreciated.
