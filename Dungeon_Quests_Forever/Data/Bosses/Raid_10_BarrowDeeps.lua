local _, ns = ...

-- Bosses and loot of this raid. Only IDs are stored: names, quality,
-- slots and icons are read from the game client at runtime.
-- Source: DungeonJournal 3.0.12 (Systems\Raids.lua).
ns:RegisterBosses("RAID_BARROW", {
    bosses = {
        { name = "Chillhowl", npc = 259867, level = "??",
          loot = { 278555, 278666, 278615, 278607, 278616, 278611, 278656, 278657, 279493, 18204, 277172 } },
        { name = "Elder Tangleclaw", npc = 259904, level = "??",
          loot = { 278669, 278668, 278963, 278947, 278958, 278959, 279497, 278960, 278961, 278962, 277175 } },
        { name = "Khalith the Dreadspinner", npc = 259902, level = "??",
          loot = { 278664, 278659, 278934, 278936, 278660, 278935, 278942, 278938, 279496, 278939, 277174 } },
        { name = "Well of Sorrow", npc = 259866, level = "??",
          loot = { 278661, 278667, 278928, 279495, 278929, 278930, 278931, 278932, 278933, 278927, 277178 } },
        { name = "Amethrax", npc = 259907, level = "??",
          loot = { 278614, 278658, 278662, 278663, 278914, 279494, 278918, 278919, 278920, 278921, 277179 } },
        { name = "Del'lynar Songwood", npc = 259911, level = "??", needItem = 277136,
          loot = { 278671, 278665, 278940, 278941, 278943, 278937, 278945, 278975 } },
        { name = "Ravus and Darlissa", npc = { 259905, 259906 }, level = "??", needItem = 277136,
          loot = { 278670, 278969, 278964, 278556, 278965, 278967, 278916, 279034, 279035, 279036, 279498 } },
        { name = "Sonya Darkhallow", npc = 278397, level = "??", needItem = 277136,
          loot = { 269027, 278957, 278976, 278977, 278944, 279037, 279038, 279039, 278981 } },
        { name = "Umbrinoth", npc = 259913, level = "??", optional = true, needItem = 277136,
          loot = { 278985, 278946, 278923, 278608, 278924, 278988, 278951, 278913 } },
    },
    trash = { 278991, 278992, 279511, 279512, 275985, 279302, 279304, 279321, 279314, 279295, 279298, 279301, 279307, 279308, 279309, 279310, 279311, 279319, 279322, 279300, 279297, 279317, 279305, 279303, 279316, 279318, 18291 },
})
