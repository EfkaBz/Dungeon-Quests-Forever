local _, ns = ...
local R = {}
ns.GuideOrder = R

----------------------------------------------------------------------
-- Guide order. The guide files list their steps by kind (pre-quests,
-- pick-ups, dungeon, turn-ins) and the quest updates add whole quests at
-- the end. Every dungeon guide is put back in the order a player would follow:
--   phase 0  before the dungeon: pre-quests and pick-ups
--   phase 1  in the dungeon: quest objectives in boss order
--   phase 2  after the dungeon: turn-ins and follow-ups
--   phase 3+ a second run (quests that can only be taken after the first one)
-- The order itself is in Data\GuideRoutes.lua: computed offline with the real
-- quest prerequisites, NPC positions and travel times (R.Route below). Guides
-- without a computed order fall back on R.Organize's own sort: zone by zone.
-- Quests owned by another guide (Data\GuidePlan.lua, "x") are left out;
-- breadcrumbs, follow-ups and long attunement-like chains become optional:
-- skipped until the player starts them.
-- Step uids do not change: the checks saved per step stay on the right steps.
----------------------------------------------------------------------

-- uiMapID -> continent (1 Kalimdor, 2 Eastern Kingdoms); other maps (Forever
-- zones) only match themselves
local CONTINENT = {}
for _, id in ipairs({ 1411, 1412, 1413, 1414, 1454, 1456, 1457 }) do CONTINENT[id] = 1 end
for id = 1438, 1452 do CONTINENT[id] = 1 end
for id = 1415, 1437 do CONTINENT[id] = 2 end
for _, id in ipairs({ 1453, 1455, 1458 }) do CONTINENT[id] = 2 end

-- a main quest with this many pre-quests or more is an optional chain
local LONG_CHAIN = 8

local INSIDE = "in"

local function Role(plan, q)
    local r = plan[q]
    if type(r) == "number" then return "p", r end
    return r
end

local function NpcMap(key)
    local n = key and ns.NPCS[key]
    if n then return n.map or INSIDE end
end

-- where the step is done: a uiMapID, INSIDE, or nil (unknown: same place as
-- the step before it in the quest)
local function StepLoc(s, role)
    if s.map then return s.map end
    if s.npcKey then return NpcMap(s.npcKey) end
    local outside, inside
    for _, k in ipairs(s.targets or {}) do
        local n = ns.NPCS[k]
        if n then
            if n.map then outside = outside or n.map else inside = true end
        end
    end
    if inside then return INSIDE end
    if outside then return outside end
    if not s.quest or s.quest == 0 then return end
    -- objectives and quest objects of the dungeon quests are inside (pre-quests
    -- are done in the world: same place as their other steps)
    if role ~= "p" then
        if s.type == "do" or not s.npcKey then return INSIDE end
    end
end

-- boss order of a step done inside (0 = no boss: trash, NPCs met on the way)
local function BossIndex(d, s)
    local bosses = d.bossInfo and d.bossInfo.bosses
    if not bosses then return 0 end
    local best
    local function Check(key)
        local n = key and ns.NPCS[key]
        if not n then return end
        for i, b in ipairs(bosses) do
            if (n.id and b.npc == n.id) or (n.name and b.name == n.name) then
                if not best or i < best then best = i end
                return
            end
        end
    end
    for _, k in ipairs(s.targets or {}) do Check(k) end
    Check(s.npcKey)
    return best or 0
end

local function Visible(s, faction, class)
    return (not s.faction or s.faction == faction) and (not s.class or s.class == class)
end

----------------------------------------------------------------------
-- Computed order (Data\GuideRoutes.lua)
----------------------------------------------------------------------
local KIND = { a = "accept", t = "turnin", d = "do", k = "talk" }

-- "a155.1" -> "accept:155:1" (step added by an update); "12" -> 12 (guide file)
local function Uid(token)
    local kind, q, n = token:match("^(%a)(%d+)%.(%d+)$")
    if kind then return KIND[kind] .. ":" .. q .. ":" .. n end
    return tonumber(token) or token
end

