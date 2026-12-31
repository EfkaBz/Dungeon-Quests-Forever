local _, ns = ...
local L = ns.L
local N = ns.NPCS
local A, T, D = ns.Accept, ns.TurnIn, ns.Do

-- ===================================================================
-- 0.4.6 - review of every guide against the quest prerequisites of the
-- Forever quest database:
--  * quests the giver only offers after another quest that was missing here;
--  * objectives that had no step, so the guide sent the player to turn in a
--    quest before doing it.
-- The place of these steps in the guide is in Data\GuideRoutes.lua.
-- ===================================================================

N.q46_korsa      = { id = 236770, name = "Korsa", map = 1447, x = 63.0, y = 21.4, forever = true }
N.q46_rageroar   = { id = 236573, name = "Gatekeeper Rageroar", map = 1447, x = 42.3, y = 20.1, forever = true }
N.q46_ekkal      = { id = 235903, name = "Ekkal", map = 1447, x = 42.0, y = 38.9, forever = true }
N.q46_eldrun     = { id = 258098, name = "Eldrun Stormbreaker", map = 1455, x = 47.1, y = 13.8, forever = true }
N.q46_veyric     = { id = 259023, name = "Veyric Thunderhame", map = 1417, x = 59.8, y = 27.6, forever = true }
N.q46_prate      = { id = 5905, name = "Prate Cloudseer", map = 1441, x = 53.5, y = 42.7, forever = true }
N.q46_zalfan     = { id = 268423, name = "Zalfan Moonshadow", enemy = true }
N.q46_smolderweb = { id = 10596, name = "Mother Smolderweb", enemy = true, boss = true }
N.q46_alzzin     = { id = 11492, name = "Alzzin the Wildshaper", enemy = true, boss = true }
N.q46_goraluk    = { id = 10899, name = "Goraluk Anvilcrack", enemy = true, boss = true }
N.q46_borelgore  = { id = 11896, name = "Borelgore", map = 1423, x = 47.7, y = 24.9, enemy = true, forever = true }
N.q46_ardin      = { id = 262681, name = "Ardin Grassman" }

local function H(t) t = t or {}; t.faction = "Horde"; return t end
local function AL(t) t = t or {}; t.faction = "Alliance"; return t end
local function C(class, t) t = t or {}; t.class = class; return t end

-- Paladins: the quest before "The Tome of Valor" of Westfall
for _, key in ipairs({ "DM", "SFK", "BFD" }) do
    ns:AddGuideSteps(key, function() return {
        titles = { [1650] = L("Le Tome de la vaillance", "The Tome of Valor") },
        groups = { { before = 1651, steps = {
            A(1650, "qu_duthorian_rall", AL(C("PALADIN"))),
            T(1650, "qu_daphne_stilwell", AL(C("PALADIN"))),
        } } },
    } end)
end

-- Paladins (Horde): Trevan's materials are looted in two dungeons
for _, key in ipairs({ "DM", "SFK" }) do
    ns:AddGuideSteps(key, function() return {
        groups = { { steps = {
            D(95036, key == "DM"
                and L("Bois de chêne de blanchepierre pour Trevan Rol : gobelins de la salle de Sneed", "Whitestone Oak Lumber for Trevan Rol: goblins of Sneed's room")
                or L("Lingot d'argent enchanté pour Trevan Rol : sur la table à côté d'Arugal", "Enchanted Silver Ingot for Trevan Rol: on the table next to Arugal"),
                H(C("PALADIN"))),
        } } },
    } end)
end

-- Warlocks: the fragments of the orb
ns:AddGuideSteps("SFK", function() return { groups = { { steps = {
    D(1740, L("Grand fragment de Soran'ruk (donjon d'Ombrecroc). Les 3 petits fragments sont dans les Profondeurs de Brassenoire",
        "Large Soran'ruk Fragment (Shadowfang Keep). The 3 small fragments are in Blackfathom Deeps"), C("WARLOCK")),
} } } } end)
ns:AddGuideSteps("BFD", function() return { groups = { { steps = {
    D(1740, L("3 fragments de Soran'ruk (acolytes du Crépuscule). Le grand fragment est au donjon d'Ombrecroc",
        "3 Soran'ruk Fragments (Twilight Acolytes). The large fragment is in Shadowfang Keep"), C("WARLOCK")),
} } } } end)

