local _, ns = ...
local P = {}
ns.Progress = P

-- turned in, as flagged by the server (also used by Core\Attunements.lua)
local function Flagged(q)
    if C_QuestLog and C_QuestLog.IsQuestFlaggedCompleted then
        return C_QuestLog.IsQuestFlaggedCompleted(q)
    end
    return IsQuestFlaggedCompleted and IsQuestFlaggedCompleted(q)
end
P.Flagged = Flagged

----------------------------------------------------------------------
-- Finding a guide quest in the quest log
-- 1. by its ID, with every API (the old GetQuestLogIndexByID misses the
--    quests under a collapsed header, so the whole log is read too);
-- 2. else by its title: the quest in the log may have another ID than the
--    guide (Forever IDs, class or faction variants). The real ID is kept
--    (DQF_DB.questAlias) so accept, objectives and turn-in all use it.
--    A log quest that is itself a step of the player's guides is never
--    borrowed (chains whose quests share one title, e.g. Defias Brotherhood).
----------------------------------------------------------------------
local function Try(fn, ...)
    if not fn then return end
    local ok, a = pcall(fn, ...)
    if ok then return a end
end

local function Norm(s)
    if type(s) ~= "string" then return end
    s = s:lower():gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("[%p%s]", "")
    return s ~= "" and s or nil
end

