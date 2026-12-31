local _, ns = ...
local L = ns.L
local N = ns.NPCS
local A, T, D = ns.Accept, ns.TurnIn, ns.Do

-- ===================================================================
-- 0.5.2 - quests missing from the guides, found by comparing them with the
-- Forever quest database, DungeonJournal and Wowhead.
-- The place of these steps in the guide is in Data\GuideRoutes.lua, their
-- levels and prerequisites in Data\QuestLevels.lua and Data\QuestData.lua.
-- ===================================================================

local WPL, EPL, TIRISFAL, ASHENVALE = 1422, 1423, 1420, 1440

N.q52_ulric      = { id = 259649, name = "Ulric Frostveil", map = ASHENVALE, x = 11.8, y = 34.5, forever = true } -- Zoram'gar Outpost
N.q52_priestess  = { id = 4802, name = "Blackfathom Tide Priestess", enemy = true }
N.q52_oracle     = { id = 4803, name = "Blackfathom Oracle", enemy = true }
N.q52_nazgrel    = { id = 3230, name = "Nazgrel", map = 1454, x = 32.3, y = 35.8, forever = true } -- Grommash Hold
N.q52_renzik     = { id = 6946, name = "Renzik \"The Shiv\"", map = 1453, x = 78.3, y = 71.1, forever = true } -- SI:7, upstairs
N.q52_gnoarn     = { id = 6569, name = "Gnoarn", map = 1455, x = 69.2, y = 50.6, forever = true } -- Tinker Town
N.q52_daio       = { id = 14463, name = "Daio the Decrepit", map = 1419, x = 34.1, y = 50.1, forever = true } -- The Tainted Scar
N.q52_satyr      = { id = 11451, name = "Wildspawn Satyr", enemy = true }
N.q52_ashlam     = { id = 10838, name = "Commander Ashlam Valorfist", map = WPL, x = 42.7, y = 84.0, forever = true }
N.q52_derrington = { id = 10837, name = "High Executor Derrington", map = TIRISFAL, x = 83.1, y = 68.9, forever = true }
N.q52_arbington  = { id = 11056, name = "Alchemist Arbington", map = WPL, x = 42.7, y = 83.8, forever = true }
N.q52_dithers    = { id = 11057, name = "Apothecary Dithers", map = TIRISFAL, x = 83.3, y = 69.2, forever = true }
N.q52_krinkle    = { id = 5411, name = "Krinkle Goodsteel", map = 1446, x = 51.5, y = 28.8, forever = true }
N.q52_flayer     = { id = 1783, name = "Skeletal Flayer", enemy = true }
N.q52_ghoul      = { id = 1791, name = "Slavering Ghoul", enemy = true }
N.q52_araj       = { id = 1852, name = "Araj the Summoner", enemy = true }
N.q52_breton     = { id = 246349, name = "Breton Samuels", map = TIRISFAL, x = 21.9, y = 45.2, forever = true } -- Bandarion Keep
N.q52_zayus      = { id = 5994, name = "Zayus", map = 1454, x = 35.7, y = 86.9, forever = true } -- Valley of Spirits
N.q52_nathanos   = { id = 11878, name = "Nathanos Blightcaller", map = EPL, x = 22.2, y = 63.5, forever = true }
N.q52_terrordale = { id = 14564, name = "Terrordale Spirit", enemy = true }

local function H(t) t = t or {}; t.faction = "Horde"; return t end
local function AL(t) t = t or {}; t.faction = "Alliance"; return t end
local function C(class, t) t = t or {}; t.class = class; return t end
local function HP(t) return H(C("PALADIN", t)) end