ns:AddGuideSteps("EXCAV", function() return { groups = { { steps = {
    D(95647, L("Trouver Ardin Grassman dans le site de fouilles", "Find Ardin Grassman in the Excavation Site"),
        AL({ targets = { "q46_ardin" } })),
} } } } end)

ns:AddGuideSteps("RFK", function() return {
    titles = { [94789] = L("L'appel de l'Air", "Call of Air"), [96136] = L("L'appel de l'Air", "Call of Air") },
    groups = {
        { before = 96264, steps = {
            A(94789, "q46_eldrun", AL(C("SHAMAN"))),
            T(94789, "q46_veyric", AL(C("SHAMAN"))),
        } },
        { before = 79360, steps = {
            A(96136, nil, H(C("SHAMAN", { doneBy = { 1531, 1532 },
                text = L("Votre maître chaman (Orgrimmar, Les Pitons-du-Tonnerre ou Mulgore)", "Your shaman trainer (Orgrimmar, Thunder Bluff or Mulgore)") }))),
            T(96136, "q46_prate", H(C("SHAMAN", { doneBy = { 1531, 1532 } }))),
        } },
        { steps = {
            D(1824, L("5 antennes frétillantes : silithides du Champ des géants", "5 Twitching Antennae: silithids of the Field of Giants"),
                H(C("WARRIOR", { spots = { { map = 1413, x = 45.0, y = 70.7 } } }))),
        } },
    },
} end)

ns:AddGuideSteps("SMLIB", function() return {
    titles = { [1947] = L("Voyage jusqu'au marécage", "Journey to the Marsh") },
    groups = {
        { before = 1949, steps = {
            A(1947, nil, C("MAGE", { text = L("Votre maître mage, en capitale", "Your mage trainer, in a capital city") })),
            T(1947, "tabetha", C("MAGE")),
        } },
        { steps = {
            D(1951, L("Livre « Rituels de puissance » (Bibliothèque)", "The book Rituals of Power (Library)"), C("MAGE")),
        } },
    },
} end)

ns:AddGuideSteps("SUNKEN", function() return { groups = { { steps = {
    D(629, L("Fragment de tablette : sous l'eau, au récif Infâme", "Tablet Shard: underwater, at the Vile Reef"),
        H({ spots = { { map = 1434, x = 24.8, y = 23.0 } } })),
} } } } end)

ns:AddGuideSteps("KROLDOK", function() return { groups = { { steps = {
    D(96771, L("Tuer Zalfan Moonshadow", "Slay Zalfan Moonshadow"), AL({ targets = { "q46_zalfan" } })),
} } } } end)

ns:AddGuideSteps("DME", function() return { groups = { { steps = {
    D(5526, L("Tuer Alzzin le Modeleur, prendre l'éclat de gangrevigne et le sceller dans le reliquaire de pureté",
        "Kill Alzzin the Wildshaper, take the Felvine shard and seal it in the Reliquary of Purity"), { targets = { "q46_alzzin" } }),
} } } } end)

ns:AddGuideSteps("LBRS", function() return { groups = { { steps = {
    D(4866, L("Se faire empoisonner par Matriarche Couveuse, puis revenir voir John avec le poison actif",
        "Get poisoned by Mother Smolderweb, then return to Ragged John while the poison is on you"), { targets = { "q46_smolderweb" } }),
} } } } end)

-- Tinkee's eggs: the rookery is in Upper Blackrock Spire
for _, key in ipairs({ "SCHOLO", "UBRS" }) do
    ns:AddGuideSteps(key, function() return { groups = { { steps = {
        D(4734, L("Utiliser le prototype sur un œuf de la colonie (sommet du Pic Rochenoire)",
            "Use the prototype on an egg of the Rookery (Upper Blackrock Spire)")),
    } } } } end)
end

