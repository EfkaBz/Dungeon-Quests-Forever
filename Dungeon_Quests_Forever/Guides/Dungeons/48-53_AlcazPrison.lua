local _, ns = ...
local L = ns.L
local N = ns.NPCS
local A, T, D = ns.Accept, ns.TurnIn, ns.Do

-- ===================================================================
-- Alcaz Prison (48-53) - WoW Forever, Alcaz Island, Dustwallow Marsh
-- New Forever dungeon. Quests, chains, bosses and loot from
-- DungeonJournal 2.0.4 (Wowhead Forever and players, Nov 2026).
-- NPC IDs and places from the Forever quest database.
-- ===================================================================

-- NPCs (map = uiMapID; forever = coordinates from DungeonJournal, kept as they are)
N.ql_archmage_lan_dalock = { id = 20735, name = "Archmage Lan'dalock", map = 1416, x = 15.3, y = 73.9, forever = true }
N.ql_commander_folkar = { id = 260386, name = "Commander Folkar" }
N.ql_connery_trunk = { id = 0, name = "Connery's Trunk", map = 1436, x = 43.4, y = 67.8, forever = true }
N.ql_mason_connery = { id = 264770, name = "Mason Connery" }
N.ql_mathias_shaw = { id = 332, name = "Mathias Shaw", map = 1453, x = 78.3, y = 70.7, forever = true }
N.ql_nazeer_bloodpike = { id = 4791, name = "Nazeer Bloodpike", map = 1445, x = 35.2, y = 30.7, forever = true }
N.ql_perfumed_note = { id = 0, name = "Perfumed Note" }
N.ql_sergeant_ulka = { id = 260383, name = "Sergeant Ulka", map = 1445, x = 70.2, y = 18.8, forever = true }
N.ql_sully_tavern = { id = 260146, name = "Sully McCleary", map = 1445, x = 66.2, y = 45.1, forever = true } -- Theramore inn, first meeting
N.ql_sully_mccleary = { id = 260271, name = "Sully McCleary", map = 1445, x = 63.5, y = 42.3, forever = true }

