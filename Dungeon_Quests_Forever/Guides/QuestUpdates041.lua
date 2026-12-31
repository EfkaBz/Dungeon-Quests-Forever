local _, ns = ...
local L = ns.L
local N = ns.NPCS
local A, T, D = ns.Accept, ns.TurnIn, ns.Do

-- ===================================================================
-- 0.4.1 - dungeon quests missing from the guides (checked against the
-- DungeonJournal quest lists): Uldaman voucher, Blackrock Depths "Ever
-- After", class quests (rogue, paladin, shaman). Class quests with a long
-- story before them only show once started.
-- ===================================================================

N.q41_bena      = { id = 3009, name = "Bena Winterhoof", map = 1456, x = 46.6, y = 33.2, forever = true }
N.q41_fahrad    = { id = 6707, name = "Fahrad", map = 1416, x = 84.5, y = 80.3 }
N.q41_knight    = { id = 276110, name = "Knight of Mourning", map = 1420, x = 17.6, y = 67.6, forever = true }
N.q41_bloodmane = { id = 247209, name = "Elder Shaman Bloodmane", enemy = true, boss = true }
N.q41_eldrun    = { id = 258098, name = "Eldrun Stormbreaker", map = 1455, x = 47.1, y = 13.8, forever = true }
N.q41_elrick    = { id = 221575, name = "Elrick", map = 1445, x = 66.4, y = 45.4, forever = true }
N.q41_janene    = { id = 6272, name = "Innkeeper Janene", map = 1445, x = 66.6, y = 45.2, forever = true }
N.q41_aeonas    = { id = 221587, name = "Aeonas the Vindicated", map = 1448, x = 45.0, y = 52.0, forever = true }
N.q41_gregory   = { id = 221636, name = "Gregory", map = 1448, x = 44.6, y = 52.0, forever = true }
N.q41_maleki    = { id = 10438, name = "Maleki the Pallid", enemy = true, boss = true }
N.q41_plugger   = { id = 9499, name = "Plugger Spazzring" } -- Grim Guzzler, inside Blackrock Depths
N.q41_corpse    = { id = 229018, name = "Rotting Dwarf Corpse", map = 1423, x = 23.0, y = 73.5, forever = true }

local function H(t) t = t or {}; t.faction = "Horde"; return t end
local function AL(t) t = t or {}; t.faction = "Alliance"; return t end
local function C(class, t) t = t or {}; t.class = class; return t end

-- Uldaman (Horde): the reward voucher of The Platinum Discs
ns:AddGuideSteps("ULDA", function() return {
    titles = { [2440] = L("Les Disques de platine", "The Platinum Discs") },
    groups = { { before = nil, steps = {
        A(2440, "truthseeker", H({ after = 2280 })),
        T(2440, "q41_bena", H({ text = L("Bena Sabot-d'hiver, Les Pitons-du-Tonnerre : donner le bon et choisir la récompense",
            "Bena Winterhoof, Thunder Bluff: hand in the voucher and pick your reward") })),
    } } },
} end)

-- Zul'Farrak (rogues): Ravenholdt's solo job
ns:AddGuideSteps("ZF", function() return {
    titles = { [80411] = L("Le talisman de Kazdor", "The Talisman of Kazdor") },
    groups = { { before = nil, steps = {
        A(80411, "q41_fahrad", C("ROGUE", { text = L("Fahrad, manoir de Ravenholdt (après « Fool Me Twice », niveau 45)",
            "Fahrad, Ravenholdt Manor (after Fool Me Twice, level 45)") })),
        D(80411, L("Trouver le talisman de Kazdor dans Zul'Farrak, SEUL (hors de tout groupe)",
            "Find the Talisman of Kazdor inside Zul'Farrak, ALONE (outside any group)"), C("ROGUE")),
        T(80411, "q41_fahrad", C("ROGUE")),
    } } },
} end)