-- places the guide files do not have, or that are wrong on the Forever maps
local function ApplyPlaces(route, src, faction)
    if not route.at then return end
    local byUid = {}
    for _, s in ipairs(src) do byUid[s.uid] = s end
    for token, p in pairs(route.at) do
        local s = byUid[Uid(token)]
        if p[faction] or p.Alliance or p.Horde then p = p[faction] end
        if s and p then
            s.map, s.x, s.y = p[1], p[2], p[3]
            if #p > 3 then -- several camps, or a trainer in each capital
                s.spots = {}
                for i = 1, #p, 3 do s.spots[#s.spots + 1] = { map = p[i], x = p[i + 1], y = p[i + 2] } end
            end
        end
    end
end

-- Puts d.steps in the computed order; returns false when the guide has none
function R.Route(d, faction, class)
    local route = ns.GUIDE_ROUTES and ns.GUIDE_ROUTES[d.key]
    if not route or not route[faction] then return false end
    local plan = (ns.GUIDE_PLAN and ns.GUIDE_PLAN[d.key]) or {}
    local src = d.rawSteps
    ApplyPlaces(route, src, faction)

    local rank, phaseOf, n, phase = {}, {}, 0, 0
    for token in route[faction]:gmatch("%S+") do
        local p = token:match("^@(%d+)$")
        if p then phase = tonumber(p)
        else
            local uid = Uid(token)
            n = n + 1
            rank[uid], phaseOf[uid] = n, phase
        end
    end

    local groupOf = {}
    for _, g in ipairs(route.opt or {}) do
        for _, q in ipairs(g) do groupOf[q] = g end
    end

    local out, hidden, unknown = {}, {}, {}
    for i, s in ipairs(src) do
        s.order = i
        s.phase, s.optGroup, s.routeOptional, s.needQuests, s.needAny = nil, nil, nil, nil, nil
        if plan[s.quest] ~= "x" then
            if not Visible(s, faction, class) then
                hidden[#hidden + 1] = s
            else
                local g = groupOf[s.quest]
                if g then s.routeOptional, s.optGroup = true, g end
                local need = route.need and route.need[s.quest]
                if need and s.type == "accept" then
                    if need.all then
                        s.needQuests = {}
                        for _, q in ipairs(need.all) do s.needQuests[q] = true end
                    end
                    s.needAny = need.any
                end
                if rank[s.uid] then
                    s.phase = phaseOf[s.uid]
                    out[#out + 1] = s
                else
                    unknown[#unknown + 1] = s
                end
            end
        end
    end
    table.sort(out, function(a, b) return rank[a.uid] < rank[b.uid] end)

    -- steps added to a guide after its order was computed: after the previous
    -- step of their quest, else at the end of the pick-ups / of the guide
    for _, s in ipairs(unknown) do
        local at
        for i, o in ipairs(out) do
            if o.quest == s.quest and (s.quest or 0) > 0 and (o.order < s.order or s.type == "turnin") then at = i end
        end
        if not at then
            at = #out
            if s.type == "accept" then
                at = 0
                for i, o in ipairs(out) do if o.phase == 0 then at = i end end
            end
        end
        s.phase = out[at] and out[at].phase or 0
        if s.type == "turnin" and s.phase % 2 == 1 and NpcMap(s.npcKey) ~= INSIDE then s.phase = s.phase + 1 end
        table.insert(out, at + 1, s)
    end

    for _, s in ipairs(hidden) do out[#out + 1] = s end
    d.steps = out
    return true
end

-- Turn-ins that wait after a run: only quests with something to do inside
-- (a quest finished in the world must not end the pick-ups)
local function MarkRunTurnIns(d)
    local inside, work = {}, {}
    for _, s in ipairs(d.steps) do
        if s.phase and s.phase % 2 == 1 and (s.quest or 0) > 0 then
            inside[s.quest] = math.max(inside[s.quest] or 0, s.phase)
            if s.type == "do" then work[s.quest] = true end
        end
    end
    for _, s in ipairs(d.steps) do
        local last = inside[s.quest]
        s.runQuest = work[s.quest] -- has an objective in the dungeon
        s.runTurnIn = s.type == "turnin" and s.phase and s.phase >= 2 and last and true or nil
        -- to hand in right after the run that completes the quest
        s.nextTurnIn = s.runTurnIn and s.phase == last + 1 or nil
    end
end

function R.Organize(d)
    if d.overworld or d.attunement or d.raid or d.comingSoon or not d.steps or not d.steps[1] then return end
    local faction = UnitFactionGroup("player")
    local _, class = UnitClass("player")
    if not faction then return end
    local sig = faction .. ":" .. (class or "")
    if d.routeFor == sig then return end
    d.routeFor = sig
    if not d.rawSteps then
        d.rawSteps = {}
        for i, s in ipairs(d.steps) do d.rawSteps[i] = s end
    end
    if R.Route(d, faction, class) then MarkRunTurnIns(d) return end
    local plan = (ns.GUIDE_PLAN and ns.GUIDE_PLAN[d.key]) or {}
    local src = d.rawSteps

    -- 1. steps kept, by quest (quest 0 = item steps, one chain)
    local vis, hidden, byQuest = {}, {}, {}
    for i, s in ipairs(src) do
        s.order = i
        s.phase, s.optGroup, s.routeOptional, s.needQuests = nil, nil, nil, nil
        if Role(plan, s.quest) ~= "x" then
            if Visible(s, faction, class) then
                vis[#vis + 1] = s
                local q = s.quest or 0
                byQuest[q] = byQuest[q] or {}
                table.insert(byQuest[q], s)
            else
                hidden[#hidden + 1] = s
            end
        end
    end

    -- 2. dependencies: previous step of the same quest; the accept of a quest
    -- needs the turn-in written just before it (chains) and its pre-quests
    local preds = {}
    for _, s in ipairs(vis) do preds[s] = {} end
    for _, list in pairs(byQuest) do
        for i = 2, #list do table.insert(preds[list[i]], list[i - 1]) end
    end
    local function LastOf(q)
        local list = byQuest[q]
        return list and list[#list]
    end
    local needs = {} -- quest -> { quest = true } (for the optional chains)
    local function Need(q2, q1, step)
        if not q1 or q1 == q2 or not byQuest[q1] or not byQuest[q2] then return end
        -- an optional introduction must not hold the quest it leads to
        if Role(plan, q1) == "i" and Role(plan, q2) ~= "i" then return end
        step = step or byQuest[q2][1]
        if not preds[step] then return end
        table.insert(preds[step], LastOf(q1))
        needs[q2] = needs[q2] or {}
        needs[q2][q1] = true
        if step.type == "accept" and (q1 or 0) > 0 then
            step.needQuests = step.needQuests or {}
            step.needQuests[q1] = true
        end
    end
    for i = 2, #src do
        local s, prev = src[i], src[i - 1]
        -- the NPC who takes a quest gives the next one (quests added by the
        -- updates are written after the turn-ins: no link with those)
        if s.type == "accept" and prev.type == "turnin" and (s.quest or 0) > 0 and (prev.quest or 0) > 0
            and s.npcKey and s.npcKey == prev.npcKey then
            Need(s.quest, prev.quest, s)
        end
    end
    -- a step that names the quest it follows (`after = questID`)
    for _, s in ipairs(vis) do
        if s.after then Need(s.quest, s.after, s) end
    end
    for q in pairs(byQuest) do
        local role, main = Role(plan, q)
        if role == "p" then
            -- the accept of the dungeon quest (else its first step)
            local target
            for _, s in ipairs(byQuest[main] or {}) do
                if s.type == "accept" then target = s break end
            end
            Need(main, q, target)
        end
    end

    -- 3. place of each step (unknown = same as the step before it in its quest)
    local loc = {}
    for q, list in pairs(byQuest) do
        local role = Role(plan, q)
        local last
        for _, s in ipairs(list) do
            local l = StepLoc(s, role)
            if l == nil then l = last end
            loc[s], last = l, l
        end
        -- first steps with no place: take the next known one
        local nextLoc
        for i = #list, 1, -1 do
            if loc[list[i]] ~= nil then nextLoc = loc[list[i]] else loc[list[i]] = nextLoc end
        end
    end

    -- 4. phases (preds always come first in the raw list or are pre-quests:
    -- computed recursively with a guard against loops in odd data)
    local busy = {}
    local function Phase(s)
        if s.phase then return s.phase end
        if busy[s] then return 0 end
        busy[s] = true
        local base = 0
        for _, p in ipairs(preds[s]) do base = math.max(base, Phase(p)) end
        local inside = loc[s] == INSIDE
        if inside and base % 2 == 0 then base = base + 1
        elseif not inside and base % 2 == 1 then base = base + 1 end
        s.phase = base
        busy[s] = nil
        return base
    end
    local maxPhase = 0
    for _, s in ipairs(vis) do maxPhase = math.max(maxPhase, Phase(s)) end

    -- 5. order: phase by phase; outside, zone by zone (same zone, then same
    -- continent, then the guide's own order); inside, by boss
    local placed, out = {}, {}
    -- start in the zone with the most things to do before the dungeon (the
    -- quest hub), else at the entrance
    local here = d.entrance and d.entrance.map
    local count, most = {}, 0
    for _, s in ipairs(vis) do
        local l = loc[s]
        if s.phase == 0 and type(l) == "number" then
            count[l] = (count[l] or 0) + 1
            if count[l] > most then here, most = l, count[l] end
        end
    end
    for phase = 0, maxPhase do
        local todo = {}
        for _, s in ipairs(vis) do if s.phase == phase then todo[#todo + 1] = s end end
        local inside = phase % 2 == 1
        if phase > 0 and not inside then here = (d.entrance and d.entrance.map) or here end
        local remaining = #todo
        while remaining > 0 do
            local best, bestKey
            for _, s in ipairs(todo) do
                if not placed[s] then
                    local ready = true
                    for _, p in ipairs(preds[s]) do
                        if not placed[p] and p.phase <= phase then ready = false break end
                    end
                    if ready then
                        local key
                        if inside then
                            key = BossIndex(d, s) * 10000 + s.order
                        else
                            local l = loc[s]
                            local rank = 2
                            if l == nil or l == here then rank = 0
                            elseif CONTINENT[l] and CONTINENT[l] == CONTINENT[here] then rank = 1 end
                            key = rank * 10000 + s.order
                        end
                        if not bestKey or key < bestKey then best, bestKey = s, key end
                    end
                end
            end
            if not best then -- loop in the data: take the guide's own order
                for _, s in ipairs(todo) do if not placed[s] then best = s break end end
            end
            placed[best] = true
            out[#out + 1] = best
            remaining = remaining - 1
            if not inside and type(loc[best]) == "number" then here = loc[best] end
        end
    end

    -- 6. optional quests: breadcrumbs, follow-ups, long chains. A chain is
    -- one group: starting any quest of it shows the whole chain.
    local optional = {}
    local preCount = {}
    for q in pairs(byQuest) do
        local role, main = Role(plan, q)
        if role == "i" or role == "o" then optional[q] = true end
        if role == "p" and byQuest[main] then preCount[main] = (preCount[main] or 0) + 1 end
    end
    for main, n in pairs(preCount) do
        if n >= LONG_CHAIN then
            optional[main] = true
            for q in pairs(byQuest) do
                local role, m = Role(plan, q)
                if role == "p" and m == main then optional[q] = true end
            end
        end
    end
    -- groups: optional quests linked by a chain
    local parent = {}
    local function Find(q)
        while parent[q] and parent[q] ~= q do q = parent[q] end
        return q
    end
    for q in pairs(optional) do parent[q] = q end
    for q2, list in pairs(needs) do
        for q1 in pairs(list) do
            if optional[q1] and optional[q2] then parent[Find(q1)] = Find(q2) end
        end
    end
    local groups = {}
    for q in pairs(optional) do
        local root = Find(q)
        groups[root] = groups[root] or {}
        table.insert(groups[root], q)
    end
    for q in pairs(optional) do
        for _, s in ipairs(byQuest[q]) do
            s.routeOptional = true
            s.optGroup = groups[Find(q)]
        end
    end

    for _, s in ipairs(hidden) do out[#out + 1] = s end
    d.steps = out
    MarkRunTurnIns(d)
end

-- The player is inside this guide's dungeon (wings sharing one instance count)
function R.InDungeon(d)
    local key = ns.InstanceDungeon and ns.InstanceDungeon()
    if not key then return false end
    if key == d.key then return true end
    local other = ns.dungeons[key]
    return other and other.bossInfo and d.bossInfo and other.bossInfo.instance
        and other.bossInfo.instance == d.bossInfo.instance or false
end