-- every quest of the log: { {index, id, title, norm}, ... } (read once per frame)
local logList, logStamp
local function ScanLog()
    local now = GetTime()
    if logList and logStamp == now then return logList end
    local t = {}
    if C_QuestLog and C_QuestLog.GetNumQuestLogEntries and C_QuestLog.GetInfo then
        for i = 1, Try(C_QuestLog.GetNumQuestLogEntries) or 0 do
            local info = Try(C_QuestLog.GetInfo, i)
            if info and not info.isHeader and info.questID and info.questID > 0 then
                t[#t + 1] = { index = i, id = info.questID, title = info.title, norm = Norm(info.title) }
            end
        end
    end
    if #t == 0 and GetNumQuestLogEntries and GetQuestLogTitle then
        for i = 1, (GetNumQuestLogEntries()) or 0 do
            local title, _, _, isHeader, _, _, _, id = GetQuestLogTitle(i)
            if title and not isHeader and id and id > 0 then
                t[#t + 1] = { index = i, id = id, title = title, norm = Norm(title) }
            end
        end
    end
    logList, logStamp = t, now
    return t
end

local function RawIndex(q)
    local i = Try(GetQuestLogIndexByID, q)
    if i and i > 0 then return i end
    i = Try(C_QuestLog and C_QuestLog.GetLogIndexForQuestID, q)
    if i and i > 0 then return i end
    for _, e in ipairs(ScanLog()) do
        if e.id == q then return e.index end
    end
end

local function Aliases()
    if not DQF_DB then return {} end
    DQF_DB.questAlias = DQF_DB.questAlias or {}
    return DQF_DB.questAlias
end

-- quest IDs that have a step this character can see (rebuilt when needed)
local mine
local function MyGuideQuests()
    if mine then return mine end
    local faction = UnitFactionGroup("player")
    local _, class = UnitClass("player")
    local t, any = {}, false
    for _, d in pairs(ns.dungeons or {}) do
        for _, s in ipairs(d.steps or {}) do
            any = true
            if type(s.quest) == "number" and s.quest > 0 and not s.doneBy
                and (not s.faction or s.faction == faction) and (not s.class or s.class == class) then
                t[s.quest] = true
            end
        end
    end
    if any and faction then mine = t end
    return t
end

-- titles of the guide data per quest, normalized once (they never change):
-- looping over every dungeon for every quest at each update was slow
local dataTitles
local function DataTitles(q)
    if not dataTitles then
        if not next(ns.dungeons or {}) then return {} end -- data not built yet
        dataTitles = {}
        local function Add(id, title)
            local n = Norm(title)
            if not n then return end
            dataTitles[id] = dataTitles[id] or {}
            table.insert(dataTitles[id], n)
        end
        for _, d in pairs(ns.dungeons) do
            for id, title in pairs(d.titles or {}) do Add(id, title) end
        end
        for id, title in pairs(ns.QUEST_NAMES or {}) do Add(id, title) end
    end
    return dataTitles[q] or {}
end

local function GuideTitles(q)
    local out = {}
    local t = Try(C_QuestLog and C_QuestLog.GetTitleForQuestID, q)
    if t then out[#out + 1] = Norm(t) end
    for _, n in ipairs(DataTitles(q)) do out[#out + 1] = n end
    return out
end

-- Results kept while the quest log stays the same: one update asks the same
-- quests many times (steps, chains, attunements, group sync) and updates
-- come often (every loot, bag or log event) while the log rarely changes.
-- Cleared when the log content changes, when a quest is accepted, turned in
-- or removed, and every few seconds anyway (quest data loaded late, Questie
-- chains ready).
local CACHE_MAX_AGE = 10
local resolved, logIndexes, completed = {}, {}, {}
local frameStamp, cacheSince, logSignature
local function ClearCache() resolved, logIndexes, completed, logSignature = {}, {}, {}, nil end
local function FrameCache()
    local now = GetTime()
    if frameStamp == now then return end -- checked once per frame
    frameStamp = now
    local parts = {}
    for _, e in ipairs(ScanLog()) do parts[#parts + 1] = e.index .. ":" .. e.id end
    local sig = table.concat(parts, ",")
    if sig ~= logSignature or not cacheSince or now - cacheSince > CACHE_MAX_AGE then
        ClearCache()
        logSignature, cacheSince = sig, now
    end
end
for _, e in ipairs({ "QUEST_ACCEPTED", "QUEST_TURNED_IN", "QUEST_REMOVED" }) do
    ns:On(e, function() ClearCache(); frameStamp, logList = nil, nil end)
end

-- the quest ID the game really uses for the guide quest q
function P.Resolve(q)
    if type(q) ~= "number" or q <= 0 then return q end
    FrameCache()
    if resolved[q] then return resolved[q] end
    local r = q
    if not RawIndex(q) then
        local alias = Aliases()[q]
        if alias and RawIndex(alias) then
            r = alias
        else
            local found
            local names = GuideTitles(q)
            if #names > 0 then
                local own = MyGuideQuests()
                for _, e in ipairs(ScanLog()) do
                    if e.norm and not own[e.id] then
                        for _, n in ipairs(names) do
                            if n == e.norm then found = e.id break end
                        end
                    end
                    if found then break end
                end
            end
            if found then
                Aliases()[q] = found
                r = found
            elseif alias then
                r = alias -- turned in since: keep checking the real ID
            end
        end
    end
    resolved[q] = r
    return r
end

function P.LogIndex(q)
    FrameCache()
    local i = logIndexes[q]
    if i == nil then
        i = RawIndex(P.Resolve(q)) or false
        logIndexes[q] = i
    end
    return i or nil
end

-- Forever runs on the retail engine: the old quest log functions (GetQuestLogTitle,
-- SelectQuestLogEntry...) only exist when another addon, like Questie, adds them back.
-- Selects a quest of the log; call the returned function to put the old selection back.
function P.SelectInLog(q)
    local i = P.LogIndex(q)
    if i and SelectQuestLogEntry then
        local prev = GetQuestLogSelection and GetQuestLogSelection()
        SelectQuestLogEntry(i)
        return function() SelectQuestLogEntry(prev or 0) end
    end
    if i and C_QuestLog and C_QuestLog.SetSelectedQuest then
        local prev = C_QuestLog.GetSelectedQuest and C_QuestLog.GetSelectedQuest()
        C_QuestLog.SetSelectedQuest(P.Resolve(q))
        return function() C_QuestLog.SetSelectedQuest(prev or 0) end
    end
    return function() end
end

-- Followers: quests that require q (built from Questie's prerequisites for
-- every guide quest). If a follower is done or in the log, q is done too.
local followers
local function Followers()
    if followers then return followers end
    if not (ns.Questie and ns.Questie.Prerequisites) then return {} end
    local t, any = {}, false
    for _, d in pairs(ns.dungeons) do
        for _, s in ipairs(d.steps) do
            for _, pre in ipairs(ns.Questie.Prerequisites(s.quest) or {}) do
                t[pre] = t[pre] or {}
                t[pre][s.quest] = true
                any = true
            end
        end
    end
    followers = t
    -- Questie may not be ready yet: rebuild a little later (not on every
    -- call, the full scan is too slow to repeat)
    if not any then C_Timer.After(5, function() followers = nil end) end
    return t
end

-- Turned in (flagged by the server, or implied by a later quest of the chain)
-- (kept for the frame: "true" at any depth, "false" only from the top, as a
-- deeper search may have been cut by the depth limit)
function P.IsCompleted(q, depth)
    FrameCache()
    local known = completed[q]
    if known ~= nil then return known end
    local done = false
    if Flagged(q) then done = true
    else
        local alias = Aliases()[q]
        if alias and Flagged(alias) then done = true
        elseif (depth or 0) <= 6 then
            for f in pairs(Followers()[q] or {}) do
                if P.LogIndex(f) or P.IsCompleted(f, (depth or 0) + 1) then done = true break end
            end
        end
    end
    if done or not depth or depth == 0 then completed[q] = done end
    return done
end

function P.ObjectivesDone(q)
    local i = P.LogIndex(q)
    if not i then return false end
    if C_QuestLog and C_QuestLog.IsComplete then
        local ok, done = pcall(C_QuestLog.IsComplete, P.Resolve(q))
        if ok and done then return true end
    end
    -- Classic: GetQuestLogTitle -> title, level, tag, isHeader, isCollapsed, isComplete, ...
    if GetQuestLogTitle then
        local isComplete = select(6, GetQuestLogTitle(i))
        if isComplete == 1 or isComplete == true then return true end
    end
    -- fallback: every objective finished
    local objectives = P.Objectives(q)
    if not objectives or #objectives == 0 then return false end
    for _, o in ipairs(objectives) do
        if not o.done then return false end
    end
    return true
end

-- Quest log objectives: { {text=, done=}, ... } or nil when not in log
function P.Objectives(q)
    local i = P.LogIndex(q)
    if not i then return end
    local t = {}
    if GetNumQuestLeaderBoards and GetQuestLogLeaderBoard then
        for j = 1, GetNumQuestLeaderBoards(i) or 0 do
            local text, _, finished = GetQuestLogLeaderBoard(j, i)
            if text then t[#t + 1] = { text = text, done = finished } end
        end
    elseif C_QuestLog and C_QuestLog.GetQuestObjectives then
        for _, o in ipairs(C_QuestLog.GetQuestObjectives(P.Resolve(q)) or {}) do
            if o.text then t[#t + 1] = { text = o.text, done = o.finished } end
        end
    end
    return t
end

-- 0 = nothing, 1 = in log, 2 = objectives done, 3 = turned in
-- (a repeatable quest is never "turned in": it goes back to 0, ready to be taken again)
function P.QuestState(q)
    if not ns.REPEATABLE[q] and P.IsCompleted(q) then return 3 end
    if P.LogIndex(q) then return P.ObjectivesDone(q) and 2 or 1 end
    return 0
end

-- Automatic detection. A step is done when:
--  accept : quest in log or already turned in
--  do     : objectives complete or turned in
--  turnin : quest turned in
--  talk   : objectives complete (quests with objectives) or turned in
-- Reputation with a faction: standing (1 hated .. 8 exalted, 0 unknown),
-- value inside the standing, size of the standing
function P.Reputation(factionID)
    local C = C_Reputation
    if C and C.GetFactionDataByID then
        local ok, f = pcall(C.GetFactionDataByID, factionID)
        if ok and type(f) == "table" and f.reaction then
            local lo, hi = f.currentReactionThreshold or 0, f.nextReactionThreshold or 0
            return f.reaction, (f.currentStanding or lo) - lo, hi - lo, f.name
        end
    end
    if GetFactionInfoByID then
        local ok, name, _, standing, barMin, barMax, value = pcall(GetFactionInfoByID, factionID)
        if ok and standing then return standing, (value or 0) - (barMin or 0), (barMax or 0) - (barMin or 0), name end
    end
    return 0, 0, 0
end

-- "1200 / 3000 (Neutral)" for a step with rep = { factionID, standing wanted }
function P.RepText(rep)
    local standing, value, size = P.Reputation(rep[1])
    if standing == 0 then return end
    local label = _G["FACTION_STANDING_LABEL" .. standing]
    if type(label) ~= "string" then label = tostring(standing) end
    if standing >= rep[2] then return "|cff55ff55" .. label .. "|r" end
    return ("%d / %d  (%s)"):format(value, size, label)
end

function P.IsAutoDone(step)
    -- steps without quest (quest = 0): done when one of `haveItems` is in the
    -- bags, when a later quest of `doneBy` is started, or when the standing
    -- of `rep` = { factionID, standing } is reached
    if not step.quest or step.quest == 0 then
        for _, q in ipairs(step.doneBy or {}) do
            if P.QuestState(q) > 0 then return true end
        end
        if step.rep and P.Reputation(step.rep[1]) >= step.rep[2] then return true end
        -- items seen once stay validated (the tome is used up by the summon)
        DQF_DB.seenItems = DQF_DB.seenItems or {}
        for _, id in ipairs(step.haveItems or {}) do
            if DQF_DB.seenItems[id] then return true end
            local ok, c = pcall(ns.GetItemCount, id)
            if ok and c and c > 0 then DQF_DB.seenItems[id] = true; return true end
        end
        return false
    end
    -- "pick one of these quests": any of `doneBy` counts as this one
    for _, q in ipairs(step.doneBy or {}) do
        if P.IsAutoDone({ type = step.type, quest = q, objIndex = step.objIndex }) then return true end
    end
    local st = P.QuestState(step.quest)
    if st == 3 then return true end
    if step.type == "accept" then return st >= 1 end
    -- talking to the NPC was the objective of the quest
    if step.type == "talk" then return st == 2 and #(P.Objectives(step.quest) or {}) > 0 end
    if step.type == "do" then
        if st == 2 then return true end
        -- only one objective of the quest (e.g. one boss per Scarlet Monastery wing)
        if st == 1 and step.objIndex then
            local objective = (P.Objectives(step.quest) or {})[step.objIndex]
            return objective and objective.done and true or false
        end
    end
    return false
end

local function Manual(key)
    DQF_DB.manual[key] = DQF_DB.manual[key] or {}
    return DQF_DB.manual[key]
end

-- value: true = forced done, false = forced not done (overrides auto), nil = auto
function P.SetManual(d, uid, value)
    Manual(d.key)[uid] = value
end

-- "Go back to this step" (pos = position in the filtered list)
function P.GoToStep(d, pos)
    local manual = Manual(d.key)
    for i, s in ipairs(d.list) do manual[s.uid] = i < pos end
end

-- A quest event releases "forced not done" overrides of that quest,
-- so automatic detection takes over again after going back.
function P.ReleaseQuest(questID)
    if not questID then return end
    for key, manual in pairs(DQF_DB.manual) do
        local d = ns.dungeons[key]
        if d then
            for _, s in ipairs(d.steps) do
                -- repeatable quest: the checks made by hand go away too
                if s.quest == questID and (manual[s.uid] == false or ns.REPEATABLE[questID]) then manual[s.uid] = nil end
            end
        end
    end
end

-- Full scan: drop every "unchecked by hand" override so all quests already
-- done (turned in, in the log, objectives complete) validate their steps.
function P.Scan(verbose)
    for _, manual in pairs(DQF_DB.manual) do
        for uid, v in pairs(manual) do
            if v == false then manual[uid] = nil end
        end
    end
    ns.Update(true)
    if verbose and ns.state then
        DEFAULT_CHAT_FRAME:AddMessage(("|cff33ff99DQF|r : " .. ns.L("%d/%d étapes déjà faites.", "%d/%d steps already done."))
            :format(ns.state.done, ns.state.total))
    end
end

-- Optional steps (side quests, Tome of Dalaran...) are skipped while they are
-- not started, so they never hold the guide on the dungeon entrance and hide
-- the turn-ins that follow. Started = checked or unchecked by hand, quest in
-- the log or turned in, or (steps without quest) its item in the bags.
local function Started(s, manual)
    if manual[s.uid] ~= nil then return true end
    -- a chain: any quest of it started shows the whole chain
    if s.optGroup then
        for _, q in ipairs(s.optGroup) do
            if P.QuestState(q) > 0 then return true end
        end
        return false
    end
    if s.quest and s.quest ~= 0 then
        if P.QuestState(s.quest) > 0 then return true end
        for _, q in ipairs(s.doneBy or {}) do
            if P.QuestState(q) > 0 then return true end
        end
        -- quest that needs an item first (raid token of the T1 set): the item starts it
        if not s.startItems then return false end
    end
    for _, id in ipairs(s.startItems or { s.item }) do
        local ok, c = pcall(ns.GetItemCount, id)
        if ok and c and c > 0 then return true end
    end
    return false
end

-- The quest of a step is taken (in the log, done, or one of its alternatives)
local function Taken(s)
    if not s.quest or s.quest == 0 then return true end
    if P.QuestState(s.quest) > 0 then return true end
    for _, q in ipairs(s.doneBy or {}) do
        if P.QuestState(q) > 0 then return true end
    end
    return false
end

-- Why a step is skipped by the guide order (Core\GuideOrder.lua phases), or nil:
--  * inside the dungeon, what had to be done before it no longer holds the guide;
--  * quests not taken have nothing to do in the dungeon nor to turn in;
--  * while quests of this dungeon wait to be turned in, the quests not
--    picked up yet wait for the next run.
local function PhaseSkip(s, inside, turnInsPending)
    if not s.phase then return end
    if s.phase == 0 then
        if inside then return true end
        if turnInsPending and not Taken(s) then return true end
        return
    end
    if s.type ~= "accept" then
        if not Taken(s) then return true end
        return
    end
    -- quests given inside the dungeon wait for the next run while others
    -- wait to be turned in
    if s.phase % 2 == 1 and not inside and turnInsPending and not Taken(s) then return true end
    -- the next quest of a chain whose previous quest was never taken
    for q in pairs(s.needQuests or {}) do
        if P.QuestState(q) == 0 then return true end
    end
    -- ... or none of the quests that open it
    if s.needAny then
        for _, q in ipairs(s.needAny) do
            if P.QuestState(q) > 0 then return end
        end
        return true
    end
end

-- The player left the area of the dungeon (another zone than its entrance).
-- A ghost running back to the dungeon has not left it.
local function LeftDungeon(d)
    local e = d.entrance
    if not (e and e.map and C_Map and C_Map.GetBestMapForUnit and C_Map.GetMapInfo) then return false end
    if UnitIsDeadOrGhost and UnitIsDeadOrGhost("player") then return false end
    local map = Try(C_Map.GetBestMapForUnit, "player")
    local info = map and Try(C_Map.GetMapInfo, map)
    if not info or (info.mapType or 0) < 3 then return false end -- unknown, world or continent
    for _ = 1, 5 do
        if map == e.map then return false end
        map = info and info.parentMapID
        if not map or map == 0 then break end
        info = Try(C_Map.GetMapInfo, map)
    end
    return true
end

-- Out of the dungeon with finished quests to hand in (back = phase of these
-- turn-ins): the quests left unfinished in there, and what follows them, wait.
-- waiting = quests already found waiting in this pass
local function WaitsNextRun(s, back, waiting)
    if not s.phase or s.phase < back - 1 or (s.quest or 0) == 0 then return false end
    local wait = waiting[s.quest]
    if not wait and s.runQuest and P.QuestState(s.quest) == 1 then wait = true end
    if not wait and s.type == "accept" then
        for q in pairs(s.needQuests or {}) do
            if waiting[q] then wait = true end
        end
        if not wait and s.needAny then
            wait = true
            for _, q in ipairs(s.needAny) do
                if not waiting[q] and P.QuestState(q) > 0 then wait = false end
            end
        end
    end
    if wait then waiting[s.quest] = true end
    return wait and true or false
end

-- Weekly guides (d.weekly): the checks made by hand last week are dropped
local function WeeklyReset(d)
    local left = Try(C_DateAndTime and C_DateAndTime.GetSecondsUntilWeeklyReset)
    if type(left) ~= "number" or left <= 0 or not GetServerTime then return end
    local now = GetServerTime()
    DQF_DB.weekEnd = DQF_DB.weekEnd or {}
    local stop = DQF_DB.weekEnd[d.key]
    if stop and now < stop then return end
    if stop then DQF_DB.manual[d.key] = nil end
    DQF_DB.weekEnd[d.key] = now + left
end

-- Builds d.list (filtered steps) and returns done, total, current position.
-- Skipped steps are in the list but not in the count: they are not done,
-- and there is nothing to do for them right now.
function P.Evaluate(d)
    if ns.GuideOrder then ns.GuideOrder.Organize(d) end
    if d.weekly then WeeklyReset(d) end
    local manual = Manual(d.key)
    local done, skippedN, cur = 0, 0, nil
    d.list = {}
    local faction = UnitFactionGroup("player")
    local _, class = UnitClass("player")
    local inside = ns.GuideOrder and ns.GuideOrder.InDungeon(d)
    local pending, back = false, nil
    for _, s in ipairs(d.steps) do
        if s.runTurnIn
            and (not s.faction or s.faction == faction) and (not s.class or s.class == class)
            and P.QuestState(s.quest) == 2 then
            pending = true
            if s.nextTurnIn and (not back or s.phase < back) then back = s.phase end
        end
    end
    -- out of the dungeon with finished quests: they are handed in first, the
    -- quests left unfinished in there wait for the next run
    if back and (inside or not LeftDungeon(d)) then back = nil end
    local waiting = {}
    for _, s in ipairs(d.steps) do
      -- steps of the other faction or another class are never shown (they cannot
      -- be done); quests started by a random drop only once they are started
      if (not s.faction or s.faction == faction) and (not s.class or s.class == class)
          and (not s.onlyIfStarted or manual[s.uid] ~= nil or P.QuestState(s.quest) > 0) then
        s.auto = P.IsAutoDone(s)
        -- a quest already turned in always validates its steps, even if they
        -- were unchecked by hand earlier
        if manual[s.uid] == false and P.IsCompleted(s.quest) then manual[s.uid] = nil end
        s.done = manual[s.uid] == true or (manual[s.uid] ~= false and s.auto)
        local skipped
        if not s.done then
            if (s.optional or s.routeOptional) and not Started(s, manual) then skipped = true
            elseif manual[s.uid] == nil and (PhaseSkip(s, inside, pending)
                or (back and WaitsNextRun(s, back, waiting))) then
                skipped = true
            end
        end
        s.skipped = skipped
        d.list[#d.list + 1] = s
        s.pos = #d.list
        if s.done then done = done + 1
        elseif s.skipped then skippedN = skippedN + 1
        elseif not cur then cur = s.pos end
      end
    end
    return done, #d.list - skippedN, cur
end

-- Skip a whole quest (every step of it), or bring it back
function P.SkipQuest(d, q, skip)
    if not q or q == 0 then return end
    local manual = Manual(d.key)
    for _, s in ipairs(d.steps) do
        if s.quest == q then manual[s.uid] = skip and true or nil end
    end
end