-- Blackmaw Hold (Forsaken paladins)
ns:AddGuideSteps("NOIREG", function() return {
    titles = {
        [93030] = L("Le chevalier du deuil", "The Knight of Mourning"),
        [99187] = L("Le reliquaire de Tyr", "The Reliquary of Tyr"),
    },
    groups = { { before = nil, steps = {
        A(93030, "q41_knight", H(C("PALADIN"))),
        T(93030, "q41_knight", H(C("PALADIN"))),
        A(99187, "q41_knight", H(C("PALADIN"))),
        D(99187, L("Reliquaire de Tyr : ancien chaman Bloodmane", "Reliquary of Tyr: Elder Shaman Bloodmane"),
            H(C("PALADIN", { targets = { "q41_bloodmane" } }))),
        T(99187, "q41_knight", H(C("PALADIN"))),
    } } },
} end)

-- Scholomance (Alliance shamans): same quests as Sagorne's for the Horde
ns:AddGuideSteps("SCHOLO", function() return {
    titles = {
        [97168] = L("Aide matérielle", "Material Assistance"),
        [97169] = L("La menace de Noctilatrus", "The Darkreaver Menace"),
    },
    groups = { { before = nil, steps = {
        A(97168, "q41_eldrun", AL(C("SHAMAN"))),
        D(97168, L("Un diamant d'Azeroth et un diamant noir immaculé", "An Azerothian Diamond and a Pristine Black Diamond"),
            AL(C("SHAMAN", { map = 1455, x = 47.1, y = 13.8 }))),
        T(97168, "q41_eldrun", AL(C("SHAMAN"))),
        A(97169, "q41_eldrun", AL(C("SHAMAN"))),
        D(97169, L("Sous-sol du Grand ossuaire : utiliser l'augure, vaincre les esprits puis le chevalier de la mort Noctilatrus",
            "Great Ossuary basement: use the Divination Scryer, beat the spirits, then Death Knight Darkreaver"), AL(C("SHAMAN"))),
        T(97169, "q41_eldrun", AL(C("SHAMAN"))),
    } } },
} end)

-- Maraudon (Alliance paladins): the end of Aeonas's story (after Aeonas the
-- Vindicated, Scarlet Monastery Cathedral guide)
local CATHEDRAL = { map = 1453, x = 48.5, y = 49.1 }
local function At(t, where) for k, v in pairs(where) do t[k] = v end return t end
ns:AddGuideSteps("MARA", function() return {
    titles = {
        [81762] = L("De bonnes nouvelles", "Some Good News"),
        [81764] = L("Le mystérieux marchand", "The Mysterious Merchant"),
        [81765] = L("Elrick, paladin de la Main d'argent", "Elrick, Paladin of the Silver Hand"),
        [81766] = L("La missive sanglante", "The Bloody Missive"),
        [96476] = L("À la recherche d'Aeonas", "In Search of Aeonas"),
        [81790] = L("Matériaux d'importance", "Materials of Significance"),
    },
    groups = { { before = nil, steps = {
        A(81762, "q8_aeonas_sw", AL(C("PALADIN", At({ text = L("Aeonas, Cathédrale de la Lumière (Hurlevent)", "Aeonas, Cathedral of Light (Stormwind)") }, CATHEDRAL)))),
        T(81762, "q8_katherine", AL(C("PALADIN"))),
        A(81764, "q8_katherine", AL(C("PALADIN"))),
        T(81764, "q41_elrick", AL(C("PALADIN"))),
        A(81765, "q41_elrick", AL(C("PALADIN"))),
        D(81765, L("Parler à Elrick ; ramasser la Missive sanglante sur son corps (un seul paladin du groupe peut la prendre)",
            "Talk to Elrick; loot the Bloody Missive from his body (only one paladin of the group can take it)"),
            AL(C("PALADIN", { map = 1445, x = 66.4, y = 45.4 }))),
        T(81765, "q41_janene", AL(C("PALADIN"))),
        A(81766, nil, AL(C("PALADIN", { text = L("Objet : Missive sanglante", "Item: Bloody Missive"), map = 1445, x = 66.4, y = 45.4 }))),
        T(81766, "q8_katherine", AL(C("PALADIN"))),
        A(96476, "q8_katherine", AL(C("PALADIN"))),
        D(96476, L("Sanctuaire d'émeraude (Gangrebois) : examiner le cheval d'Aeonas puis suivre sa piste",
            "Emerald Sanctuary (Felwood): check Aeonas's horse, then follow his trail"),
            AL(C("PALADIN", { map = 1448, x = 51.0, y = 81.8 }))),
        T(96476, "q41_aeonas", AL(C("PALADIN"))),
        A(81790, "q41_gregory", AL(C("PALADIN"))),
        D(81790, L("3 cœurs d'infernal ardent (vallée de Shatter Scar), poussière tombale (Theradras, Maraudon), bière en fusion (Plugger, Profondeurs de Rochenoire), symbole de foi (Brave Stonetorch, Contreforts)",
            "3 Fiery Infernal Cores (Shatter Scar Vale), Shimmering Grave Dust (Theradras, Maraudon), Triple-Brewed Molten Lager (Plugger, Blackrock Depths), Symbol of Faith (Brave Stonetorch, Hillsbrad)"),
            AL(C("PALADIN", { targets = { "theradras" } }))),
        T(81790, "q41_gregory", AL(C("PALADIN"))),
    } } },
} end)

