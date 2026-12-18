local _, ns = ...

-- Bosses and loot of this raid. Only IDs are stored: names, quality,
-- slots and icons are read from the game client at runtime.
-- Source: DungeonJournal 3.0.12 (Systems\Raids.lua).
ns:RegisterBosses("RAID_ONY", {
    bosses = {
        { name = "Onyxia", npc = 10184, level = "??",
          loot = { 228166, 278551, 228162, 17075, 17068, 228165, 17067, 279047, 278548, 278552, 278553, 278549, 279031, 279032, 279033, 278550, 17078, 18205, 18813, 17064, 18423, 17966, 18705, 21106, 21108 } },
    },
})
