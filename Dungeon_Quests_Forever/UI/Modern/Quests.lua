local _, ns = ...
local L = ns.L
local M = ns.Modern
local C, T = M.C, M.T

-- Default theme: quests tab. Cards on the left, quest sheet on the right.
-- Selection, faction filter and texts come from UI\Journal\Quests.lua.

ns.OnModern(function()
local J, W, QI = ns.Journal, ns.Widgets, ns.QuestInfo
local Q = J.pages.quests

local LIST_W, CARD_H, SUB_H = 330, 56, 26
local INSIDE_ICON = "|A:Dungeon:14:14|a"
-- quest states (QuestInfo.State): color, icon, short text
local STATE = {
    [0] = { C.gold, "accept", L("À prendre", "To pick up") },
    [1] = { M.STEP["do"].color, "sword", L("En cours", "In progress") },
    [2] = { C.green, "turnin", L("À rendre", "Ready to turn in") },
    [3] = { C.green, "check", L("Terminée", "Completed") },
}

local function Link(q)
    return not QI.IsItemStep(q) and ns.InsertLink(ns.QuestLink(q, QI.Title(q, J.dungeon)))
end
local function OnRowClick(r, btn)
    if btn == "RightButton" then J:Back() return end
    if IsShiftKeyDown() and Link(r.quest) then return end
    PlaySound(856)
    Q:Select(r.quest)
end

-- "6/10" of the first objective not done yet
local function Count(q)
    for _, o in ipairs(ns.Progress.Objectives(q) or {}) do
        if not o.done then
            local have, need = tostring(o.text or ""):match("(%d+)%s*/%s*(%d+)")
            if have then return have .. "/" .. need end
            return
        end
    end
end

-- disc with the icon of the state
local function Badge(parent, size)
    local b = CreateFrame("Frame", nil, parent)
    b:SetSize(size, size)
    b.fill = b:CreateTexture(nil, "BACKGROUND")
    b.fill:SetAllPoints(); b.fill:SetTexture(T .. "Disc")
    b.ring = b:CreateTexture(nil, "BORDER")
    b.ring:SetAllPoints(); b.ring:SetTexture(T .. "DiscEdge")
    b.icon = M.Icon(b, "accept", math.floor(size * 0.6))
    b.icon:SetPoint("CENTER")
    function b:Set(state)
        local st = STATE[state] or STATE[0]
        local c = st[1]
        self.fill:SetVertexColor(c[1] * 0.16, c[2] * 0.16, c[3] * 0.16, 0.95)
        self.ring:SetVertexColor(c[1], c[2], c[3])
        self.icon:SetVertexColor(c[1], c[2], c[3])
        M.SetIcon(self.icon, st[2], self.icon:GetWidth())
    end
    return b
end

----------------------------------------------------------------------
-- List
----------------------------------------------------------------------
local function CardPaint(r)
    r.Paint = function(v)
        local on = r.selected and 1 or 0
        if on == 1 then r.box:Color({ 0.27, 0.175, 0.06 }, 0.9) else r.box:Color(C.white, 0.035 + 0.05 * v) end
        r.rim:Color(C.gold, on * 0.7 + (1 - on) * (0.07 + 0.25 * v))
    end
    function r:SetSelected(sel) self.selected = sel; self.Paint(self.dqfTween and self.dqfTween.hover or 0) end
end

local function CreateCard(parent)
    local r = CreateFrame("Button", nil, parent)
    r:SetHeight(CARD_H)
    r.box = M.Slice(r, "RoundFill", "BACKGROUND", 0, 11)
    r.rim = M.Slice(r, "RoundEdge", "BORDER", 0, 11)
    r.badge = Badge(r, 34)
    r.badge:SetPoint("LEFT", 11, 0)
    r.state = M.FS(r, 11)
    r.state:SetPoint("RIGHT", -12, 0); r.state:SetJustifyH("RIGHT")
    r.main = M.FS(r, 13)
    r.main:SetPoint("TOPLEFT", r.badge, "TOPRIGHT", 11, 0); r.main:SetPoint("RIGHT", r.state, "LEFT", -8, 0)
    r.sub = M.FS(r, 11, C.muted)
    r.sub:SetPoint("BOTTOMLEFT", r.badge, "BOTTOMRIGHT", 11, 0); r.sub:SetPoint("RIGHT", r.state, "LEFT", -8, 0)
    -- quest chains: the steps unfold under the card
    r.chain = M.IconButton(r, "plus", 20, function(b)
        Q.expanded[b.quest] = not Q.expanded[b.quest] or nil
        PlaySound(856)
        Q:RefreshList()
    end, function() return L("Chaîne de quêtes : afficher les étapes", "Quest chain: show the steps") end)
    CardPaint(r)
    M.Hover(r, r.Paint)
    r:HookScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:AddLine(QI.Title(self.quest, J.dungeon), 1, 0.82, 0)
        GameTooltip:AddLine(Q.StateText(QI.State(self.quest)))
        GameTooltip:AddLine(L("Maj+clic : lien dans le chat", "Shift-click: link in chat"), 0.5, 0.5, 0.5)
        GameTooltip:Show()
    end)
    r:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    r:SetScript("OnClick", OnRowClick)
    return r
