local _, ns = ...
local L = ns.L
local N = ns.NPCS
local Accept, TurnIn, Do = ns.Accept, ns.TurnIn, ns.Do

-- ===================================================================
-- Weekly PvE quest "In Demand" (level 60): Pix Xizzix, Booty Bay, offers ONE
-- of these four quests each week (no fixed rotation). The steps of a quest
-- stay skipped until it is taken; the first step sends the player to Pix.
-- weekly = true: the checks made by hand are cleared at the weekly reset
-- (Core\Progress.lua), the quest flags are cleared by the server.
-- objIndex follows the order of the items on the Wowhead quest pages.
-- Sources: Wowhead (quests 96075, 96076, 96087, 96088). To verify in game.
-- ===================================================================

N.wk_pix        = { id = 227853, name = "Pix Xizzix", map = 1434, x = 28.5, y = 75.8, forever = true }
N.wk_gandling   = { id = 1853, name = "Darkmaster Gandling", enemy = true, boss = true }
N.wk_baron      = { id = 10440, name = "Baron Rivendare", enemy = true, boss = true }
N.wk_dathrohan  = { id = 10812, name = "Grand Crusader Dathrohan", enemy = true, boss = true }
N.wk_balnazzar  = { id = 10813, name = "Balnazzar", enemy = true, boss = true }
N.wk_eranikus   = { id = 5709, name = "Shade of Eranikus", enemy = true, boss = true }
N.wk_varrox     = { id = 247234, name = "Varrox Bleakhoof", enemy = true, boss = true }
N.wk_nanaya     = { id = 261809, name = "Nanaya", enemy = true, boss = true }
N.wk_drakkisath = { id = 10363, name = "General Drakkisath", enemy = true, boss = true }
N.wk_wyrmthalak = { id = 9568, name = "Overlord Wyrmthalak", enemy = true, boss = true }
N.wk_thaurissan = { id = 9019, name = "Emperor Dagran Thaurissan", enemy = true, boss = true }
N.wk_alzzin     = { id = 11492, name = "Alzzin the Wildshaper", enemy = true, boss = true }
N.wk_gordok     = { id = 11501, name = "King Gordok", enemy = true, boss = true }
N.wk_tortheldrin = { id = 11486, name = "Prince Tortheldrin", enemy = true, boss = true }

-- dungeon entrances
local SCHOLO    = { 1422, 69.7, 73.2 }
local STRAT     = { 1423, 26.6, 10.5 }
local SUNKEN    = { 1435, 69.9, 53.5 }
local BLACKMAW  = { 1447, 38.6, 33.2 }
local SHAPER    = { 1449, 48.1, 6.1 }
local BRM       = { 1427, 34.8, 85.3 }
local DM_EAST   = { 1444, 59.2, 45.1 }
local DM_NORTH  = { 1444, 62.5, 24.9 }
local DM_WEST   = { 1444, 60.3, 30.2 }

