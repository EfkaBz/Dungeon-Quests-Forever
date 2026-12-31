local _, ns = ...
local L = ns.L
local N = ns.NPCS
local A, T, D = ns.Accept, ns.TurnIn, ns.Do

-- ===================================================================
-- Raid: Hyjal Summit (20 players, WoW Forever). No attunement.
-- Jereman (inside, after Bandalar) gives a chain of three quests.
-- Source: DungeonJournal 3.0.12 (QUEST_PREREQ_CHAINS / DETAILS).
-- ===================================================================
N.hs_jereman  = { id = 278025, name = "Jereman" } -- inside the raid, after Bandalar
N.hs_wildking = { id = 256409, name = "The Wild King", enemy = true, boss = true }

ns:RegisterDungeon("RAID_HYJAL", function() return {
    name = L("Sommet d'Hyjal", "Hyjal Summit"),
    levels = "60",
    raid = true, raidSize = 20, order = 2, new = true,
    icon = "Interface\\Icons\\INV_Misc_Herb_02",
    entrance = { map = 2482, x = 85.0, y = 33.0 }, -- Mount Hyjal
    titles = {
        [93314] = "The Gods of the Summit", [99600] = "The Darkness Below", [99602] = "The Wild King Must Die",
    },
    steps = {
        A(93314, "hs_jereman", { inside = true, text = L("Jereman, dans le raid après Bandalar", "Jereman, inside the raid after Bandalar") }),
        D(93314, L("Explorer le Labyrinthe verdoyant, le Sous-bois et les Pics du Sud",
                   "Explore the Verdant Labyrinth, the Undergrove and the Southern Peaks")),
        T(93314, "hs_jereman"),
        A(99600, "hs_jereman"),
        D(99600, L("Explorer la Flèche-racine", "Explore the Rootspire")),
        T(99600, "hs_jereman"),
        A(99602, "hs_jereman", { text = L("Jereman, à côté de Nythus le Ligerêve", "Jereman, beside Nythus the Dreambound") }),
        D(99602, L("Tuer le Roi sauvage", "Kill the Wild King"), { targets = { "hs_wildking" } }),
        T(99602, "hs_jereman"),
    },
} end)