end

-- step of a chain: node on a vertical line
local function CreateChainRow(parent)
    local r = CreateFrame("Button", nil, parent)
    r:SetHeight(SUB_H)
    r.box = M.Slice(r, "RoundFill", "BACKGROUND", 0, 7)
    r.rim = M.Slice(r, "RoundEdge", "BACKGROUND", 1, 7)
    r.top = M.Solid(r, "BORDER", C.gold, 0.25)
    r.top:SetWidth(2); r.top:SetPoint("TOP", r, "TOPLEFT", 17, 0); r.top:SetPoint("BOTTOM", r, "LEFT", 17, 8)
    r.bottom = M.Solid(r, "BORDER", C.gold, 0.25)
    r.bottom:SetWidth(2); r.bottom:SetPoint("TOP", r, "LEFT", 17, -8); r.bottom:SetPoint("BOTTOM", r, "BOTTOMLEFT", 17, 0)
    r.badge = Badge(r, 16)
    r.badge:SetPoint("CENTER", r, "LEFT", 17, 0)
    r.main = M.FS(r, 12)
    r.main:SetPoint("LEFT", 34, 0); r.main:SetPoint("RIGHT", -8, 0)
    r.Paint = function(v)
        r.box:Color(C.gold, (r.selected and 0.12 or 0) + 0.06 * v)
        r.rim:Color(C.gold, r.selected and 0.4 or 0)
    end
    M.Hover(r, r.Paint)
    r:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    r:SetScript("OnClick", OnRowClick)
    function r:Set(q, i, n, d, selected)
        self.quest, self.selected = q, selected
        local st = QI.State(q)
        self.badge:Set(st)
        self.main:SetText(("%d. %s"):format(i, QI.Title(q, d)))
        local c = selected and C.white or (st == 3 and C.green or C.muted)
        self.main:SetTextColor(c[1], c[2], c[3])
        self.top:SetShown(i > 1); self.bottom:SetShown(i < n)
        self.Paint(0)
    end
    return r
end

----------------------------------------------------------------------
-- Sheet
----------------------------------------------------------------------
-- where the quest starts / ends: a card that opens the map
local function CreatePlace(parent)
    local p = CreateFrame("Button", nil, parent)
    p.box = M.Slice(p, "RoundFill", "BACKGROUND", 0, 11)
    p.rim = M.Slice(p, "RoundEdge", "BORDER", 0, 11)
    p.icon = M.Icon(p, "accept", 16, C.gold)
    p.icon:SetPoint("TOPLEFT", 11, -10)
    p.label = M.FS(p, 11, C.muted)
    p.label:SetPoint("LEFT", p.icon, "RIGHT", 6, 0)
    p.text = M.FS(p, 13)
    p.text:SetPoint("TOPLEFT", 12, -32); p.text:SetWordWrap(true)
    p.zone = M.FS(p, 11, C.muted)
    p.zone:SetPoint("TOPLEFT", p.text, "BOTTOMLEFT", 0, -3); p.zone:SetWordWrap(true)
    p.pin = M.Icon(p, "pin", 16, C.gold)
    p.pin:SetPoint("TOPRIGHT", -10, -10)
    local function Paint(v)
        local k = p.where and v or 0
        p.box:Color(C.white, 0.035 + 0.05 * k)
        p.rim:Color(C.gold, 0.16 + 0.5 * k)
    end
    M.Hover(p, Paint)
    p.tip = nil
    p:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    p:SetScript("OnClick", function(s, btn)
        if btn == "RightButton" then J:Back() return end
        local w = s.where
        if w then ns.EntrancePins:ShowPoint(w[1], w[2], w[3], w[4], w[5]) end
    end)
    -- returns the height needed for this width
    function p:Set(step, isStart, inside, width, quest)
        self:SetWidth(width)
        self.text:SetWidth(width - 24); self.zone:SetWidth(width - 24)
        M.SetIcon(self.icon, isStart and "accept" or "turnin", 16)
        local c = isStart and C.gold or C.green
        self.icon:SetVertexColor(c[1], c[2], c[3])
        self.label:SetText(isStart and L("Début", "Start") or L("Fin", "End"))
        local npc = ns.StepNPC(step)
        local m, x, y = ns.StepLocation(step)
        self.text:SetText(npc and ns.NPCName(npc) or step.text or QI.Title(quest))
        local tc = npc and C.green or C.text
        self.text:SetTextColor(tc[1], tc[2], tc[3])
        self.zone:SetText(m and (ns.ZoneName(m) .. ("  (%.1f, %.1f)"):format(x, y))
            or (inside and (INSIDE_ICON .. " " .. L("dans le donjon", "inside the dungeon")) or ""))
        self.where = m and { m, x, y, npc and ns.NPCName(npc) or QI.Title(quest), QI.Title(quest) } or nil
        self.pin:SetShown(m ~= nil)
        self.tip = m and L("Montrer sur la carte", "Show on map") or nil
        return 32 + self.text:GetStringHeight() + 3 + self.zone:GetStringHeight() + 12
    end
    return p