-- Blackrock Depths: Ever After, and the lager of Materials of Significance
ns:AddGuideSteps("BRD", function() return {
    titles = {
        [82062] = L("Pour toujours", "Ever After"),
        [81790] = L("Matériaux d'importance", "Materials of Significance"),
    },
    groups = {
        { before = nil, steps = {
            A(82062, nil, { text = L("Voyageur robuste : pont à l'est du Cercle de la loi, sauter de la rambarde sur la plate-forme contre le mur, longer le mur jusqu'au rebord (pas de retour possible)",
                "Rugged Traveler: bridge east of the Ring of Law, jump from the railing onto the platform against the wall, follow the wall down to the ledge (no way back)") }),
            T(82062, nil, { text = L("Parler au Voyageur robuste", "Speak with the Rugged Traveler") }),
        } },
        { before = nil, steps = {
            D(81790, L("Acheter une bière en fusion triple brassage à Plugger Spazzring (Sinistre Bistrot)",
                "Buy a Triple-Brewed Molten Lager from Plugger Spazzring (Grim Guzzler)"), AL(C("PALADIN", { targets = { "q41_plugger" } }))),
        } },
    },
} end)

-- Stratholme (paladins): Orthas's quests
ns:AddGuideSteps("STRAT", function() return {
    titles = {
        [84318] = L("Oi!", "Oi!"),
        [84319] = L("Oh No Ye Don't!", "Oh No Ye Don't!"),
        [84330] = L("A Wee Bit O' Necromancy", "A Wee Bit O' Necromancy"),
    },
    groups = { { before = nil, steps = {
        A(84318, nil, C("PALADIN", { text = L("Tuer la goule bouche-bée au nord de Darrowshire : Orthas apparaît (niveau 55+)",
            "Kill the Slack-Jawed Ghoul north of Darrowshire: Orthas appears (level 55+)") })),
        D(84318, L("Marteau d'Orthas : dernier étage du bâtiment le plus à l'est, Croisée de Corin, puis frotter sa dent en or",
            "Orthas' hammer: top floor of the easternmost building, Corin's Crossing, then rub his gold tooth"),
            C("PALADIN", { map = 1423, x = 51.6, y = 57.9 })),
        T(84318, nil, C("PALADIN", { text = L("Orthas (frotter sa dent en or)", "Orthas (rub his gold tooth)"), map = 1423, x = 51.6, y = 57.9 })),
        A(84319, nil, C("PALADIN", { text = "Orthas", map = 1423, x = 51.6, y = 57.9 })),
        D(84319, L("Armure de plates à demi digérée : horreurs recousues, Croisée de Corin", "Partially-Digested Plate Armor: Stitched Horrors, Corin's Crossing"),
            C("PALADIN", { map = 1423, x = 51.6, y = 57.9 })),
        T(84319, nil, C("PALADIN", { text = L("Orthas (frotter sa dent en or)", "Orthas (rub his gold tooth)"), map = 1423, x = 51.6, y = 57.9 })),
        A(84330, nil, C("PALADIN", { text = "Orthas", map = 1423, x = 51.6, y = 57.9 })),
        D(84330, L("Pierre runique nécrotique : Maleki le Blafard", "Necrotic Runestone: Maleki the Pallid"),
            C("PALADIN", { targets = { "q41_maleki" } })),
        T(84330, "q41_corpse", C("PALADIN")),
    } } },
} end)
