-- =============================================================================
-- Soul Manipulator — modinfo.lua
-- Author: Ashen Chathuranga
-- =============================================================================

name                  = "Soul Manipulator"
author                = "Ashen Chathuranga"
version               = "1.0.0"
description           = [[Quality-of-life keybinds for Wortox.

[Z] — Soul Hop (Blink) at your current position for instant i-frames.
[X] — Release a soul from your inventory for instant AoE healing.

Client-side only. No server installation required.]]

-- DST compatibility flags
api_version           = 10
dst_compatible        = true
client_only_mod       = true
all_clients_require_mod = false

-- Standalone DS compatibility flags (not supported)
dont_starve_compatible      = false
reign_of_giants_compatible  = false
shipwrecked_compatible       = false
hamlet_compatible            = false

-- Icon (place modicon.tex / modicon.xml in the mod folder)
icon_atlas = "modicon.xml"
icon       = "modicon.tex"