ns:AddGuideSteps("UBRS", function() return {
    titles = { [5126] = L("Le récit de Lorax", "Lorax's Tale") },
    groups = {
        { before = 5127, steps = { A(5126, "ql_lorax"), T(5126, "ql_lorax") } },
        { steps = {
            D(5127, L("Goraluk Brisenclume : le tuer, utiliser la pique sur son corps et trouver la cuirasse runique non forgée",
                "Goraluk Anvilcrack: kill him, use the pike on his corpse and find the Unforged Rune Covered Breastplate"),
                { targets = { "q46_goraluk" } }),
        } },
    },
} end)

-- Dire Maul: the librams are only offered after Elven Legends
local ELVEN = function() return L("Dépouille de Telmius Dreamseeker (Athénée, Hache-tripes ouest)", "Remains of Telmius Dreamseeker (Athenaeum, Dire Maul West)") end
ns:AddGuideSteps("DMN", function() return {
    titles = { [7481] = L("Légendes elfiques", "Elven Legends"), [7482] = L("Légendes elfiques", "Elven Legends") },
    groups = { { before = 7483, steps = {
        A(7481, "n14373", H()), D(7481, ELVEN(), H()), T(7481, "n14373", H()),
        A(7482, "n14374", AL()), D(7482, ELVEN(), AL()), T(7482, "n14374", AL()),
    } } },
} end)
ns:AddGuideSteps("DMW", function() return {
    titles = { [7638] = L("Seigneur Grayson Shadowbreaker", "Lord Grayson Shadowbreaker") },
    groups = {
        { steps = { D(7481, ELVEN(), H()), D(7482, ELVEN(), AL()),
            D(5246, L("Écrits sacrés des Bien-nés : temple de Zin-Malor, en Azshara", "Sacred Highborne Writings: Temple of Zin-Malor, in Azshara"),
                AL({ spots = { { map = 1447, x = 41.5, y = 52.5 } } })) } },
        { before = 7637, steps = {
            A(7638, "qu_duthorian_rall", AL(C("PALADIN"))),
            T(7638, "qu_lord_grayson_shadowbreaker", AL(C("PALADIN"))),
        } },
    },
} end)
ns:AddGuideSteps("SCHOLO", function() return {
    titles = { [7638] = L("Seigneur Grayson Shadowbreaker", "Lord Grayson Shadowbreaker") },
    groups = { { before = 7637, steps = {
        A(7638, "qu_duthorian_rall", AL(C("PALADIN"))),
        T(7638, "qu_lord_grayson_shadowbreaker", AL(C("PALADIN"))),
    } } },
} end)

ns:AddGuideSteps("STRAT", function() return { groups = { { steps = {
    D(6136, L("Tuer Borelgore, au nord des Maleterres de l'est", "Kill Borelgore, in the north of the Eastern Plaguelands"),
        H({ targets = { "q46_borelgore" } })),
} } } } end)

-- Blackmaw Hold: start of the Ursolan chain, objective of Ogtinc's quest
ns:AddGuideSteps("NOIREG", function() return {
    titles = {
        [86746] = L("The Legashi Threat", "The Legashi Threat"), [86752] = L("Report to Rageroar", "Report to Rageroar"),
        [86791] = L("Missing Blackmaw Scouts", "Missing Blackmaw Scouts"),
    },
    groups = {
        { before = 86777, steps = {
            A(86746, "q46_ekkal"),
            D(86746, L("Tuer les satyres Legashi pour Ekkal", "Kill Legashi satyrs for Ekkal")),
            T(86746, "q46_ekkal"),
            A(86752, "q46_ekkal", { text = L("Ekkal, ruines d'Eldarath (réputation Neutre requise avec les Grumegueules)",
                "Ekkal, Ruins of Eldarath (requires Neutral with Timbermaw Hold)") }),
            T(86752, "q46_rageroar"),
            A(86791, "q46_rageroar"),
            T(86791, "q46_korsa"),
        } },
        { steps = {
            D(92069, L("Griffes du grand ours et défenses de l'Indompté", "Claws of the Great Bear and Tusks of the Unbroken")),
        } },
    },
} end)