ns:RegisterDungeon("ALCAZ", function() return {
    name = L("Prison d'Alcaz", "Alcaz Prison"),
    levels = "48-53",
    new = true, -- new in Forever
    icon = "Interface\\Icons\\INV_Misc_Key_14",
    entrance = { map = 1445, x = 75.3, y = 14.1 },
    titles = {
        [96772] = L("The Dragon's Journal", "The Dragon's Journal"),
        [95283] = L("The Missing Kor'kron", "The Missing Kor'kron"),
        [95284] = L("The Elite of the Elite", "The Elite of the Elite"),
        [95285] = L("Right Place, Wrong Time", "Right Place, Wrong Time"),
        [95309] = L("No Orc Left Behind", "No Orc Left Behind"),
        [95454] = L("The Honor of the Kor'kron", "The Honor of the Kor'kron"),
        [96369] = L("Bad News for Folkar", "Bad News for Folkar"),
        [95483] = L("Thrall Needs to Know", "Thrall Needs to Know"),
        [96334] = L("Blood Red Bandanas", "Blood Red Bandanas"),
        [96332] = L("A Little Payback", "A Little Payback"),
        [95194] = L("Our Man in Theramore", "Our Man in Theramore"),
        [95196] = L("Watch Yer Back", "Watch Yer Back"),
        [95198] = L("The Return of the King?", "The Return of the King?"),
        [95262] = L("The Secret Prison", "The Secret Prison"),
        [95263] = L("Somber News", "Somber News"),
        [96381] = L("A Bit of Wet Work", "A Bit of Wet Work"),
        [96335] = L("The Man in the Iron Chains", "The Man in the Iron Chains"),
        [96337] = L("More Valuable Than Gold", "More Valuable Than Gold"),
    },
    steps = {
        -- Quests to pick up before the dungeon (and their pre-quests)
        A(96772, "ql_archmage_lan_dalock", { faction = "Alliance" }),
        A(95283, "att_eitrigg", { faction = "Horde" }),
        T(95283, "ql_nazeer_bloodpike", { faction = "Horde" }),
        A(95284, "ql_nazeer_bloodpike", { faction = "Horde" }),
        D(95284, L("Retrouver les élites kor'krons disparus.", "Find the missing Kor'kron Elites."), { faction = "Horde", map = 1445, x = 36.0, y = 31.0 }),
        T(95284, "ql_sergeant_ulka", { faction = "Horde" }),
        A(95285, "ql_sergeant_ulka", { faction = "Horde" }),
        T(95285, "ql_sergeant_ulka", { faction = "Horde" }),
        A(95309, "ql_sergeant_ulka", { faction = "Horde" }),
        D(95309, L("Trouver le commandant Folkar dans la prison d'Alcaz.", "Find Commander Folkar inside Alcaz Prison."), { faction = "Horde", map = 1445, x = 70.2, y = 18.8 }),
        T(95309, "ql_commander_folkar", { faction = "Horde", text = L("Commandant Folkar, dans la prison d'Alcaz", "Commander Folkar, inside Alcaz Prison") }),
        A(95454, nil, { faction = "Horde", text = L("Commandant Folkar, dans la prison d'Alcaz", "Commander Folkar, inside Alcaz Prison") }),
        D(95454, L("Vaincre Blazeroar et chercher le roi Varian Wrynn dans la prison d'Alcaz.", "Look for King Varian Wrynn in Alcaz Prison."), { faction = "Horde" }),
        T(95454, "ql_perfumed_note", { faction = "Horde", text = L("Lettre parfumée (Perfumed Note), après Blazeroar, dans la prison d'Alcaz", "Perfumed Note, after Blazeroar, inside Alcaz Prison") }),
        A(96369, nil, { faction = "Horde", text = L("Lettre parfumée (Perfumed Note), après Blazeroar, dans la prison d'Alcaz", "Perfumed Note, after Blazeroar, inside Alcaz Prison") }),
        D(96369, L("Dire au commandant Folkar ce que vous avez trouvé.", "Tell Commander Folkar what you found."), { faction = "Horde" }),
        T(96369, "ql_commander_folkar", { faction = "Horde", text = L("Commandant Folkar, dans la prison d'Alcaz", "Commander Folkar, inside Alcaz Prison") }),
        A(95483, nil, { faction = "Horde", text = L("Commandant Folkar, dans la prison d'Alcaz", "Commander Folkar, inside Alcaz Prison") }),
        A(96334, "ql_sergeant_ulka", { faction = "Horde" }),
        A(96332, "ql_sergeant_ulka", { faction = "Horde" }),
        A(95194, "ql_mathias_shaw", { faction = "Alliance" }),
        T(95194, "ql_sully_tavern", { faction = "Alliance" }),
        A(95196, "ql_sully_tavern", { faction = "Alliance" }),
        T(95196, "ql_sully_mccleary", { faction = "Alliance" }),
        A(95198, "ql_sully_mccleary", { faction = "Alliance" }),
        D(95198, L("Utiliser le kit de déguisement du SI:7 pour espionner Jaina et ses proches à la tour des mages de Theramore.", "Use the SI:7 Disguise Kit to eavesdrop on Jaina and her inner circle at the Theramore Mage Tower."), { faction = "Alliance", map = 1445, x = 63.4, y = 42.4 }),
        T(95198, "ql_sully_mccleary", { faction = "Alliance" }),
        A(95262, "ql_sully_mccleary", { faction = "Alliance" }),
        D(95262, L("Découvrir ce qu'est devenu le roi de Hurlevent : vaincre Blazeroar et parler à Mason Connery, dans la prison d'Alcaz.", "Enter Alcaz Prison and learn what became of the King of Stormwind."), { faction = "Alliance", map = 1445, x = 63.5, y = 42.3 }),
        T(95262, "ql_perfumed_note", { faction = "Alliance", text = L("Lettre parfumée (Perfumed Note), après Blazeroar, dans la prison d'Alcaz", "Perfumed Note, after Blazeroar, inside Alcaz Prison") }),
        A(95263, "ql_perfumed_note", { faction = "Alliance", text = L("Lettre parfumée (Perfumed Note), après Blazeroar, dans la prison d'Alcaz", "Perfumed Note, after Blazeroar, inside Alcaz Prison") }),
        A(96381, "ql_sully_mccleary", { faction = "Alliance" }),
        A(96335, nil, { text = L("Mason Connery, l'homme aux chaînes de fer, dans la prison d'Alcaz", "Mason Connery, the man in iron chains, inside Alcaz Prison") }),
        D(96335, L("Prendre la clé des fers d'Alcaz sur The Questioner, dans la prison d'Alcaz.", "Recover the Alcaz Shackle Key from The Questioner in Alcaz Prison.")),
        T(96335, "ql_mason_connery", { text = L("Mason Connery, dans la prison d'Alcaz", "Mason Connery, inside Alcaz Prison") }),
        A(96337, nil, { text = L("Mason Connery, dans la prison d'Alcaz, une fois libéré", "Mason Connery, inside Alcaz Prison, once you free him") }),
        -- Inside the dungeon
        D(96772, L("Récupérer le journal de Zarla au fond de la prison d'Alcaz.", "Recover Zarla's Journal from the depths of Alcaz Prison."), { faction = "Alliance" }),
        D(95483, L("Rapporter à Thrall, à Orgrimmar, ce qu'est devenu Varian Wrynn.", "Bring word of Varian Wrynn's fate to Thrall in Orgrimmar."), { faction = "Horde" }),
        D(96334, L("Prendre 8 bandanas rouge sang sur les gardes humains de la prison d'Alcaz.", "Enter Alcaz Prison and collect 8 Blood Red Bandanas from the human guards there."), { faction = "Horde" }),
        D(96332, L("Prison d'Alcaz : tuer 15 soldats et 8 enchanteresses Strashaz, et prendre la tête de Tidemistress Ca'zass pour le sergent Ulka.", "Enter the Alcaz Prison and slay 15 Strashaz Soldiers, 8 Strashaz Enchantresses, and bring the head of Tidemistress Ca'zass to Sergeant Ulka."), { faction = "Horde" }),
        D(96381, L("Prison d'Alcaz : tuer 15 soldats et 8 enchanteresses Strashaz, et prendre la tête de Tidemistress Ca'zass pour Sully McCleary.", "Enter the Alcaz Prison and slay 15 Strashaz Soldiers, 8 Strashaz Enchantresses, and bring the head of Tidemistress Ca'zass to Sully McCleary."), { faction = "Alliance" }),
        D(96337, L("Suivre la note de Mason Connery jusqu'à son trésor : une malle en Marche de l'Ouest (43.4, 67.9).", "Use the note provided by Mason Connery to find his hidden treasure.")),
        -- Turn-ins
        T(96772, "ql_archmage_lan_dalock", { faction = "Alliance" }),
        T(95483, "n4949", { faction = "Horde" }),
        T(96334, "att_eitrigg", { faction = "Horde" }),
        T(96332, "ql_sergeant_ulka", { faction = "Horde" }),
        T(95263, "ql_sully_mccleary", { faction = "Alliance" }),
        T(96381, "ql_sully_mccleary", { faction = "Alliance" }),
        T(96337, "ql_connery_trunk"),
    },
} end)