end

local function CreateObjective(parent)
    local o = CreateFrame("Frame", nil, parent)
    o:SetHeight(26)
    o.count = M.FS(o, 12, C.gold)
    o.count:SetPoint("TOPRIGHT", 0, 0); o.count:SetJustifyH("RIGHT")
    o.text = M.FS(o, 12)
    o.text:SetPoint("TOPLEFT"); o.text:SetPoint("RIGHT", o.count, "LEFT", -8, 0)
    o.bar = M.Bar(o, 7)
    o.bar:SetPoint("BOTTOMLEFT"); o.bar:SetPoint("BOTTOMRIGHT")
    return o
end

function Q:Build(f)
    self.expanded = {}
    local left = CreateFrame("Frame", nil, f)
    left:SetPoint("TOPLEFT"); left:SetPoint("BOTTOMLEFT"); left:SetWidth(LIST_W)
    self.left = left

    self.filters = {}
    local prev
    for _, fac in ipairs({ "Alliance", "Horde", "all" }) do
        local b = M.Button(left, "", 90, 24, function() Q:SetFaction(fac) end)
        if prev then b:SetPoint("LEFT", prev, "RIGHT", 6, 0) else b:SetPoint("TOPLEFT", 0, 0) end
        b.fac = fac
        self.filters[#self.filters + 1] = b
        prev = b
    end

    local list = W.ScrollArea(left)
    list:SetPoint("TOPLEFT", 0, -34); list:SetPoint("BOTTOMRIGHT")
    W.OnResize(list, function() if f:IsShown() then Q:RefreshList() end end)
    self.list = list
    self.rows = W.Pool(function() return CreateCard(list.child) end)
    self.subRows = W.Pool(function() return CreateChainRow(list.child) end)
    self.empty = M.FS(list.child, 13, C.muted)
    self.empty:SetWordWrap(true)
    self.empty:SetPoint("TOPLEFT", 10, -20)

    local right = CreateFrame("Frame", nil, f)
    right:SetPoint("TOPLEFT", left, "TOPRIGHT", 12, 0); right:SetPoint("BOTTOMRIGHT", -4, 0)
    M.Box(right, { r = 13, fill = { C.stone2, 0.62 }, fill2 = { C.ink, 0.72 }, edge = { C.gold, 0.22 } })
    self.right = right
    local bar = CreateFrame("Frame", nil, right)
    bar:SetPoint("BOTTOMLEFT", 12, 10); bar:SetPoint("BOTTOMRIGHT", -12, 10); bar:SetHeight(26)
    self.mapBtn = M.Button(bar, "", 120, 26, function() Q:ShowStartOnMap() end,
        function() return L("Montre où prendre la quête sur la carte.", "Shows where to get the quest on the map.") end, nil, "map")
    self.mapBtn:SetPoint("RIGHT", 0, 0)
    self.share = M.Button(bar, "", 90, 26, function() if Q.quest then ns.Group.Share(Q.quest) end end,
        function() return L("Partager la quête avec le groupe (elle doit être dans ton journal de quêtes).",
            "Share the quest with your group (it must be in your quest log).") end, nil, "group")
    self.linkBtn = M.Button(bar, "", 70, 26, function() if Q.quest then Link(Q.quest) end end,
        function() return L("Mettre le lien de la quête dans le chat.", "Put the quest link in the chat.") end, nil, "chain")
    self.linkBtn:SetPoint("LEFT", 0, 0)
    self.share:SetPoint("LEFT", self.linkBtn, "RIGHT", 8, 0)
    self.bar = bar

    local detail = W.ScrollArea(right)
    detail:SetPoint("TOPLEFT", 6, -6); detail:SetPoint("BOTTOMRIGHT", -6, 44)
    W.OnResize(detail, function() if f:IsShown() and Q.quest then Q:RefreshDetail(true) end end)
    self.detail = detail
    self.flow = W.Flow(detail, 14)
    self.head = CreateFrame("Frame", nil, detail.child)
    self.head.badge = Badge(self.head, 44)
    self.head.badge:SetPoint("TOPLEFT", 0, -2)
    self.head.name = M.FS(self.head, 20, C.white)
    self.head.name:SetPoint("TOPLEFT", 56, 0); self.head.name:SetWordWrap(true)
    self.head.chips = M.Chips(self.head, 20)
    self.head.chips:SetPoint("TOPLEFT", self.head.name, "BOTTOMLEFT", 0, -7)
    self.places = { CreatePlace(detail.child), CreatePlace(detail.child) }
    self.arrow = M.Icon(detail.child, "next", 18, C.gold)
    self.objectives = W.Pool(function() return CreateObjective(detail.child) end)
    self.chainRows = W.Pool(function() return CreateChainRow(detail.child) end)
end

function Q:RefreshList()
    local d = self.d
    if not d then return end
    local fac = self:Faction()
    for _, b in ipairs(self.filters) do
        b:SetLabel(b.fac == "Alliance" and FACTION_ALLIANCE or b.fac == "Horde" and FACTION_HORDE or L("Les deux", "Both"))
        b:FitText(22)
        local c = ((b.fac == "all" and not fac) or b.fac == fac) and C.gold or C.muted
        b.text:SetTextColor(c[1], c[2], c[3])
    end
    self.visible = QI.VisibleQuests(d, fac)
    self.rows:ReleaseAll(); self.subRows:ReleaseAll()
    local w = self.list.child:GetWidth()
    local y = 0
    for _, e in ipairs(self.visible) do
        local q = e.quest
        local r = self.rows:Get()
        r.quest = q
        r:ClearAllPoints()
        r:SetPoint("TOPLEFT", 0, y); r:SetWidth(w)
        local state = QI.State(q)
        local st = STATE[state] or STATE[0]
        r.badge:Set(state)
        r.main:SetText(QI.Title(q, d))
        r.main:SetAlpha(state == 3 and 0.6 or 1)
        local text = st[3]
        if QI.IsItemStep(q) then text = state == 3 and L("Obtenu", "Obtained") or ""
        elseif state == 1 then text = Count(q) or text end
        r.state:SetText(text)
        r.state:SetTextColor(st[1][1], st[1][2], st[1][3])
        local sub = Q.LevelLine(q)
        if e.faction and not fac then
            sub = sub .. "  " .. (e.faction == "Horde" and M.Paint(FACTION_HORDE, C.red) or M.Paint(FACTION_ALLIANCE, C.blue))
        end
        sub = sub .. "  " .. Q.ClassIcons(q, 12)
        if e.inside then sub = sub .. INSIDE_ICON end
        r.sub:SetText(sub)
        r:SetSelected(q == self.quest)
        local chain = QI.Chain(q)
        r.chain.quest = q
        r.chain:SetShown(#chain > 1)
        r.chain:SetIcon(self.expanded[q] and "minus" or "plus")
        r.chain:ClearAllPoints(); r.chain:SetPoint("RIGHT", -8, 0)
        r.state:ClearAllPoints(); r.state:SetPoint("RIGHT", #chain > 1 and -34 or -12, 0)
        y = y - CARD_H - 6
        if self.expanded[q] and #chain > 1 then
            for i, cq in ipairs(chain) do
                local s = self.subRows:Get()
                s:ClearAllPoints()
                s:SetPoint("TOPLEFT", 18, y); s:SetWidth(w - 18)
                s:Set(cq, i, #chain, d, cq == self.quest)
                y = y - SUB_H
            end
            y = y - 6
        end
    end
    self.empty:SetWidth(w - 20)
    self.empty:SetText(#self.visible == 0 and (d.comingSoon and L("Guide en préparation : ce donjon n'est pas encore ouvert sur Forever.",
        "Guide in preparation: this dungeon is not open on Forever yet.")
        or L("Aucune quête pour ce filtre.", "No quest for this filter.")) or "")
    self.list:SetContentHeight(-y)
end

-- objective line; text "Name: 6/10" becomes a name, a count and a bar
function Q:AddObjective(text, done)
    local flow, o = self.flow, self.objectives:Get()
    o:SetWidth(flow:Width())
    local have, need = tostring(text or ""):match("(%d+)%s*/%s*(%d+)")
    local name = tostring(text or "")
    if have then name = name:gsub("%s*:?%s*%d+%s*/%s*%d+%s*:?%s*", "", 1) end
    have, need = tonumber(have), tonumber(need)
    o.count:SetText(have and (have .. "/" .. need) or (done and L("Fait", "Done") or ""))
    o.text:SetText(name ~= "" and name or text)
    local c = done and C.green or C.gold
    o.count:SetTextColor(c[1], c[2], c[3])
    o.bar:Set(done and 1 or (have and need > 0 and have / need or 0), c)
    flow:Place(o, 34)
end

function Q:RefreshDetail(keepScroll)
    local flow, q = self.flow, self.quest
    flow:Clear()
    self.chainRows:ReleaseAll(); self.objectives:ReleaseAll()
    self.head:Hide(); self.arrow:Hide()
    for _, p in ipairs(self.places) do p:Hide() end
    if not keepScroll then self.detail:ScrollToTop() end
    self.share:SetShown(q ~= nil); self.mapBtn:SetShown(q ~= nil)
    self.linkBtn:SetShown(q ~= nil and not QI.IsItemStep(q))
    if not q then flow:Finish() return end
    local e, d = Q.Entry(q, self.d)
    local title, state = QI.Title(q, d or self.d), QI.State(q)
    local ist = QI.ItemStep(q)

    self.share:SetLabel(L("Partager", "Share")); self.share:FitText(24)
    local canShare = ns.Group.CanShare(q)
    self.share:SetEnabled(canShare and true or false)
    self.share:SetAlpha(canShare and 1 or 0.45)
    self.mapBtn:SetLabel(L("Montrer sur la carte", "Show on map")); self.mapBtn:FitText(24)
    self.mapBtn:SetShown((e and e.accept and ns.StepLocation(e.accept)) ~= nil)
    self.linkBtn:SetLabel(L("Lien", "Link")); self.linkBtn:FitText(24)

    -- title
    local w, h = flow:Width(), self.head
    h:SetWidth(w)
    h.badge:Set(state)
    h.name:SetWidth(w - 60)
    h.name:SetText(title)
    local st = STATE[state] or STATE[0]
    local chips = { { ist and (state == 3 and L("Obtenu", "Obtained") or L("Pas encore obtenu", "Not obtained yet")) or st[3], st[1] } }
    if not ist then
        local lvl, req = ns.Questie.QuestLevel(q), ns.Questie.RequiredLevel(q)
        if lvl then chips[#chips + 1] = { L("Niv. ", "Lv ") .. lvl, C.text } end
        if req then chips[#chips + 1] = { L("requis ", "req. ") .. req, UnitLevel("player") < req and C.red or C.muted } end
    end
    local icons, names = Q.ClassIcons(q, 14)
    if names then chips[#chips + 1] = { icons .. " " .. names, C.text } end
    if e and e.faction then
        chips[#chips + 1] = { e.faction == "Horde" and FACTION_HORDE or FACTION_ALLIANCE, e.faction == "Horde" and C.red or C.blue }
    end
    h.chips:Set(chips)
    local hh = math.max(48, math.ceil(h.name:GetStringHeight()) + 7 + 20)
    h:SetHeight(hh)
    flow:Place(h, hh + 6)
    if d and d ~= self.d then
        flow:Text(L("Guide : ", "Guide: ") .. d.name, { font = "GameFontHighlightSmall", color = C.muted })
    end

    -- step without quest (a book to pick up...): what to do and where
    if ist then
        flow:Heading(L("Objectif", "Objective"))
        if ist.text then flow:Text(ist.text, { color = C.text }) end
        if ns.StepLocation(ist) then
            flow:Heading(L("Lieu", "Location"))
            local p = self.places[1]
            local ph = p:Set(ist, true, false, w, q)
            p.label:SetText(L("Lieu", "Location"))
            p:SetHeight(ph)
            flow:Place(p, ph + 4)
        end
        e = nil -- no start / end NPC
    end

    -- objective
    local text = not ist and ns.Questie.ObjectivesText(q)
    local live = not ist and ns.Progress.Objectives(q)
    if text or (live and #live > 0) then
        flow:Heading(L("Objectif", "Objective"))
        if text then flow:Text(text, { color = C.text, gap = 8 }) end
        for _, o in ipairs(live or {}) do self:AddObjective(o.text, o.done) end
    end

    -- where it starts / ends
    if e and (e.accept or e.turnin) then
        flow:Heading(L("Début et fin", "Start and end"))
        local both = e.accept and e.turnin
        -- side by side with an arrow, or one under the other when it is narrow
        local side = both and w >= 380
        local pw = side and math.floor((w - 34) / 2) or w
        local a, b = self.places[1], self.places[2]
        local ha = e.accept and a:Set(e.accept, true, e.inside, pw, q) or 0
        local hb = e.turnin and b:Set(e.turnin, false, false, pw, q) or 0
        if side then
            local mh = math.max(ha, hb)
            a:SetHeight(mh); b:SetHeight(mh)
            local y = flow.y
            flow:Place(a, 0)
            self.arrow:ClearAllPoints()
            self.arrow:SetPoint("CENTER", a, "RIGHT", 17, 0)
            self.arrow:Show()
            flow:Place(b, mh + 4, pw + 34)
            flow.y = y - mh - 4
        else
            if e.accept then a:SetHeight(ha); flow:Place(a, ha + 6) end
            if e.turnin then b:SetHeight(hb); flow:Place(b, hb + 4) end
        end
        -- what the guide says to do
        local first = true
        for _, s in ipairs(e.steps) do
            if s.type == "do" and s.text then
                if first then flow:Space(6); first = false end
                flow:Text(M.Paint("> ", C.ember) .. s.text, { indent = 4, gap = 3, color = C.text })
            end
        end
    end

    -- chain
    local chain = QI.Chain(q)
    if #chain > 1 then
        local pos = 1
        for i, cq in ipairs(chain) do if cq == q then pos = i end end
        flow:Heading(("%s  %s"):format(L("Chaîne de quêtes", "Quest chain"), M.Paint(L("étape", "step") .. " " .. pos .. "/" .. #chain, C.muted)))
        for i = 1, pos - 1 do
            if QI.State(chain[i]) ~= 3 then
                flow:Text(L("Nécessite d'abord : ", "Requires first: ") .. QI.Title(chain[i], d),
                    { font = "GameFontHighlightSmall", gap = 4, color = C.red })
                break
            end
        end
        for i, cq in ipairs(chain) do
            local r = self.chainRows:Get()
            r:SetWidth(w)
            r:Set(cq, i, #chain, d, cq == q)
            flow:Place(r, SUB_H)
        end
    end

    -- rewards
    local rw = QI.Rewards(q)
    if (rw.xp and rw.xp > 0) or (rw.money and rw.money > 0) or #rw.items > 0 or #rw.choice > 0 then
        flow:Heading(L("Récompenses", "Rewards"))
        local badges = {}
        if rw.xp and rw.xp > 0 then badges[#badges + 1] = M.Paint((BreakUpLargeNumbers and BreakUpLargeNumbers(rw.xp) or rw.xp) .. " XP", C.blue) end
        if rw.money and rw.money > 0 then badges[#badges + 1] = ns.MoneyString(rw.money) end
        if #badges > 0 then flow:Text(table.concat(badges, "     "), { gap = 6 }) end
        local src = L("Récompense de : ", "Reward from: ") .. title
        local function Items(ids, label)
            if #ids == 0 then return end
            flow:Text(label, { font = "GameFontHighlightSmall", color = C.muted, gap = 6 })
            local list = {}
            for _, id in ipairs(ids) do list[#list + 1] = { id, { source = src } } end
            flow:Items(list)
        end
        Items(rw.choice, L("Au choix :", "Choose one:"))
        Items(rw.items, rw.possible and L("Objets possibles (au choix ou donnés) :", "Possible items (choice or given):")
            or L("Tu recevras :", "You will receive:"))
    end
    flow:Space(6)
    flow:Text("Quest ID: " .. q, { font = "GameFontHighlightSmall", color = C.dim })
    flow:Finish()
end
end)
