local _, ns = ...
local L = ns.L
local N = ns.NPCS
local Accept, TurnIn, Do = ns.Accept, ns.TurnIn, ns.Do

-- ===================================================================
-- Tier 1 set (Season 1): each raid token opens a quest of Loren Ravenlock
-- (Mount Hyjal), which sends the player to a dungeon, then gives the piece.
-- Only the steps of the player's class are built.
-- A quest is skipped until its token is in the bags (startItems); the token
-- steps come last, so a quest that can be done always goes first.
-- Sources: Wowhead (quests, Loren's position), DungeonJournal 3.0.15
-- (quest IDs per class, tokens, pieces). Wowhead lists one quest for the
-- three classes of a token, the journal one per class: every known ID of
-- the slot counts (doneBy). To verify in game.
-- ===================================================================

N.t1_loren     = { id = 268044, name = "Loren Ravenlock", map = 2482, x = 68.6, y = 47.8, forever = true }
N.t1_rend      = { id = 10429, name = "Warchief Rend Blackhand", enemy = true, boss = true }
N.t1_drakki    = { id = 10363, name = "General Drakkisath", enemy = true, boss = true }
N.t1_balnazzar = { id = 10813, name = "Balnazzar", enemy = true, boss = true }
N.t1_baron     = { id = 10440, name = "Baron Rivendare", enemy = true, boss = true }
N.t1_matriarch = { id = 262127, name = "Direhorn Matriarch", enemy = true, boss = true }
N.t1_nanaya    = { id = 261809, name = "Nanaya", enemy = true, boss = true }
N.t1_immolthar = { id = 11496, name = "Immol'thar", enemy = true, boss = true }
N.t1_gordok    = { id = 11501, name = "King Gordok", enemy = true, boss = true }
N.t1_ras       = { id = 10508, name = "Ras Frostwhisper", enemy = true, boss = true }
N.t1_gandling  = { id = 1853, name = "Darkmaster Gandling", enemy = true, boss = true }
-- raid bosses that drop the tokens
N.t1_onyxia    = { id = 10184, name = "Onyxia", enemy = true, boss = true }
N.t1_kathris   = { id = 250077, name = "Kathris the Haunted", enemy = true, boss = true }
N.t1_wildking  = { id = 256409, name = "The Wild King", enemy = true, boss = true }
N.t1_ravus     = { id = 259905, name = "Ravus", enemy = true, boss = true }
N.t1_darlissa  = { id = 259906, name = "Darlissa", enemy = true, boss = true }
N.t1_sonya     = { id = 278397, name = "Sonya Darkhallow", enemy = true, boss = true }
N.t1_tracker   = { id = 250074, name = "Tracker Stillwind", enemy = true, boss = true }

-- token group of each class: 1 Warden, 2 Sentinel, 3 Harbinger
local GROUP = { HUNTER = 1, MAGE = 1, DRUID = 1, PALADIN = 2, ROGUE = 2, PRIEST = 2, WARRIOR = 3, SHAMAN = 3, WARLOCK = 3 }
local GROUP_NAME = { "Warden", "Sentinel", "Harbinger" }

-- pieces of each class: one row per set { helm, shoulders, chest, gloves, legs, boots }
local SETS = {
    WARRIOR = { { 280904, 280903, 280902, 280899, 280901, 280900 }, { 280910, 280909, 280908, 280905, 280907, 280906 } },
    PALADIN = { { 280930, 280929, 280928, 280925, 280927, 280926 }, { 280936, 280935, 280934, 280931, 280933, 280932 },
                { 280937, 280942, 280941, 280938, 280940, 280939 } },
    HUNTER  = { { 280898, 280897, 280896, 280893, 280895, 280894 } },
    ROGUE   = { { 280877, 280876, 280879, 280875, 280872, 280878 } },
    PRIEST  = { { 280918, 280917, 280912, 280913, 280915, 280914 }, { 280924, 280923, 280919, 280920, 280922, 280921 } },
    SHAMAN  = { { 280951, 280944, 280950, 280949, 280947, 280945 }, { 280957, 280956, 280955, 280952, 280954, 280953 },
                { 280963, 280962, 280961, 280958, 280960, 280959 } },
    MAGE    = { { 280455, 280454, 280450, 280451, 280453, 280452 } },
    WARLOCK = { { 280887, 280882, 280883, 280888, 280886, 280889 } },
    DRUID   = { { 280977, 280976, 280974, 280965, 280971, 280967 }, { 280986, 280987, 280988, 280991, 280989, 280990 },
                { 280998, 280999, 281000, 281003, 281001, 281002 }, { 280992, 280993, 280994, 280997, 280995, 280996 } },
}

-- places
local HYJAL_SUMMIT = { map = 2482, x = 85.0, y = 33.0 }
local BARROW       = { map = 2482, x = 70.0, y = 62.0 }
local ONYXIA       = { map = 1445, x = 52.6, y = 76.8 }
local BRM          = { map = 1427, x = 34.8, y = 85.3 }
local STRAT        = { map = 1423, x = 26.6, y = 10.5 }
local SHAPER       = { map = 1449, x = 48.1, y = 6.1 }
local DM_WEST      = { map = 1444, x = 60.3, y = 30.2 }
local DM_NORTH     = { map = 1444, x = 62.5, y = 24.9 }
local SCHOLO       = { map = 1422, x = 69.7, y = 73.2 }

local function At(where, t)
    t.map, t.x, t.y = where.map, where.x, where.y
    return t
end

ns:RegisterDungeon("SETT1", function()
    local SLOTS = {
        { title = "The Eyes of the Spire", token = "Corrupted Helm of the %s", tokens = { 279031, 279032, 279033 },
          -- warrior: 98969, the Harbinger quest on Wowhead (its rewards list the warrior helms)
          ids = { HUNTER = 98971, MAGE = 98972, DRUID = 98970, PALADIN = 98974, ROGUE = 98976, PRIEST = 98975,
                  WARRIOR = 98969, SHAMAN = 98969, WARLOCK = 98968 },
          from = L("Heaume : Onyxia (Repaire d'Onyxia)", "Helm: Onyxia (Onyxia's Lair)"),
          raid = ONYXIA, raidTargets = { "t1_onyxia" },
          text = L("Pic Rochenoire supérieur : l'Eye of Blackhand (chef de guerre Rend Main-noire) et l'Eye of Drakkisath (général Drakkisath)",
                   "Upper Blackrock Spire: the Eye of Blackhand (Warchief Rend Blackhand) and the Eye of Drakkisath (General Drakkisath)"),
          where = BRM, targets = { "t1_rend", "t1_drakki" } },
        { title = "The Weight of the World", token = "Corrupted Pauldrons of the %s", tokens = { 279028, 279029, 279030 },
          ids = { HUNTER = 99005, MAGE = 99006, DRUID = 99004, PALADIN = 98979, ROGUE = 98978, PRIEST = 98980,
                  WARRIOR = 98985, SHAMAN = 98981, WARLOCK = 98982 },
          from = L("Épaules : Kathris the Haunted (Sommet d'Hyjal)", "Shoulders: Kathris the Haunted (Hyjal Summit)"),
          raid = HYJAL_SUMMIT, raidTargets = { "t1_kathris" },
          text = L("Stratholme : le Mantle of the Grand Crusader (Balnazzar, côté vivant) et le Shattered Pauldron of Rivendare (baron Vaillefendre, côté mort-vivant)",
                   "Stratholme: the Mantle of the Grand Crusader (Balnazzar, live side) and the Shattered Pauldron of Rivendare (Baron Rivendare, undead side)"),
          where = STRAT, targets = { "t1_balnazzar", "t1_baron" } },
        { title = "Heart of Flesh, Heart of Stone", token = "Corrupted Chestguard of the %s", tokens = { 279024, 279025, 279026 },
          ids = { HUNTER = 99021, MAGE = 99022, DRUID = 99020, PALADIN = 99025, ROGUE = 99023, PRIEST = 99024,
                  WARRIOR = 99016, SHAMAN = 99019, WARLOCK = 99018 },
          from = L("Torse : The Wild King (Sommet d'Hyjal)", "Chest: The Wild King (Hyjal Summit)"),
          raid = HYJAL_SUMMIT, raidTargets = { "t1_wildking" },
          text = L("Shaper's Terrace : le Direhorn Matriarch's Heart (Direhorn Matriarch) et le Stone Heart of the Watcher (Nanaya)",
                   "Shaper's Terrace: the Direhorn Matriarch's Heart (Direhorn Matriarch) and the Stone Heart of the Watcher (Nanaya)"),
          where = SHAPER, targets = { "t1_matriarch", "t1_nanaya" } },
        { title = "Blood Pact", token = "Corrupted Gloves of the %s", tokens = { 279034, 279035, 279036 },
          ids = { HUNTER = 99009, MAGE = 99007, DRUID = 99008, PALADIN = 99010, ROGUE = 99012, PRIEST = 99011,
                  WARRIOR = 99013, SHAMAN = 99015, WARLOCK = 99014 },
          from = L("Gants : Ravus et Darlissa (Profondeurs des Saisons)", "Gloves: Ravus and Darlissa (Barrow Deeps)"),
          raid = BARROW, raidTargets = { "t1_ravus", "t1_darlissa" },
          text = L("Hache-Tripes Ouest : le Blood of Immol'thar (Immol'thar)", "Dire Maul West: the Blood of Immol'thar (Immol'thar)"),
          where = DM_WEST, targets = { "t1_immolthar" } },
        { title = "A Kingly Tribute", token = "Corrupted Leggings of the %s", tokens = { 279037, 279038, 279039 },
          ids = { HUNTER = 99032, MAGE = 99031, DRUID = 99033, PALADIN = 99030, ROGUE = 99028, PRIEST = 99029,
                  WARRIOR = 99017, SHAMAN = 99027, WARLOCK = 99026 },
          from = L("Jambes : Sonya Darkhallow (Profondeurs des Saisons)", "Legs: Sonya Darkhallow (Barrow Deeps)"),
          raid = BARROW, raidTargets = { "t1_sonya" },
          text = L("Hache-Tripes Nord : les Crown Jewels of Eldre'Thalas, dans le coffre du tribut gordok (tuer le roi Gordok en laissant des gardes en vie)",
                   "Dire Maul North: the Crown Jewels of Eldre'Thalas, in the Gordok tribute chest (kill King Gordok and leave guards alive)"),
          where = DM_NORTH, targets = { "t1_gordok" } },
        { title = "The Path of Frost", token = "Corrupted Boots of the %s", tokens = { 279040, 279041, 279042 },
          ids = { HUNTER = 99041, MAGE = 99040, DRUID = 99042, PALADIN = 99039, ROGUE = 99037, PRIEST = 99038,
                  WARRIOR = 99034, SHAMAN = 99036, WARLOCK = 99035 },
          from = L("Bottes : Tracker Stillwind (Sommet d'Hyjal)", "Boots: Tracker Stillwind (Hyjal Summit)"),
          raid = HYJAL_SUMMIT, raidTargets = { "t1_tracker" },
          text = L("Scholomance : l'Everfrost Sample (Ras Murmegivre) et la Gandling's Signet Ring (sombre maître Gandling)",
                   "Scholomance: the Everfrost Sample (Ras Frostwhisper) and Gandling's Signet Ring (Darkmaster Gandling)"),
          where = SCHOLO, targets = { "t1_ras", "t1_gandling" } },
    }

    local _, class = UnitClass("player")
    local group = GROUP[class]
    local steps, titles, tokenSteps = {}, {}, {}
    ns.QUEST_REWARDS = ns.QUEST_REWARDS or {}
    ns.QUEST_LEVELS = ns.QUEST_LEVELS or {}
    for i, slot in ipairs(group and SLOTS or {}) do
        local quest, token = slot.ids[class], slot.tokens[group]
        -- the other known IDs of this slot (a character only ever does one of them)
        local others, seen = {}, { [quest] = true }
        for _, id in pairs(slot.ids) do
            if not seen[id] then seen[id] = true; others[#others + 1] = id end
        end
        table.sort(others)
        titles[quest] = slot.title
        ns.QUEST_LEVELS[quest] = ns.QUEST_LEVELS[quest] or { 60, 60 }
        if not ns.QUEST_REWARDS[quest] then
            local pieces = {}
            for _, set in ipairs(SETS[class]) do pieces[#pieces + 1] = set[i] end
            ns.QUEST_REWARDS[quest] = pieces
        end
        local function Opts(t)
            t.optional, t.startItems, t.doneBy = true, { token }, others
            return t
        end
        steps[#steps + 1] = Accept(quest, "t1_loren", Opts({}))
        steps[#steps + 1] = Do(quest, slot.text, Opts(At(slot.where, { targets = slot.targets })))
        steps[#steps + 1] = TurnIn(quest, "t1_loren", Opts({}))

        local done = { quest }
        for _, id in ipairs(others) do done[#done + 1] = id end
        tokenSteps[#tokenSteps + 1] = Do(0, slot.from, At(slot.raid, {
            title = slot.token:format(GROUP_NAME[group]), haveItems = { token }, doneBy = done, targets = slot.raidTargets }))
    end
    for _, s in ipairs(tokenSteps) do steps[#steps + 1] = s end

    return {
        name = L("Set T1", "T1 Set"),
        levels = "60",
        overworld = true,
        new = true,
        icon = "Interface\\Icons\\INV_Helmet_08",
        entrance = { map = 2482, x = 68.6, y = 47.8 }, -- Loren Ravenlock
        titles = titles,
        steps = steps,
    }
end)
