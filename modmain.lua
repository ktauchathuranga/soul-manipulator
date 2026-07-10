-- =============================================================================
-- Soul Manipulator — modmain.lua
-- Author : Ashen Chathuranga
-- Version: 1.0.0
--
-- Keybinds:
--   [Z] — Soul Hop (Blink) in-place for instant i-frames (consumes 1 soul)
--   [X] — Release a soul from inventory for instant AoE healing
--
-- This is a CLIENT-SIDE only mod. Actions are sent via RPC to the server
-- which validates and executes them normally.
-- =============================================================================

-- Set up the mod environment metatable so we can access GLOBAL variables
-- (like ThePlayer, TheInput, ACTIONS, etc.) directly without the G. prefix.
-- This is the standard pattern used by working DST mods.
GLOBAL.setmetatable(env, {
    __index = function(_, k)
        return GLOBAL.rawget(GLOBAL, k)
    end
})

-- ─── Dedicated-server guard ──────────────────────────────────────────────────
-- On a dedicated server there is no local player, no input system, and no
-- front-end — bail out immediately.
if TheNet:IsDedicated() then
    return
end

-- ─── Key bindings ────────────────────────────────────────────────────────────
local KEY_BLINK   = KEY_Z   -- Soul Hop (Blink) in-place
local KEY_RELEASE = KEY_X   -- Release soul for AoE heal

-- ─── Action: Soul Hop (Blink) in-place ───────────────────────────────────────
--
-- This uses the proven approach from working Workshop mods:
--
-- 1. Create a BufferedAction with ACTIONS.BLINK targeting the player's own
--    position (invobject = nil — the server figures out the soul to consume).
-- 2. Attach a preview_cb that sends the actual RPC.RightClick to the server.
-- 3. If the playercontroller has a locomotor (normal play), use DoAction().
--    Otherwise (e.g., on a boat with no locomotor), call preview_cb() directly.
--
-- The RPC.RightClick with ACTIONS.BLINK.code tells the server:
--   "I want to blink-hop to (x, z)" — the server validates soul count,
--   range, and executes the hop with proper i-frames.
--
TheInput:AddKeyDownHandler(KEY_BLINK, function()
    local player = ThePlayer

    -- Guard: player must exist, be Wortox, be alive, and HUD must not have
    -- input focus (i.e., chat box / console not open).
    if player
        and player.HUD
        and not player.HUD:HasInputFocus()
        and player.prefab == "wortox"
        and not player:HasTag("playerghost")
    then
        -- Get current world position for the "hop in place".
        local x, _, z = player.Transform:GetWorldPosition()

        -- Build a BufferedAction for BLINK at our own position.
        -- invobject is nil — the server resolves which soul to consume.
        local action = BufferedAction(player, nil, ACTIONS.BLINK, nil, Vector3(x, 0, z))

        if action then
            -- The preview_cb is the actual network call that reaches the server.
            -- RPC.RightClick with ACTIONS.BLINK.code + (x, z) coordinates is
            -- how the vanilla game sends blink requests.
            action.preview_cb = function()
                SendRPCToServer(RPC.RightClick, ACTIONS.BLINK.code, x, z)
            end

            -- Route through playercontroller if locomotor is available
            -- (standard play). Falls back to direct RPC otherwise.
            if player.components.playercontroller
                and player.components.playercontroller.locomotor
            then
                player.components.playercontroller:DoAction(action)
            else
                action.preview_cb()
            end
        end
    end
end)

-- ─── Action: Release Soul (AoE Healing) ──────────────────────────────────────
--
-- In DST, there is NO separate "RELEASESOUL" action. Releasing a soul for
-- healing is simply the DROP action performed on a wortox_soul item.
--
-- When a wortox_soul is dropped, the prefab's "ondropped" event fires,
-- which calls wortox_soul_common.DoHeal() — the AoE heal for nearby players.
--
-- The correct RPC is: SendRPCToServer(RPC.DropItemFromInvTile, soul_item)
-- This is the exact same RPC the game's PlayerController uses internally
-- in PlayerController:RemoteDropItemFromInvTile().
--
TheInput:AddKeyDownHandler(KEY_RELEASE, function()
    local player = ThePlayer

    if player
        and player.HUD
        and not player.HUD:HasInputFocus()
        and player.prefab == "wortox"
        and not player:HasTag("playerghost")
    then
        -- Find a soul in the player's inventory.
        local inv = player.replica.inventory
        if inv == nil then return end

        local soul = nil

        -- Check regular inventory slots for a wortox_soul.
        for _slot, item in pairs(inv:GetItems()) do
            if item ~= nil and item.prefab == "wortox_soul" then
                soul = item
                break
            end
        end

        -- Also check the active/cursor item (soul held in hand).
        if soul == nil then
            local active = inv:GetActiveItem()
            if active ~= nil and active.prefab == "wortox_soul" then
                soul = active
            end
        end

        if soul == nil then return end

        -- Drop the soul from inventory. The server-side wortox_soul prefab
        -- listens for "ondropped" and triggers the AoE heal automatically.
        SendRPCToServer(RPC.DropItemFromInvTile, soul)
    end
end)
