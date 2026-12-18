local _, ns = ...
local L = ns.L
local N = ns.NPCS
local A, T, D = ns.Accept, ns.TurnIn, ns.Do

-- ===================================================================
-- Raid: Barrow Deeps (10 players, WoW Forever)
-- Quests of the raid. The Brooch of the Wardens chain (key of the last
-- three bosses) is also the attunement guide ATT_BARROW.
-- NPCs: Guides\Attunements\6_BarrowDeeps.lua (loaded before).
-- Source: DungeonJournal 3.0.12.
-- ===================================================================
ns:RegisterDungeon("RAID_BARROW", function() return {
    name = L("Profondeurs des Saisons", "Barrow Deeps"),
    levels = "60",
    raid = true, raidSize = 10, order = 1, new = true,
    icon = "Interface\\Icons\\INV_Misc_Bone_ElfSkull_01",
    entrance = { map = 2482, x = 70.0, y = 62.0 }, -- Mount Hyjal
    titles = {
        [96265] = "Secret of the Barrow Deeps", [96266] = "Secret of the Barrow Deeps",
        [97252] = "Secret of the Barrow Deeps",
        [97267] = "Unsullied Owl Statuette", [97235] = "A Ring of Gems",
    },
    steps = {
        -- the key: Brooch of the Wardens (Honored with The Watchers)
        A(96265, nil, { item = 277154, text = L("Gemme corrompue (5 Fragments corrompus des 5 premiers boss) : l'utiliser pour obtenir la quête",
            "Corrupted Gemstone (5 Corrupted Shards of the first five bosses): use it to get the quest") }),
        T(96265, "bd_thera"),
        A(96266, "bd_thera"),
        D(96266, L("2 Barres d'arcanite, 1 Essence éternelle supérieure et le Filigrane raffiné (200 po chez Nelanna Keeneye, à Honoré)",
                   "2 Arcanite Bars, 1 Greater Eternal Essence and the Intricate Filigree (200g from Nelanna Keeneye, at Honored)"),
            { map = 1452, x = 52.8, y = 40.4 }),
        T(96266, "bd_thera"),
        A(97252, "bd_thera"),
        T(97252, "bd_thera", { text = L("La Broche des Gardiennes débloque les trois derniers boss",
            "The Brooch of the Wardens unlocks the last three bosses") }),
        -- reputation and side quest
        A(97267, nil, { item = 275985, onlyIfStarted = true, text = L("Statuette de chouette immaculée (butin des monstres du raid)",
            "Unsullied Owl Statuette (drops from the raid's trash)") }),
        T(97267, "bd_thera", { onlyIfStarted = true }),
        A(97235, "bd_nelanna", { optional = true }),
        D(97235, L("8 Barres de thorium enchanté pour Nelanna Keeneye (Amical requis)",
                   "8 Enchanted Thorium Bars for Nelanna Keeneye (Friendly required)"),
            { optional = true, map = 1452, x = 52.8, y = 40.4 }),
        T(97235, "bd_nelanna", { optional = true }),
    },
} end)