ns:RegisterDungeon("WEEKLYPVE", function()
    local QUESTS = {
        { 96087, "In Demand - Plague Records", {
            { L("Scholomance : Headmaster's Records (sombre maître Gandling)", "Scholomance: Headmaster's Records (Darkmaster Gandling)"),
              SCHOLO, { "wk_gandling" } },
            { L("Stratholme, côté mort-vivant : Grain Shipment Records (baron Vaillefendre)", "Stratholme, undead side: Grain Shipment Records (Baron Rivendare)"),
              STRAT, { "wk_baron" } },
            { L("Stratholme, côté vivant : Dathrohan's Correspondence (grand croisé Dathrohan / Balnazzar)", "Stratholme, live side: Dathrohan's Correspondence (Grand Crusader Dathrohan / Balnazzar)"),
              STRAT, { "wk_dathrohan", "wk_balnazzar" } },
        } },
        { 96088, "In Demand - Titan Relics", {
            { L("Temple englouti : Ysera's Tear (ombre d'Eranikus)", "Sunken Temple: Ysera's Tear (Shade of Eranikus)"),
              SUNKEN, { "wk_eranikus" } },
            { L("Blackmaw Hold : Mark of Xavius (Varrox Bleakhoof)", "Blackmaw Hold: Mark of Xavius (Varrox Bleakhoof)"),
              BLACKMAW, { "wk_varrox" } },
            { L("Shaper's Terrace : Freya's Sigil (Nanaya)", "Shaper's Terrace: Freya's Sigil (Nanaya)"),
              SHAPER, { "wk_nanaya" } },
        } },
        { 96075, "In Demand - Blackrock Legal Records", {
            { L("Pic Rochenoire supérieur : Nefarian's Remit (général Drakkisath)", "Upper Blackrock Spire: Nefarian's Remit (General Drakkisath)"),
              BRM, { "wk_drakkisath" } },
            { L("Pic Rochenoire inférieur : Overseer's License (seigneur Wyrmthalak)", "Lower Blackrock Spire: Overseer's License (Overlord Wyrmthalak)"),
              BRM, { "wk_wyrmthalak" } },
            { L("Profondeurs de Rochenoire : Bronzebeard Wedding Contract (empereur Thaurissan)", "Blackrock Depths: Bronzebeard Wedding Contract (Emperor Thaurissan)"),
              BRM, { "wk_thaurissan" } },
        } },
        { 96076, "In Demand - Ancient Elven Curiosities", {
            { L("Hache-Tripes Est : Felvine Seed (Alzzin le Modeleur)", "Dire Maul East: Felvine Seed (Alzzin the Wildshaper)"),
              DM_EAST, { "wk_alzzin" } },
            { L("Hache-Tripes Nord : Earthstone Diamond Pinky Ring (roi Gordok)", "Dire Maul North: Earthstone Diamond Pinky Ring (King Gordok)"),
              DM_NORTH, { "wk_gordok" } },
            { L("Hache-Tripes Ouest : Ancient Memento (prince Tortheldrin)", "Dire Maul West: Ancient Memento (Prince Tortheldrin)"),
              DM_WEST, { "wk_tortheldrin" } },
        } },
    }

    local steps, titles, all = {}, {}, {}
    ns.QUEST_LEVELS = ns.QUEST_LEVELS or {}
    for _, q in ipairs(QUESTS) do all[#all + 1] = q[1] end
    -- done while one of the four is in the log, to do again once it is turned in
    steps[1] = Do(0, L("Baie-du-Butin : prendre la quête « In Demand » de la semaine auprès de Pix Xizzix",
        "Booty Bay: take this week's \"In Demand\" quest from Pix Xizzix"),
        { title = L("Quête de la semaine", "Quest of the week"), doneBy = all, targets = { "wk_pix" },
          map = N.wk_pix.map, x = N.wk_pix.x, y = N.wk_pix.y })
    for _, q in ipairs(QUESTS) do
        local id = q[1]
        titles[id] = q[2]
        ns.REPEATABLE[id] = true
        ns.QUEST_LEVELS[id] = ns.QUEST_LEVELS[id] or { 60, 60 }
        steps[#steps + 1] = Accept(id, "wk_pix", { optional = true })
        for i, o in ipairs(q[3]) do
            steps[#steps + 1] = Do(id, o[1], { optional = true, objIndex = i, targets = o[3],
                map = o[2][1], x = o[2][2], y = o[2][3] })
        end
        steps[#steps + 1] = TurnIn(id, "wk_pix", { optional = true })
    end

    return {
        name = L("PvE : quête de la semaine", "PvE: weekly quest"),
        levels = "60",
        overworld = true,
        new = true,
        weekly = true,
        repeatable = true,
        icon = "Interface\\Icons\\INV_Misc_Coin_02",
        entrance = { map = N.wk_pix.map, x = N.wk_pix.x, y = N.wk_pix.y },
        titles = titles,
        steps = steps,
    }
end)
