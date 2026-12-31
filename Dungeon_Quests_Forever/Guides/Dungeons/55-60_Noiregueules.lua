local _, ns = ...
local L = ns.L
local N = ns.NPCS
local A, T, D = ns.Accept, ns.TurnIn, ns.Do

-- ===================================================================
-- Blackmaw Hold (55-60) - WoW Forever, Azshara
-- New Forever dungeon. Quests, chains, bosses and loot from
-- DungeonJournal 2.0.4 (Wowhead Forever and players, Nov 2026).
-- NPCs with id = 0 are unknown: their coordinates come from the journal. The others
-- (givers, Ursolan) come from the Forever quest database.
-- ===================================================================

-- NPCs (map = uiMapID; forever = coordinates from DungeonJournal, kept as they are)
N.ql_ekkal = { id = 235903, name = "Ekkal", map = 1447, x = 42, y = 38.9, forever = true }
N.ql_gatekeeper_rageroar = { id = 236573, name = "Gatekeeper Rageroar", map = 1447, x = 42.3, y = 20.1, forever = true }
N.ql_jediga = { id = 8587, name = "Jediga", map = 1447, x = 22.5, y = 51.4, forever = true }
N.ql_lorekeeper_nok = { id = 249853, name = "Lorekeeper Nok", map = 1447, x = 41.3, y = 20.1, forever = true }
N.ql_truesong = { id = 239822, name = "Commander Truesong", map = 1447, x = 11.8, y = 78.4, forever = true }
N.ql_timear = { id = 31439, name = "Archmage Timear", map = 1416, x = 15.4, y = 74.1, forever = true }
N.ql_muln = { id = 259118, name = "Muln Earthfury", map = 1412, x = 33.4, y = 22.6, forever = true }
N.ql_unele = { id = 249855, name = "Unele", map = 1447, x = 43.2, y = 18.1, forever = true }
N.ql_lasher = { id = 249717, name = "Flesh-Eating Lasher" } -- inside Blackmaw Hold

ns:RegisterDungeon("NOIREG", function() return {
    name = L("Repaire des Noiregueules", "Blackmaw Hold"),
    levels = "55-60",
    new = true, -- new in Forever
    icon = "Interface\\Icons\\INV_Misc_MonsterClaw_04",
    entrance = { map = 1447, x = 38.6, y = 33.2 },
    titles = {
        [92346] = L("Beneath Nordrassil", "Beneath Nordrassil"),
        [92343] = L("Get to the Roots of It", "Get to the Roots of It"),
        [92345] = L("Beneath Nordrassil", "Beneath Nordrassil"),
        [92344] = L("Get to the Roots of It", "Get to the Roots of It"),
        [97173] = L("Blackmaw Magic", "Blackmaw Magic"),
        [97198] = L("Blackmaw Magic", "Blackmaw Magic"),
        [92069] = L("Claws That Rend, Tusks that Gore", "Claws That Rend, Tusks that Gore"),
        [92070] = L("A Lost Memento", "A Lost Memento"),
        [97327] = L("Blackmaw Pouches", "Blackmaw Pouches"),
        [92066] = L("The Twin Bears", "The Twin Bears"),
        [92065] = L("Blackmaw Reclamation", "Blackmaw Reclamation"),
        [96246] = L("Blackmaw Pouches", "Blackmaw Pouches"),
        [92067] = L("Feeding Time!", "Feeding Time!"),
    },
    steps = {
        -- Quests to pick up before the dungeon (and their pre-quests)
        A(92346, "ql_jediga", { faction = "Horde" }),
        T(92346, "nara", { faction = "Horde" }),
        A(92343, "nara", { faction = "Horde" }),
        A(92345, "ql_truesong", { faction = "Alliance" }),
        T(92345, "mathrengyl", { faction = "Alliance" }),
        A(92344, "mathrengyl", { faction = "Alliance" }),
        A(97173, "ql_timear", { faction = "Alliance" }),
        A(97198, "ql_muln", { faction = "Horde" }),
        A(92069, "qu_ogtinc"),
        A(92070, nil, { onlyIfStarted = true, text = L("Objet qui lance la quête : Feathered Charm Necklace, butin du repaire des Noiregueules", "Item start: Feathered Charm Necklace, looted in Blackmaw Hold") }),
        A(97327, "ql_ekkal"),
        A(92066, "ql_lorekeeper_nok"),
        A(92065, "ql_gatekeeper_rageroar"),
        A(96246, "ql_ekkal"),
        A(92067, "ql_lasher"),
        -- Inside the dungeon
        D(92343, L("Ramasser 10 Nordrassil Root Caps dans le repaire des Noiregueules.", "Collect 10 Nordrassil Root Caps in Blackmaw Hold."), { faction = "Horde" }),
        D(92344, L("Ramasser 10 Nordrassil Root Caps dans le repaire des Noiregueules.", "Collect 10 Nordrassil Root Caps in Blackmaw Hold."), { faction = "Alliance" }),
        D(97173, L("Prendre un totem rituel Noiregueule sur Elder Shaman Bloodmane, dans le repaire des Noiregueules.", "Obtain a Blackmaw Ritual Totem from Elder Shaman Bloodmane in Blackmaw Hold."), { faction = "Alliance" }),
        D(97198, L("Prendre un totem rituel Noiregueule sur Elder Shaman Bloodmane, dans le repaire des Noiregueules.", "Obtain a Blackmaw Ritual Totem from Elder Shaman Bloodmane in Blackmaw Hold."), { faction = "Horde" }),
        D(92070, L("Retrouver à qui appartient le Feathered Charm Necklace.", "Find the owner of the Feathered Charm Necklace.")),
        D(97327, L("Récupérer 5 bourses Noiregueules dans le donjon pour Ekkal, aux ruines d'Eldarath, en Azshara.", "Enter Blackmaw Hold and recover 5 Blackmaw Pouches for Ekkal at the Ruins of Eldarath in Azshara.")),
        D(92066, L("Trouver le totem d'Ursoc et le totem d'Ursol dans le donjon, puis les rapporter à Lorekeeper Nok, à Ursolan.", "Find the Totem of Ursoc and the Totem of Ursol inside Blackmaw Hold. Then, return them to Lorekeeper Nok at Ursolan.")),
        D(92065, L("Rapporter la tête de Varrox Bleakhoof à Gatekeeper Rageroar, à Ursolan.", "Bring Varrox Bleakhoof's Head to Gatekeeper Rageroar at Ursolan.")),
        D(96246, L("Récupérer 5 bourses Noiregueules dans le donjon pour Ekkal, aux ruines d'Eldarath, en Azshara.", "Enter Blackmaw Hold and recover 5 Blackmaw Pouches for Ekkal at the Ruins of Eldarath in Azshara.")),
        D(92067, L("Apporter de la chair souillée par la gangrène.", "Bring Fel-Tainted Flesh.")),
        -- Turn-ins
        T(92343, "nara", { faction = "Horde" }),
        T(92344, "mathrengyl", { faction = "Alliance" }),
        T(97173, "ql_timear", { faction = "Alliance" }),
        T(97198, "ql_muln", { faction = "Horde" }),
        T(92069, "qu_ogtinc"),
        T(92070, "ql_unele"),
        T(97327, "ql_ekkal"),
        T(92066, "ql_lorekeeper_nok"),
        T(92065, "ql_gatekeeper_rageroar"),
        T(96246, "ql_ekkal"),
        T(92067, "ql_lasher"),
    },
} end)
