local _, ns = ...
local L = ns.L
local N = ns.NPCS
local A, T, D = ns.Accept, ns.TurnIn, ns.Do

-- ===================================================================
-- Attunement: Barrow Deeps (Brooch of the Wardens), new 10-player raid
-- of WoW Forever. The brooch unlocks the last three bosses.
--  * Friendly with The Watchers (trash), then the five Corrupted Shards
--    of the first five bosses make the Corrupted Gemstone;
--  * Honored with The Watchers (bosses, owl statuettes);
--  * 96265 (gemstone to Thera) -> 96266 (arcanite, essence, filigree)
--    -> 97252 Secret of the Barrow Deeps: the Brooch of the Wardens.
-- Source: DungeonJournal 3.0.12 (Systems\Raids.lua, Data\QuestChains.lua).
-- ===================================================================
local WATCHERS = 2819 -- faction ID of The Watchers
local FRIENDLY, HONORED = 5, 6

N.bd_thera     = { id = 268606, name = "Thera Duskwhisper", map = 1452, x = 52.9, y = 40.4, forever = true } -- Winterspring
N.bd_nelanna   = { id = 266861, name = "Nelanna Keeneye", map = 1452, x = 52.8, y = 40.4, forever = true } -- The Watchers quartermaster
N.bd_chillhowl = { id = 259867, name = "Chillhowl", enemy = true, boss = true }
N.bd_tangle    = { id = 259904, name = "Elder Tangleclaw", enemy = true, boss = true }
N.bd_khalith   = { id = 259902, name = "Khalith the Dreadspinner", enemy = true, boss = true }
N.bd_well      = { id = 259866, name = "Well of Sorrow", enemy = true, boss = true }
N.bd_amethrax  = { id = 259907, name = "Amethrax", enemy = true, boss = true }

-- entrance of the raid (Mount Hyjal)
local ENTRANCE = { map = 2482, x = 70.0, y = 62.0 }
local function In(t) t.map, t.x, t.y = ENTRANCE.map, ENTRANCE.x, ENTRANCE.y; return t end
-- every later step of the chain proves the earlier ones
local AFTER_GEM = { 96265, 96266, 97252 }

ns:RegisterDungeon("ATT_BARROW", function() return {
    name = L("Profondeurs des Saisons", "Barrow Deeps"),
    levels = "60",
    attunement = true, order = 6,
    final = 97252,
    icon = "Interface\\Icons\\INV_Jewelry_Necklace_13",
    entrance = ENTRANCE,
    titles = {
        [96265] = "Secret of the Barrow Deeps", [96266] = "Secret of the Barrow Deeps",
        [97252] = "Secret of the Barrow Deeps",
        [97267] = "Unsullied Owl Statuette", [97235] = "A Ring of Gems",
    },
    steps = {
        D(0, L("Profondeurs des Saisons : tuer les monstres jusqu'à Amical avec les Guetteurs (3 000 points)",
               "Barrow Deeps: kill trash until Friendly with The Watchers (3,000 reputation)"),
            In({ title = L("Les Guetteurs : Amical", "The Watchers: Friendly"), rep = { WATCHERS, FRIENDLY }, doneBy = AFTER_GEM })),
        D(0, L("Tuer les 5 premiers boss : chacun donne un Fragment corrompu. Les donner au même joueur et les combiner en Gemme corrompue",
               "Kill the first five bosses: each drops a Corrupted Shard. Give them to one player and combine them into the Corrupted Gemstone"),
            In({ title = L("La Gemme corrompue", "The Corrupted Gemstone"), haveItems = { 277154 }, doneBy = AFTER_GEM,
                 targets = { "bd_chillhowl", "bd_tangle", "bd_khalith", "bd_well", "bd_amethrax" } })),
        D(0, L("Monter jusqu'à Honoré avec les Guetteurs : boss et Statuettes de chouette immaculées",
               "Reach Honored with The Watchers: bosses and Unsullied Owl Statuettes"),
            In({ title = L("Les Guetteurs : Honoré", "The Watchers: Honored"), rep = { WATCHERS, HONORED }, doneBy = { 96266, 97252 } })),
        A(96265, nil, { item = 277154, text = L("Utiliser la Gemme corrompue (dans les sacs) pour obtenir la quête",
            "Use the Corrupted Gemstone (in your bags) to get the quest") }),
        T(96265, "bd_thera"),
        A(96266, "bd_thera"),
        D(96266, L("2 Barres d'arcanite, 1 Essence éternelle supérieure et le Filigrane raffiné (200 po chez Nelanna Keeneye, à Honoré)",
                   "2 Arcanite Bars, 1 Greater Eternal Essence and the Intricate Filigree (200g from Nelanna Keeneye, at Honored)"),
            { map = N.bd_nelanna.map, x = N.bd_nelanna.x, y = N.bd_nelanna.y }),
        T(96266, "bd_thera"),
        A(97252, "bd_thera"),
        T(97252, "bd_thera", { text = L("La Broche des Gardiennes débloque les trois derniers boss",
            "The Brooch of the Wardens unlocks the last three bosses") }),
        -- side quests: the owl statuette drops in the raid (reputation),
        -- the ring needs Friendly
        A(97267, nil, { item = 275985, onlyIfStarted = true, text = L("Statuette de chouette immaculée (butin du raid)",
            "Unsullied Owl Statuette (raid drop)") }),
        T(97267, "bd_thera", { onlyIfStarted = true }),
        A(97235, "bd_nelanna", { optional = true }),
        D(97235, L("8 Barres de thorium enchanté pour Nelanna Keeneye (Amical requis)",
                   "8 Enchanted Thorium Bars for Nelanna Keeneye (Friendly required)"),
            { optional = true, map = N.bd_nelanna.map, x = N.bd_nelanna.x, y = N.bd_nelanna.y }),
        T(97235, "bd_nelanna", { optional = true }),
    },
} end)