----------------------------------------------------------------------
-- Alcaz Prison: the box found in Connery's trunk
----------------------------------------------------------------------
ns:AddGuideSteps("ALCAZ", function()
    -- one of three: Nazgrel, Renzik or Rix Xizzix (Booty Bay)
    local BOX = function() return L("Avec la boîte de documents trouvée dans la malle de Connery (une seule fois, ne se partage pas)",
        "With the Document Box found in Connery's Trunk (once only, cannot be shared)") end
    return {
        titles = { [96376] = L("Secrets d'État", "State Secrets"), [96377] = L("Secrets d'État", "State Secrets") },
        groups = { { steps = {
            A(96376, "q52_nazgrel", H({ doneBy = { 96379 }, text = BOX() })),
            T(96376, "q52_nazgrel", H({ doneBy = { 96379 } })),
            A(96377, "q52_renzik", AL({ doneBy = { 96379 }, text = BOX() })),
            T(96377, "q52_renzik", AL({ doneBy = { 96379 } })),
        } } },
    }
end)

----------------------------------------------------------------------
-- A Moon-Kissed Blade (Horde paladins): the gem is the reward of its own
-- quest, only offered while A Moon-Kissed Blade is in the quest log
----------------------------------------------------------------------
for _, key in ipairs({ "DM", "SFK", "BFD" }) do
    ns:AddGuideSteps(key, function()
        local steps = {
            A(95042, "q52_ulric", HP({ text = L("Ulric Frostveil, avant-poste de Zoram'gar (Ashenvale) : à prendre avant d'aller chercher la gemme",
                "Ulric Frostveil, Zoram'gar Outpost (Ashenvale): take it before you go for the gem") })),
            D(95042, L("Gemme de Kor corrompue : nagas lanceurs de sorts des grottes devant l'entrée des Profondeurs de Brassenoire (pas besoin d'entrer)",
                "Corrupted Kor Gem: naga casters of the caves outside Blackfathom Deeps (no need to enter)"),
                HP({ targets = { "q52_priestess", "q52_oracle" }, spots = { { map = ASHENVALE, x = 13.6, y = 12.1 } } })),
            T(95042, "q52_ulric", HP()),
        }
        if key == "BFD" then
            steps[#steps + 1] = D(95036, L("Il faut aussi le bois de chêne de blanchepierre (salle de Sneed, Mortemines) et le lingot d'argent enchanté (table à côté d'Arugal, donjon d'Ombrecroc)",
                "You also need the Whitestone Oak Lumber (Sneed's room, Deadmines) and the Enchanted Silver Ingot (table next to Arugal, Shadowfang Keep)"), HP())
        end
        return {
            titles = { [95042] = L("À la recherche de la gemme de Kor", "Seeking the Kor Gem") },
            groups = { { before = 95111, steps = steps } },
        }
    end)
end

----------------------------------------------------------------------
-- The Deadmines: introduction of Underground Assault
----------------------------------------------------------------------
ns:AddGuideSteps("DM", function() return {
    titles = { [2041] = L("Parler à Shoni", "Speak with Shoni") },
    groups = { { before = 2040, steps = { A(2041, "q52_gnoarn", AL()), T(2041, "shoni", AL()) } } },
} end)

----------------------------------------------------------------------
-- Dire Maul
----------------------------------------------------------------------
ns:AddGuideSteps("DMN", function()
    local LYDROS = function() return L("Gardien du savoir Lydros, Athenaeum, Hache-tripes", "Lorekeeper Lydros, Athenaeum, Dire Maul") end
    return {
        titles = { [98685] = L("Libram de liaison", "Libram of Binding") },
        groups = { { steps = {
            A(98685, "n14368", { text = LYDROS() }),
            T(98685, "n14368", { text = L("Avec le libram, 1 diamant noir immaculé, 2 gros éclats brillants et 1 cristal d'arcane",
                "With the libram, 1 Pristine Black Diamond, 2 Large Brilliant Shards and 1 Arcane Crystal") }),
        } } },
    }
end)

