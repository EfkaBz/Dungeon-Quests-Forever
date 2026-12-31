local _, ns = ...
local L = ns.L
local N = ns.NPCS
local Accept, TurnIn, Do = ns.Accept, ns.TurnIn, ns.Do

-- ===================================================================
-- Weekly PvP quests "Field of Honor" (season journey, level 60): Wizzik
-- Dustfizz, Gadgetzan. One more quest opens each week, in order; the missed
-- weeks stay available. A different quest each week, done once:
-- the ones turned in by the character stay checked (not in ns.REPEATABLE).
-- Quest IDs and objectives: Wowhead (96912 to 96920). Week 10 (96921) is only
-- listed on warcraftdb: last quest, in Gadgetzan, opens after week 9
-- (2026-12-29). TODO: its objective, not published yet.
-- ===================================================================

N.wk_wizzik = { id = 267525, name = "Wizzik Dustfizz", map = 1446, x = 51.8, y = 27.2, forever = true }

local ARENA = { { map = 1434, x = 30.5, y = 47.9 } } -- Battle Ring, Gurubashi Arena

ns:RegisterDungeon("WEEKLYPVP", function()
    local WEEKS = {
        { 96912, L("Gagner 10 duels", "Win 10 duels") },
        { 96913, L("Terminer 3 batailles du goulet des Chanteguerres", "Complete 3 Warsong Gulch battles") },
        { 96914, L("Tuer 25 joueurs ennemis dans le goulet des Chanteguerres", "Kill 25 enemy players in Warsong Gulch") },
        { 96915, L("Terminer 3 batailles du bassin d'Arathi (+1 point d'héritage)", "Complete 3 Arathi Basin battles (+1 Legacy Point)") },
        { 96916, L("Tuer 25 joueurs ennemis dans le bassin d'Arathi", "Kill 25 enemy players in Arathi Basin") },
        { 96917, L("Terminer 3 batailles des Darkspear Islands", "Complete 3 Darkspear Islands battles") },
        { 96918, L("Tuer 25 joueurs ennemis dans les Darkspear Islands (+1 point d'héritage)", "Kill 25 enemy players in Darkspear Islands (+1 Legacy Point)") },
        { 96919, L("Tuer 25 joueurs dans l'arène des Gurubashi (Strangleronce), sur le sol de l'arène. Les joueurs de votre faction comptent aussi",
            "Kill 25 players in the Battle Ring of Gurubashi Arena (Stranglethorn Vale). Players of your own faction count too"), ARENA },
        { 96920, L("Tuer 200 joueurs dans la vallée d'Alterac", "Kill 200 players in Alterac Valley") },
        { 96921, L("Dernière quête de la série, prévue début janvier 2027 (+1 point d'héritage) : suivre l'objectif du journal de quêtes",
            "Last quest of the series, expected in early January 2027 (+1 Legacy Point): follow the objective of the quest log") },
    }

    local steps, titles = {}, {}
    ns.QUEST_LEVELS = ns.QUEST_LEVELS or {}
    ns.QUEST_PREVIOUS = ns.QUEST_PREVIOUS or {}
    for i, w in ipairs(WEEKS) do
        local id = w[1]
        titles[id] = ("Field of Honor: Week %d"):format(i)
        ns.QUEST_LEVELS[id] = ns.QUEST_LEVELS[id] or { 60, 60 }
        if i > 1 then ns.QUEST_PREVIOUS[id] = ns.QUEST_PREVIOUS[id] or WEEKS[i - 1][1] end
        steps[#steps + 1] = Accept(id, "wk_wizzik", { text = L("Une nouvelle quête s'ouvre chaque semaine, dans l'ordre",
            "A new quest opens each week, in order") })
        steps[#steps + 1] = Do(id, w[2], { spots = w[3] })
        steps[#steps + 1] = TurnIn(id, "wk_wizzik")
    end

    return {
        name = L("PvP : quêtes de la semaine", "PvP: weekly quests"),
        levels = "60",
        overworld = true,
        new = true,
        icon = "Interface\\Icons\\INV_BannerPVP_02",
        entrance = { map = N.wk_wizzik.map, x = N.wk_wizzik.x, y = N.wk_wizzik.y },
        titles = titles,
        steps = steps,
    }
end)
