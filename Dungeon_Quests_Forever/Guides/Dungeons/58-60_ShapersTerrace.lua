local _, ns = ...
local L = ns.L
local N = ns.NPCS
local A, T, D = ns.Accept, ns.TurnIn, ns.Do

-- ===================================================================
-- Shaper's Terrace (58-60) - WoW Forever, Un'Goro Crater
-- New Forever dungeon. Quests, chains, bosses and loot from
-- DungeonJournal 2.0.4 (Wowhead Forever and players, Nov 2026).
-- NPCs with id = 0 are not known yet: their coordinates come from the journal.
-- ===================================================================

-- NPCs (map = uiMapID; forever = coordinates from DungeonJournal, kept as they are)
N.ql_fuely = { id = 10136, name = "Chemist Fuely", map = 1458, x = 47.5, y = 73.4, forever = true }
N.ql_faranell = { id = 2055, name = "Master Apothecary Faranell", map = 1458, x = 48.8, y = 69.3, forever = true }
N.ql_thorius = { id = 8256, name = "Curator Thorius", map = 1455, x = 71.5, y = 15.7, forever = true }
N.ql_mayena_earthseeker = { id = 263445, name = "Mayena Earthseeker", map = 1412, x = 35.0, y = 22.1, forever = true }

ns:RegisterDungeon("SHAPER", function() return {
    name = L("La terrasse du Façonneur", "Shaper's Terrace"),
    levels = "58-60",
    new = true, -- new in Forever
    icon = "Interface\\Icons\\INV_Misc_Gem_Crystal_02",
    entrance = { map = 1449, x = 48.1, y = 6.1 },
    titles = {
        [95928] = L("Crystalline Elements", "Crystalline Elements"),
        [97049] = L("Essence of Seeping Slimes", "Essence of Seeping Slimes"),
        [95926] = L("The Dark Crystal", "The Dark Crystal"),
        [95924] = L("Panic at the Digsite", "Panic at the Digsite"),
        [95925] = L("Mapping the Way Forward", "Mapping the Way Forward"),
        [95790] = L("Digestible Research", "Digestible Research"),
    },
    steps = {
        -- Quests to pick up before the dungeon (and their pre-quests)
        A(95928, "ql_mayena_earthseeker", { faction = "Horde" }),
        A(97049, "ql_fuely", { faction = "Horde" }),
        A(95926, "ql_faranell", { faction = "Horde" }),
        A(95924, "ql_thorius", { faction = "Alliance" }),
        A(95925, "ql_thorius", { faction = "Alliance" }),
        A(95790, "ql_thorius", { faction = "Alliance" }),
        -- Inside the dungeon
        D(95928, L("Rapporter un cristal humide, un cristal chargé, un cristal nocif et un cristal ardent de la terrasse du Façonneur à Mayena Earthseeker.", "Bring Mayena Earthseeker a Moist Crystal, a Charged Crystal, a Noxious Crystal and a Fiery Crystal from Shaper's Terrace."), { faction = "Horde" }),
        D(97049, L("Récupérer 8 Seeping Slime Essence dans la terrasse du Façonneur.", "Gather 8 Seeping Slime Essence in the Shaper's Terrace."), { faction = "Horde" }),
        D(95926, L("Ramasser un fragment de cristal drainé, incolore, près de l'Achromatic Crystal, dans la terrasse du Façonneur.", "Gather a colorless Drained Crystal Fragment near the Achromatic Crystal in the Shaper's Terrace."), { faction = "Horde" }),
        D(95924, L("Tuer Venomridge, 6 matriarches ravasaures et 8 ravasaures peau-de-fer dans la terrasse du Façonneur.", "Slay Venomridge, 6 Ravasaur Matriarchs and 8 Ironhide Ravasaurs in Shaper's Terrace."), { faction = "Alliance" }),
        D(95925, L("Remplir la carte d'exploration à 5 endroits de la terrasse du Façonneur : Pillar of Assimilation, Achromatic Crystal, Western Gates, Regrowth Vestibule et Unearthed Stone Watcher.", "Find Interesting Landmarks in Shaper's Terrace and fill out the explorer's map at each: the Pillar of Assimilation, the Achromatic Crystal, the Western Gates, the Regrowth Vestibule and the Unearthed Stone Watcher."), { faction = "Alliance" }),
        D(95790, L("Ramasser 15 pages de journal à moitié digérées dans la terrasse du Façonneur.", "Collect 15 Partially Digested Journal Pages in Shaper's Terrace."), { faction = "Alliance" }),
        -- Turn-ins
        T(95928, "ql_mayena_earthseeker", { faction = "Horde" }),
        T(97049, "ql_fuely", { faction = "Horde" }),
        T(95926, "ql_faranell", { faction = "Horde" }),
        T(95924, "ql_thorius", { faction = "Alliance" }),
        T(95925, "ql_thorius", { faction = "Alliance" }),
        T(95790, "ql_thorius", { faction = "Alliance" }),
    },
} end)