ns:AddGuideSteps("DME", function() return {
    titles = { [7581] = L("Les entraves de la prison", "The Prison's Bindings") },
    groups = { { steps = {
        A(7581, "q52_daio", C("WARLOCK", { text = L("Daio the Decrepit, Balafre impure (terres Foudroyées). Prenez aussi « The Prison's Casing » (Berceau-de-l'Hiver) : les deux ouvrent « Suppression »",
            "Daio the Decrepit, the Tainted Scar (Blasted Lands). Also take The Prison's Casing (Winterspring): both open Suppression") })),
        D(7581, L("Récupérer 15 sangs de satyre sur les satyres sauvageons de l'aile est", "Collect 15 Satyr Blood from the Wildspawn satyrs of the east wing"),
            C("WARLOCK", { targets = { "q52_satyr" } })),
        T(7581, "q52_daio", C("WARLOCK")),
    } } },
} end)

----------------------------------------------------------------------
-- Scholomance: the Skeleton Key (not needed when the door is open)
----------------------------------------------------------------------
ns:AddGuideSteps("SCHOLO", function()
    local TOWERS = { { map = WPL, x = 40.1, y = 71.6 }, { map = WPL, x = 42.3, y = 66.2 }, { map = WPL, x = 44.3, y = 63.3 }, { map = WPL, x = 46.6, y = 71.1 } }
    local function Towers() return L("Marquer les 4 tours d'Andorhal avec la torche-signal, sur le seuil de chaque tour", "Mark the 4 towers of Andorhal with the Beacon Torch, in the doorway of each tower") end
    local function Fragments() return L("Récupérer 15 fragments de squelette sur les squelettes des Maleterres de l'ouest", "Collect 15 Skeletal Fragments from the skeletons of the Western Plaguelands") end
    local function Mold() return L("Krinkle Goodsteel, Gadgetzan, avec 15 pièces d'or", "Krinkle Goodsteel, Gadgetzan, with 15 gold") end
    local function Forge() return L("Utiliser le moule et 2 barres de thorium au bord du lac de lave, en haut de la crête de la Fournaise (cratère d'Un'Goro)",
        "Use the mold and 2 Thorium Bars by the lava lake, at the top of Fire Plume Ridge (Un'Goro Crater)") end
    local function Araj() return L("Tuer Araj l'Invocateur (élite 61, centre d'Andorhal) et prendre le scarabée dans son phylactère", "Slay Araj the Summoner (level 61 elite, center of Andorhal) and take the scarab from his phylactery") end
    local function Skel(t) t.targets = { "q52_flayer" }; t.spots = { { map = WPL, x = 49.5, y = 79.0 } }; return t end
    local function Lake(t) t.spots = { { map = 1449, x = 48.9, y = 47.0 } }; return t end
    local function Andorhal(t) t.targets = { "q52_araj" }; t.spots = { { map = WPL, x = 45.3, y = 69.2 } }; return t end
    return {
        titles = {
            [5092] = L("Dégager la voie", "Clear the Way"),
            [5096] = L("Diversions écarlates", "Scarlet Diversions"),
            [5097] = L("Tout le long des tours de guet", "All Along the Watchtowers"), [5098] = L("Tout le long des tours de guet", "All Along the Watchtowers"),
            [5533] = L("La Scholomance", "Scholomance"), [838] = L("La Scholomance", "Scholomance"),
            [5537] = L("Fragments de squelette", "Skeletal Fragments"), [964] = L("Fragments de squelette", "Skeletal Fragments"),
            [5538] = L("Moule rime avec...", "Mold Rhymes With..."), [5514] = L("Moule rime avec...", "Mold Rhymes With..."),
            [5801] = L("Forgée dans la Fournaise", "Fire Plume Forged"), [5802] = L("Forgée dans la Fournaise", "Fire Plume Forged"),
            [5803] = L("Le scarabée d'Araj", "Araj's Scarab"), [5804] = L("Le scarabée d'Araj", "Araj's Scarab"),
            [5582] = L("Écaille de dragon saine", "Healthy Dragon Scale"),
            [5505] = L("La clé de la Scholomance", "The Key to Scholomance"), [5511] = L("La clé de la Scholomance", "The Key to Scholomance"),
        },
        groups = { { steps = {
            A(5092, "q52_ashlam", AL()),
            D(5092, L("Tuer 10 Écorcheurs squelettes et 10 Goules baveuses à la colline des Chagrins", "Slay 10 Skeletal Flayers and 10 Slavering Ghouls at Sorrow Hill"),
                AL({ targets = { "q52_flayer", "q52_ghoul" }, spots = { { map = WPL, x = 49.5, y = 79.0 } } })),
            T(5092, "q52_ashlam", AL()),
            A(5097, "q52_ashlam", AL()), D(5097, Towers(), AL({ spots = TOWERS })), T(5097, "q52_ashlam", AL()),
            A(5533, "q52_ashlam", AL()), T(5533, "q52_arbington", AL()),
            A(5537, "q52_arbington", AL()), D(5537, Fragments(), Skel(AL())), T(5537, "q52_arbington", AL()),
            A(5538, "q52_arbington", AL()), T(5538, "q52_krinkle", AL({ text = Mold() })),
            A(5801, "q52_krinkle", AL()), D(5801, Forge(), Lake(AL())), T(5801, "q52_arbington", AL()),
            A(5803, "q52_arbington", AL()), D(5803, Araj(), Andorhal(AL())), T(5803, "q52_arbington", AL()),
            A(5505, "q52_arbington", AL()), T(5505, "q52_arbington", AL()),
        } }, { steps = {
            A(5096, "q52_derrington", H()),
            D(5096, L("Camp de la Croisade écarlate (entre Felstone et Dalson) : détruire la tente de commandement, puis planter la bannière du Fléau",
                "Scarlet Crusade camp (between Felstone and Dalson): destroy the command tent, then plant the Scourge banner"),
                H({ spots = { { map = WPL, x = 40.7, y = 52.7 } } })),
            T(5096, "q52_derrington", H()),
            A(5098, "q52_derrington", H()), D(5098, Towers(), H({ spots = TOWERS })), T(5098, "q52_derrington", H()),
            A(838, "q52_derrington", H()), T(838, "q52_dithers", H()),
            A(964, "q52_dithers", H()), D(964, Fragments(), Skel(H())), T(964, "q52_dithers", H()),
            A(5514, "q52_dithers", H()), T(5514, "q52_krinkle", H({ text = Mold() })),
            A(5802, "q52_krinkle", H()), D(5802, Forge(), Lake(H())), T(5802, "q52_dithers", H()),
            A(5804, "q52_dithers", H()), D(5804, Araj(), Andorhal(H())), T(5804, "q52_dithers", H()),
            A(5511, "q52_dithers", H()), T(5511, "q52_dithers", H()),
        } }, { steps = {
            A(5582, nil, { text = L("Écaille de dragon saine : sur les Jeunes pestiférés, une fois « Portée contaminée » rendue",
                "Healthy Dragon Scale: from the Plagued Hatchlings, once Plagued Hatchlings is turned in") }),
            T(5582, "n11035"),
        } } },
    }
end)

