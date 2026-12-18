local _, ns = ...
local L = ns.L
local N = ns.NPCS
local A, T, D = ns.Accept, ns.TurnIn, ns.Do

-- ===================================================================
-- Raid: Onyxia's Lair (40 players). Attunement: ATT_ONY.
-- Head of Onyxia (Alliance / Horde) and Quel'Serrar (the chain starts in
-- Dire Maul West: 7507 -> 7508 -> 7509).
-- NPCs: Guides\Attunements\3_OnyxiasLair.lua and DireMaulWest (loaded before).
-- ===================================================================
N.ony_onyxia = { id = 10184, name = "Onyxia", enemy = true, boss = true }

local function AL(t) t = t or {}; t.faction = "Alliance"; return t end
local function HO(t) t = t or {}; t.faction = "Horde"; return t end

ns:RegisterDungeon("RAID_ONY", function() return {
    name = L("Repaire d'Onyxia", "Onyxia's Lair"),
    levels = "60",
    raid = true, raidSize = 40, order = 3,
    icon = "Interface\\Icons\\INV_Misc_Head_Dragon_01",
    art = 131863, artCoord = { 0.02, 0.98, 0.24, 0.82 }, -- Onyxia loading screen
    entrance = { map = 1445, x = 52.6, y = 76.8 }, -- Wyrmbog, Dustwallow Marsh
    titles = {
        [7495] = L("Victoire pour l'Alliance", "Victory for the Alliance"),
        [7490] = L("Victoire pour la Horde", "Victory for the Horde"),
        [7509] = L("Forger Quel'Serrar", "The Forging of Quel'Serrar"),
    },
    steps = {
        A(7495, nil, AL({ item = 18423, inside = true, text = L("Tête d'Onyxia (butin d'Onyxia) : l'utiliser pour obtenir la quête",
            "Head of Onyxia (drops from Onyxia): use it to get the quest"), targets = { "ony_onyxia" } })),
        T(7495, "att_bolvar", AL()),
        A(7490, nil, HO({ item = 18422, inside = true, text = L("Tête d'Onyxia (butin d'Onyxia) : l'utiliser pour obtenir la quête",
            "Head of Onyxia (drops from Onyxia): use it to get the quest"), targets = { "ony_onyxia" } })),
        T(7490, "att_thrall", HO()),
        -- Quel'Serrar: only once the Dire Maul part is done
        A(7509, "n14368", { onlyIfStarted = true }),
        D(7509, L("Faire souffler Onyxia sur la Lame ancienne non cuite, puis la planter dans son cadavre (25 min après le souffle)",
                  "Have Onyxia breathe on the Unfired Ancient Blade, then drive it into her corpse (25 min after the breath)"),
            { onlyIfStarted = true, targets = { "ony_onyxia" } }),
        T(7509, "n14368", { onlyIfStarted = true }),
    },
} end)