----------------------------------------------------------------------
-- The charger of the Horde paladins (Alliance: Lord Grayson's chain)
----------------------------------------------------------------------
local function Charger(scholo)
    local steps = {
        A(97174, "q52_breton", HP({ text = L("Breton Samuels, donjon de Bandarion (aussi : maîtres des paladins de Fossoyeuse et des Pitons-du-Tonnerre)",
            "Breton Samuels, Bandarion Keep (also: paladin trainers of Undercity and Thunder Bluff)") })),
        T(97174, "ql_danitha_morr", HP()),
        A(97175, "ql_danitha_morr", HP()),
        T(97175, "q52_zayus", HP({ text = L("Zayus, Orgrimmar : 150 pièces d'or pour l'encensoir d'exorcisme", "Zayus, Orgrimmar: 150 gold for the Exorcism Censer") })),
        A(97177, "q52_zayus", HP()), T(97177, "ql_danitha_morr", HP()),
        A(97176, "ql_danitha_morr", HP()),
        D(97176, L("Val-Terreur (Maleterres de l'est) : utiliser l'encensoir et tuer 25 esprits de Val-Terreur", "Terrordale (Eastern Plaguelands): use the censer and slay 25 Terrordale Spirits"),
            HP({ targets = { "q52_terrordale" }, spots = { { map = EPL, x = 12.0, y = 22.0 } } })),
        T(97176, "ql_danitha_morr", HP()),
        A(97178, "ql_danitha_morr", HP()), T(97178, "ql_ott", HP()),
        A(97179, "ql_ott", HP()),
        D(97179, L("Réunir 40 étoffes runiques, 6 barres d'arcanite, 10 larmes d'Arthas, 5 eaux bénites de Stratholme et 150 pièces d'or",
            "Gather 40 Runecloth, 6 Arcanite Bars, 10 Arthas' Tears, 5 Stratholme Holy Water and 150 gold"), HP()),
        T(97179, "ql_ott", HP()),
        A(97180, "ql_ott", HP()), T(97180, "ql_danitha_morr", HP()),
        A(97186, "q52_nathanos", HP()),
        D(97186, L("Acheter 20 biscuits enrichis en manne à l'intendant de l'Aube d'argent (Amical requis), et prévoir 50 pièces d'or",
            "Buy 20 Enriched Manna Biscuits from the Argent Dawn quartermaster (Friendly required), and keep 50 gold"),
            HP({ spots = { { map = EPL, x = 71.8, y = 50.3 } } })),
        T(97186, "q52_nathanos", HP()),
        A(97182, "ql_danitha_morr", HP()),
        D(97182, L("Hache-tripes ouest : tuer Tendris Crochebois, puis nourrir l'Ancien esprit équin avec le fourrage et lui montrer le caparaçon",
            "Dire Maul West: slay Tendris Warpwood, then feed the Ancient Equine Spirit and show it the barding"), HP()),
        T(97182, "qu_ancient_equine_spirit", HP()),
    }
    if scholo then
        for _, s in ipairs({
            A(97183, "qu_ancient_equine_spirit", HP()), T(97183, "ql_danitha_morr", HP()),
            A(97184, "ql_danitha_morr", HP()),
            D(97184, L("Apporter un diamant d'Azeroth et un diamant noir immaculé", "Bring an Azerothian Diamond and a Pristine Black Diamond"), HP()),
            T(97184, "ql_danitha_morr", HP()),
            A(97185, "ql_danitha_morr", HP()),
            D(97185, L("Sous-sol du Grand ossuaire : utiliser le Clairvoyant, juger les esprits, vaincre le chevalier de la mort Ravassombre, puis racheter l'âme du destrier",
                "Great Ossuary basement: use the Divination Scryer, judge the spirits, beat Death Knight Darkreaver, then redeem the soul of the charger"), HP()),
            T(97185, "qu_darkreaver_s_fallen_charger", HP()),
        }) do steps[#steps + 1] = s end
    end
    return {
        titles = {
            [97174] = L("Une noble entreprise", "A Worthy Endeavor"), [97175] = L("Un juste sacrifice", "Due Sacrifice"),
            [97177] = L("Actes de miséricorde", "Acts of Mercy"), [97176] = L("Exorciser Val-Terreur", "Exorcising Terrordale"),
            [97178] = L("Ott de Moulin-de-Tarren", "Ott of Tarren Mill"), [97179] = L("Une ribambelle d'objets", "Collection of Goods"),
            [97180] = L("Le chef-d'œuvre d'Ott", "Ott's Finest Work"), [97186] = L("Fourrage enrichi en manne", "Manna-Enriched Horse Feed"),
            [97182] = L("Une offrande de vengeance", "An Offering of Vengeance"), [97183] = L("Le caparaçon en arcanite béni", "Blessed Arcanite Barding"),
            [97184] = L("Le Clairvoyant", "The Divination Scryer"), [97185] = L("Justice et châtiment", "Justice and Retribution"),
        },
        groups = { { steps = steps } },
    }
end
ns:AddGuideSteps("DMW", function() return Charger(false) end)
ns:AddGuideSteps("SCHOLO", function() return Charger(true) end)
