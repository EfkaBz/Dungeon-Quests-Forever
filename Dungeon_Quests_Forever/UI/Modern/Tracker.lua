local _, ns = ...
local L = ns.L
local M = ns.Modern
local C, T = M.C, M.T

-- Default theme: the step tracker (small window), its docked frames and the
-- guide arrow. Logic (menus, steps, moving, combat rules): UI\MainWindow.lua,
-- UI\Targets.lua, UI\ItemButton.lua and UI\Arrow.lua.

ns.OnModern(function()
local UI, A = ns.UI, ns.Arrow

local HEAD_H, PHASE_H, GAP, FOOT_H, CARD_MIN, ROW_MIN = 84, 30, 8, 20, 62, 36
local MIN_W, MAX_W, MAX_H = 270, 600, 900
local DEF_W, DEF_H = 320, 470
local PAD = 10

local STEP_NAME = {
    accept = L("Accepter", "Accept"), turnin = L("Rendre", "Turn in"),
    ["do"] = L("Objectif", "Objective"), talk = L("Parler", "Talk"),
}
local function Look(step) return M.STEP[step.type] or M.STEP["do"] end

-- short name of a part of the run (Core\GuideOrder.lua phases)
function M.PhaseName(ph)
    if ph == 0 then return L("Avant", "Before") end
    if ph == 1 then return L("Dans le donjon", "Inside") end
    if ph == 2 then return L("Après", "After") end
    if ph == 3 then return L("2e passage", "2nd run") end
    if ph % 2 == 1 then return L("Passage %d", "Run %d"):format((ph + 1) / 2) end
    return L("Après le passage %d", "After run %d"):format(ph / 2)
end

-- { { phase, steps = {...}, done, total }, ... } in the order of the guide
function M.Phases(list)
    local out, by = {}, {}
    for _, s in ipairs(list or {}) do
        local ph = s.phase or 0
        local e = by[ph]
        if not e then
            e = { phase = ph, steps = {}, done = 0, total = 0 }
            by[ph] = e
            out[#out + 1] = e
        end
        e.steps[#e.steps + 1] = s
        if not s.skipped then
            e.total = e.total + 1
            if s.done then e.done = e.done + 1 end
        end
    end
    table.sort(out, function(a, b) return a.phase < b.phase end)
    return out
end

----------------------------------------------------------------------
-- Rows of the timeline
----------------------------------------------------------------------
local NODE = 20
local function CreateRow(parent)
    local r = CreateFrame("Button", nil, parent)
    r:SetHeight(ROW_MIN)
    r.box = M.Slice(r, "RoundFill", "BACKGROUND", 0, 9)
    r.rim = M.Slice(r, "RoundEdge", "BACKGROUND", 1, 9)
    r.lineTop = r:CreateTexture(nil, "BORDER")
    r.lineTop:SetWidth(2); r.lineTop:SetPoint("TOP", r, "TOPLEFT", 17, 0); r.lineTop:SetHeight(7)
    r.lineBot = r:CreateTexture(nil, "BORDER")
    r.lineBot:SetWidth(2); r.lineBot:SetPoint("BOTTOM", r, "BOTTOMLEFT", 17, 0)
    r.lineBot:SetPoint("TOP", r, "TOPLEFT", 17, -8 - NODE)
    -- node = the check box of the step
    local d = CreateFrame("Button", nil, r)
    d:SetSize(NODE, NODE); d:SetPoint("TOPLEFT", 7, -7)
    d.glow = d:CreateTexture(nil, "BACKGROUND")
    d.glow:SetPoint("CENTER"); d.glow:SetSize(NODE * 2.3, NODE * 2.3)
    d.glow:SetTexture(T .. "Glow"); d.glow:SetBlendMode("ADD")
    d.fill = d:CreateTexture(nil, "BORDER")
    d.fill:SetAllPoints(); d.fill:SetTexture(T .. "Disc")
    d.ring = d:CreateTexture(nil, "ARTWORK")
    d.ring:SetAllPoints(); d.ring:SetTexture(T .. "DiscEdge")
    d.icon = M.Icon(d, "check", 13, C.text, "OVERLAY")
    d.icon:SetPoint("CENTER")
    d:SetScript("OnClick", function(self) if self.step then UI:ToggleStep(self.step, not self.step.done) end end)
    d:SetScript("OnEnter", function(self) self.fill:SetAlpha(0.6); ns.CheckTooltip(self) end)
    d:SetScript("OnLeave", function(self) self.fill:SetAlpha(1); GameTooltip_Hide() end)
    r.dot = d

    r.tag = M.FS(r, 10, C.muted)
    r.tag:SetPoint("TOPLEFT", 36, -6)
    r.main = M.FS(r, 12)
    r.main:SetPoint("TOPLEFT", r.tag, "BOTTOMLEFT", 0, -2)
    r.main:SetWordWrap(true)
    r.sub = M.FS(r, 11, C.muted)
    r.sub:SetPoint("TOPLEFT", r.main, "BOTTOMLEFT", 0, -2)
    r.sub:SetWordWrap(true)

    local function Paint(v)
        local cur = r.isCurrent and 1 or 0
        r.box:Color(cur == 1 and C.ember or C.white, cur * 0.10 + 0.05 * v)
        r.rim:Color(C.gold, cur * 0.28 + 0.12 * v)
    end
    r.Paint = Paint
    r:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    r:SetScript("OnClick", function(self, btn)
        if not self.step then return end
        if btn == "LeftButton" and IsShiftKeyDown() and (self.step.quest or 0) > 0
            and ns.InsertLink(ns.QuestLink(self.step.quest, ns.StepTitle(self.step))) then return end
        if btn == "RightButton" then UI:StepMenu(self, self.step) else UI:SetWaypoint(self.step) end
    end)
    r:SetScript("OnEnter", function(self)
        M.Tween(self, "hover", 1, 0.12, Paint)
        if self.step then ns.StepTooltip(self, self.step) end
    end)
    r:SetScript("OnLeave", function(self) M.Tween(self, "hover", 0, 0.18, Paint); GameTooltip_Hide() end)
    return r
end

-- "03 - Accept - before the dungeon (skipped)"
local function TagText(s)
    local look = Look(s)
    local tag = ("%02d   "):format(s.pos) .. M.Paint(STEP_NAME[s.type] or "", look.color)
    local where = ns.StepWhere(s)
    if where then tag = tag .. "   " .. where end
    if s.skipped then tag = tag .. "   (" .. L("passée", "skipped") .. ")" end
    return tag
end

----------------------------------------------------------------------
-- Window
----------------------------------------------------------------------
function UI:Init()
    local f = CreateFrame("Frame", "DQF_Frame", UIParent)
    f.dqfSecure = true -- docked secure buttons: never hidden / resized in combat
    ns.Anim.Window(f, true)
    local size = DQF_DB.modernSize
    f:SetSize(size and size[1] or DEF_W, size and size[2] or DEF_H)
    f:SetClampedToScreen(true); f:EnableMouse(true); f:SetMovable(true); f:SetResizable(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", function(s)
        if DQF_DB.locked or InCombatLockdown() then return end
        s:StartMoving()
        UI.moving = true
    end)
    f:SetScript("OnDragStop", function() UI:StopDrag() end)
    M.Window(f, 14)
    self.frame, self.offset, self.rows, self.visible = f, 0, {}, 0
    local function Drag(region)
        region:EnableMouse(true); region:RegisterForDrag("LeftButton")
        region:SetScript("OnDragStart", function() f:GetScript("OnDragStart")(f) end)
        region:SetScript("OnDragStop", function() f:GetScript("OnDragStop")(f) end)
    end

    -- header: picture of the dungeon, progress ring, name
    local head = CreateFrame("Frame", nil, f)
    head:SetPoint("TOPLEFT", 1.5, -1.5); head:SetPoint("TOPRIGHT", -1.5, -1.5); head:SetHeight(HEAD_H)
    Drag(head)
    head:SetScript("OnMouseUp", function(s, btn) if btn == "RightButton" then UI:MainMenu(s) end end)
    head:SetScript("OnEnter", function(s)
        GameTooltip:SetOwner(s, "ANCHOR_TOP")
        GameTooltip:AddLine(L("Clic droit : menu (guides, options...)", "Right-click: menu (guides, options...)"), 1, 1, 1)
        GameTooltip:Show()
    end)
    head:SetScript("OnLeave", GameTooltip_Hide)
    head.art = head:CreateTexture(nil, "BACKGROUND")
    head.art:SetAllPoints()
    M.MaskCorners(head, head.art, 13, { "TL", "TR" })
    head.shade = M.Fade(head, "BORDER", 0, "VERTICAL", C.stone, 0.98, C.ink, 0.15)
    head.shade:SetAllPoints()
    M.MaskCorners(head, head.shade, 13, { "TL", "TR" })
    head.side = M.Fade(head, "BORDER", 1, "HORIZONTAL", C.ink, 0.75, C.ink, 0)
    head.side:SetPoint("TOPLEFT"); head.side:SetPoint("BOTTOMRIGHT", head, "BOTTOM", 40, 0)
    M.MaskCorners(head, head.side, 13, { "TL" })
    head.ring = M.Ring(head, 54)
    head.ring:SetPoint("BOTTOMLEFT", 10, 8)
    head.name = M.FS(head, 15, C.white)
    head.name:SetPoint("BOTTOMLEFT", head.ring, "RIGHT", 10, 1); head.name:SetPoint("RIGHT", -10, 0)
    head.info = M.FS(head, 11, C.muted)
    head.info:SetPoint("TOPLEFT", head.ring, "RIGHT", 10, -4); head.info:SetPoint("RIGHT", -10, 0)

    local function Btn(icon, onClick, tip, fill)
        local b = M.IconButton(head, icon, 22, onClick, tip, fill)
        b:SetFrameLevel(head:GetFrameLevel() + 4)
        b.back = b:CreateTexture(nil, "BACKGROUND", nil, -1)
        b.back:SetAllPoints(); b.back:SetTexture(T .. "Disc"); b.back:SetVertexColor(0.03, 0.025, 0.02, 0.62)
        return b
    end
    head.menu = Btn("menu", function(b) UI:MainMenu(b) end, function() return L("Guides et options", "Guides and options") end)
    head.menu:SetPoint("TOPRIGHT", -7, -7)
    head.collapse = Btn("minus", function() UI:SetCollapsed(not DQF_DB.collapsed) end,
        function() return DQF_DB.collapsed and L("Déplier", "Expand") or L("Replier", "Collapse") end)
    head.collapse:SetPoint("RIGHT", head.menu, "LEFT", -4, 0)
    head.journal = Btn("book", function() ns.Journal:Open(ns.CurrentDungeon().key) end,
        function() return L("Dungeon Home (quêtes, boss, butin, carte)", "Dungeon Home (quests, bosses, loot, map)") end)
    head.journal:SetPoint("RIGHT", head.collapse, "LEFT", -4, 0)
    head.share = Btn("share", function() ns.Group.ShareAllInChat() end,
        function() return L("Partager les quêtes de ce guide dans le chat (/p ou /bg)", "Share this guide's quests in the chat (/p or /bg)") end)
    head.share:SetPoint("RIGHT", head.journal, "LEFT", -4, 0)
    -- group preparation (UI:RefreshGroupButton uses badge and pulse)
    head.group = Btn("group", function() ns.Group.ShareAllQuests(ns.CurrentDungeon()) end,
        function(tip) ns.Group.FillGroupTooltip(tip, ns.CurrentDungeon()) end, true)
    head.group:SetPoint("RIGHT", head.share, "LEFT", -4, 0)
    head.group.badge = M.FS(head.group, 11, C.ember)
    head.group.badge:SetPoint("BOTTOMRIGHT", 3, -3)
    head.group.pulse = head.group.badge:CreateAnimationGroup()
    head.group.pulse:SetLooping("BOUNCE")
    local pa = head.group.pulse:CreateAnimation("Alpha")
    pa:SetFromAlpha(1); pa:SetToAlpha(0.35); pa:SetDuration(0.8); pa:SetSmoothing("IN_OUT")
    head.group:Hide()
    self.head = head

    -- parts of the run: before / inside / after
    local phases = CreateFrame("Frame", nil, f)
    phases:SetPoint("TOPLEFT", head, "BOTTOMLEFT", PAD, 0); phases:SetPoint("TOPRIGHT", head, "BOTTOMRIGHT", -PAD, 0)
    phases:SetHeight(PHASE_H)
    phases.list = {}
    self.phases = phases

    -- current objective
    local card = CreateFrame("Frame", nil, f)
    card:SetPoint("TOPLEFT", phases, "BOTTOMLEFT", 0, -2); card:SetPoint("TOPRIGHT", phases, "BOTTOMRIGHT", 0, -2)
    card:SetHeight(CARD_MIN)
    Drag(card)
    M.Box(card, { r = 11, fill = { { 0.29, 0.175, 0.06 }, 0.9 }, fill2 = { { 0.12, 0.085, 0.045 }, 0.9 }, edge = { C.gold, 0.55 },
        halo = { C.ember, 0.16, 12, "ADD" } })
    card:SetScript("OnMouseUp", function(s, btn)
        if btn == "RightButton" and ns.state and ns.state.step then UI:StepMenu(s, ns.state.step) end
    end)
    card:SetScript("OnEnter", function(s) if ns.state and ns.state.step then ns.StepTooltip(s, ns.state.step) end end)
    card:SetScript("OnLeave", GameTooltip_Hide)
    card.disc = card:CreateTexture(nil, "ARTWORK")
    card.disc:SetSize(30, 30); card.disc:SetPoint("TOPLEFT", 9, -10); card.disc:SetTexture(T .. "Disc")
    card.icon = M.Icon(card, "star", 19, C.ink, "OVERLAY")
    card.icon:SetPoint("CENTER", card.disc)
    card.label = M.FS(card, 10, C.gold)
    card.label:SetPoint("TOPLEFT", 48, -9); card.label:SetWordWrap(true)
    card.main = M.FS(card, 14, C.white)
    card.main:SetPoint("TOPLEFT", card.label, "BOTTOMLEFT", 0, -4); card.main:SetWordWrap(true)
    card.sub = M.FS(card, 12)
    card.sub:SetPoint("TOPLEFT", card.main, "BOTTOMLEFT", 0, -3); card.sub:SetWordWrap(true)
    card.check = M.IconButton(card, "check", 28, function(b) UI:ToggleStep(b.step, true) end,
        function() return L("Marquer comme faite", "Mark as done") end)
    card.check:SetPoint("TOPRIGHT", -9, -10)
    card.check.ring = card.check:CreateTexture(nil, "BORDER")
    card.check.ring:SetAllPoints(); card.check.ring:SetTexture(T .. "DiscEdge")
    card.check.ring:SetVertexColor(C.gold[1], C.gold[2], C.gold[3], 0.6)
    card.objectives = {}
    M.Sweep(card)
    self.card = card

    -- footer
    local foot = CreateFrame("Frame", nil, f)
    foot:SetPoint("BOTTOMLEFT", 2, 2); foot:SetPoint("BOTTOMRIGHT", -2, 2); foot:SetHeight(FOOT_H)
    Drag(foot)
    foot.text = M.FS(foot, 10, C.dim)
    foot.text:SetPoint("LEFT", 12, 1)
    local grip = M.Grip(foot, function()
        if DQF_DB.locked or DQF_DB.collapsed or InCombatLockdown() then return end
        UI:AnchorTopLeft() -- keep the top-left corner fixed while resizing
        f:StartSizing("BOTTOMRIGHT")
        UI.sizing = true
    end, function() UI:StopDrag() end)
    grip:SetPoint("BOTTOMRIGHT", -3, 3)
    self.foot = foot

    -- timeline
    local list = CreateFrame("Frame", nil, f)
    list:SetPoint("TOPLEFT", card, "BOTTOMLEFT", 0, -GAP); list:SetPoint("TOPRIGHT", card, "BOTTOMRIGHT", 0, -GAP)
    list:SetPoint("BOTTOM", foot, "TOP", 0, 2)
    list:EnableMouseWheel(true)
    list:SetScript("OnMouseWheel", function(_, d) UI:Scroll(-d) end)
    self.list = list
    -- the rows are cut at the bottom of the list
    self.rowBox = CreateFrame("Frame", nil, list)
    self.rowBox:SetAllPoints()
    self.rowBox:SetClipsChildren(true)
    local bar = CreateFrame("Slider", nil, list)
    bar:SetOrientation("VERTICAL")
    bar:SetWidth(5)
    bar:SetPoint("TOPRIGHT", 5, -2); bar:SetPoint("BOTTOMRIGHT", 5, 2)
    M.Solid(bar, "BACKGROUND", C.white, 0.05):SetAllPoints()
    bar:SetThumbTexture(M.WHITE)
    bar:GetThumbTexture():SetSize(5, 34)
    M.Hover(bar, function(v) bar:GetThumbTexture():SetVertexColor(C.gold[1], C.gold[2], C.gold[3], 0.45 + 0.5 * v) end)
    bar:SetValueStep(1)
    bar:SetObeyStepOnDrag(true)
    bar:SetMinMaxValues(0, 0)
    bar:EnableMouseWheel(true)
    bar:SetScript("OnMouseWheel", function(_, d) UI:Scroll(-d) end)
    bar:SetScript("OnValueChanged", function(_, v, userInput)
        if not userInput or UI.updatingBar then return end
        v = math.floor(v + 0.5)
        if v ~= UI.offset then UI.offset = v; UI:OnUpdate(ns.state) end
    end)
    self.bar = bar

    list:SetScript("OnSizeChanged", function() UI:Layout() end)
    self:RestorePosition()
    self:ApplySettings()
    self:SetCollapsed(DQF_DB.collapsed, true)
    f:Hide() -- always closed at login and reload
    f:HookScript("OnShow", function() if ns.Arrow then ns.Arrow:FollowWindow() end end)
    f:HookScript("OnHide", function() if ns.Arrow then ns.Arrow:FollowWindow() end end)
end

function UI:ApplyAccent() end

-- the size of this window is saved apart from the Classic one
local StopDrag = UI.StopDrag
function UI:StopDrag()
    local sizing, classic = self.sizing, DQF_DB.size
    StopDrag(self)
    if sizing and not self.sizing then DQF_DB.modernSize, DQF_DB.size = DQF_DB.size, classic end
end

local function Collapsed() return math.ceil(HEAD_H + PHASE_H + 4 + UI.card:GetHeight() + PAD + 2) end

function UI:SetCollapsed(collapsed, init)
    if InCombatLockdown() and not init then return end
    DQF_DB.collapsed = collapsed and true or false
    local f = self.frame
    local minH = DQF_DB.collapsed and (HEAD_H + PHASE_H) or (HEAD_H + PHASE_H + CARD_MIN + GAP + 3 * ROW_MIN + FOOT_H + 12)
    if f.SetResizeBounds then f:SetResizeBounds(MIN_W, minH, MAX_W, MAX_H)
    else f:SetMinResize(MIN_W, minH); f:SetMaxResize(MAX_W, MAX_H) end
    self.head.collapse:SetIcon(DQF_DB.collapsed and "plus" or "minus")
    local full = math.max(minH, DQF_DB.modernSize and DQF_DB.modernSize[2] or DEF_H)
    if init or not f:IsShown() then
        self.list:SetShown(not DQF_DB.collapsed)
        self.foot:SetShown(not DQF_DB.collapsed)
        f:SetHeight(DQF_DB.collapsed and Collapsed() or full)
        if ns.state then self:OnUpdate(ns.state) end
    elseif DQF_DB.collapsed then
        self.list:Hide(); self.foot:Hide()
        ns.Anim.Height(f, Collapsed(), function() if ns.state then UI:OnUpdate(ns.state) end end)
    else
        ns.Anim.Height(f, full, function()
            if DQF_DB.collapsed then return end
            UI.list:Show(); UI.foot:Show()
            ns.Anim.FadeIn(UI.list); ns.Anim.FadeIn(UI.foot)
            if ns.state then UI:OnUpdate(ns.state) end
        end)
    end
end

----------------------------------------------------------------------
-- Drawing
----------------------------------------------------------------------
function UI:RenderPhases(st)
    local box = self.phases
    local list = M.Phases(st.dungeon.list)
    local w = box:GetWidth()
    if not w or w <= 0 then return end
    local now = st.step and (st.step.phase or 0)
    local n = math.max(1, #list)
    local seg = (w - (n - 1) * 6) / n
    for i, e in ipairs(list) do
        local p = box.list[i]
        if not p then
            p = CreateFrame("Frame", nil, box)
            p:SetHeight(PHASE_H)
            p.bar = M.Bar(p, 5)
            p.bar:SetPoint("TOPLEFT", 0, -4); p.bar:SetPoint("TOPRIGHT", 0, -4)
            p.text = M.FS(p, 10, C.muted)
            p.text:SetPoint("TOPLEFT", 1, -13); p.text:SetPoint("RIGHT")
            box.list[i] = p
        end
        p:ClearAllPoints()
        p:SetPoint("TOPLEFT", (i - 1) * (seg + 6), 0)
        p:SetWidth(seg)
        local over = e.total > 0 and e.done >= e.total
        local color = over and C.green or (e.phase == now and C.gold or C.muted)
        p.text:SetText(M.PhaseName(e.phase) .. "  " .. e.done .. "/" .. e.total)
        p.text:SetTextColor(color[1], color[2], color[3])
        p.bar:Set(e.total > 0 and e.done / e.total or 1, over and C.green or C.gold)
        p:Show()
    end
    for i = #list + 1, #box.list do box.list[i]:Hide() end
end

-- lines "text + bar" of the objectives of the current quest; returns their height
local function RenderObjectives(card, step, width, y)
    local n, h = 0, 0
    local list = step and step.type == "do" and not step.rep and (step.quest or 0) > 0 and ns.Progress.Objectives(step.quest) or {}
    for i = 1, math.min(5, #list) do
        local o = list[i]
        local l = card.objectives[i]
        if not l then
            l = CreateFrame("Frame", nil, card)
            l.text = M.FS(l, 11)
            l.text:SetPoint("TOPLEFT"); l.text:SetPoint("RIGHT")
            l.bar = M.Bar(l, 4)
            l.bar:SetPoint("BOTTOMLEFT"); l.bar:SetPoint("BOTTOMRIGHT")
            l:SetHeight(20)
            card.objectives[i] = l
        end
        l:ClearAllPoints()
        l:SetPoint("TOPLEFT", 48, -(y + h + 4))
        l:SetWidth(width)
        l.text:SetText(o.text or "")
        local c = o.done and C.green or C.text
        l.text:SetTextColor(c[1], c[2], c[3])
        local have, need = tostring(o.text or ""):match("(%d+)%s*/%s*(%d+)")
        have, need = tonumber(have), tonumber(need)
        l.bar:Set(o.done and 1 or (have and need and need > 0 and have / need or 0), o.done and C.green or C.gold)
        l:Show()
        n, h = n + 1, h + 25
    end
    for i = n + 1, #card.objectives do card.objectives[i]:Hide() end
    return h
end

function UI:RenderCard(st)
    local c, d = self.card, st.dungeon
    local full = c:GetWidth() - 48 - 12
    local s = nil
    local label, main, sub, icon, color = "", "", "", "star", C.muted
    if d.comingSoon then
        label, icon = L("BIENTÔT DISPONIBLE", "COMING SOON"), "lock"
        main, sub = L("Guide en préparation", "Guide in preparation"),
            L("Ce donjon n'est pas encore ouvert sur Forever.", "This dungeon is not open on Forever yet.")
    elseif d.faction and d.faction ~= UnitFactionGroup("player") then
        label, icon, color = L("DONJON RÉSERVÉ", "FACTION ONLY"), "lock", C.red
        main = L("Donjon réservé à la faction : ", "Dungeon for faction: ") .. d.faction
    elseif st.step then
        s = st.step
        icon, color = Look(s).icon, Look(s).color
        label = L("OBJECTIF ACTUEL", "CURRENT OBJECTIVE")
        local where = ns.StepWhere(s)
        if where then label = label .. "   " .. M.Paint(where, C.muted) end
        main, sub = ns.StepLines(s)
        local req = ns.Questie.RequiredLevel(s.quest)
        if req and s.type ~= "accept" and UnitLevel("player") < req then
            sub = ("|cffff4444" .. L("Niveau %d requis", "Level %d required") .. "|r - %s"):format(req, sub or "")
        end
    elseif #(d.list or {}) == 0 then
        label, main = L("AUCUNE QUÊTE", "NO QUEST"), L("Pas de quête pour ta faction dans ce donjon.", "No quest for your faction in this dungeon.")
    elseif d.repeatable then -- repeatable quests are never "completed"
        label, main, icon = L("QUÊTES RÉPÉTABLES", "REPEATABLE QUESTS"), L("Rien à faire pour l'instant", "Nothing to do for now"), "refresh"
    else
        label, main = L("TERMINÉ", "DONE"), L("Toutes les quêtes sont faites !", "All quests completed!")
        icon, color = "check", C.green
    end
    -- the objectives have their own lines: the sub line is the quest title
    local objH = 0
    local textW = full - (s and 34 or 0)
    if s and s.type == "do" and not s.rep then
        local obj = (s.quest or 0) > 0 and ns.Progress.Objectives(s.quest)
        if obj and #obj > 0 then
            local req = ns.Questie.RequiredLevel(s.quest)
            sub = ns.StepTitle(s)
            if req and UnitLevel("player") < req then
                sub = ("|cffff4444" .. L("Niveau %d requis", "Level %d required") .. "|r - %s"):format(req, sub)
            end
        end
    end
    c.disc:SetVertexColor(color[1], color[2], color[3])
    M.SetIcon(c.icon, icon, 19)
    c.label:SetWidth(textW); c.main:SetWidth(textW); c.sub:SetWidth(textW)
    c.label:SetText(label); c.main:SetText(main or ""); c.sub:SetText(sub or "")
    c.label:SetTextColor(s and C.gold[1] or color[1], s and C.gold[2] or color[2], s and C.gold[3] or color[3])
    c.check.step = s
    c.check:SetShown(s ~= nil)
    local h = 9 + c.label:GetStringHeight() + 4 + c.main:GetStringHeight()
    if (sub or "") ~= "" then h = h + 3 + c.sub:GetStringHeight() end
    objH = RenderObjectives(c, s, full, h)
    c:SetHeight(math.max(CARD_MIN, math.ceil(h + objH + 11)))
    -- new objective: a light crosses the card
    if self.lastStep ~= s then
        if self.lastStep ~= nil and s and c:IsVisible() then c:PlaySweep() end
        self.lastStep = s
    end
end

local ROW_GAP = 2
function UI:FillRow(r, s, cur, draw, isFirst, isLast)
    local textW = self.list:GetWidth() - 36 - 16
    local main, sub = ns.StepLines(s)
    r.main:SetWidth(textW); r.sub:SetWidth(textW)
    r.tag:SetWidth(textW); r.tag:SetWordWrap(true)
    r.tag:SetText(TagText(s))
    r.main:SetText(main or ""); r.sub:SetText(sub or "")
    if draw then
        local look, d = Look(s), r.dot
        r.isCurrent = s.pos == cur
        r.Paint(r.dqfTween and r.dqfTween.hover or 0)
        d.step = s
        local col = s.done and C.green or (r.isCurrent and C.gold or look.color)
        d.glow:SetVertexColor(col[1], col[2], col[3], r.isCurrent and 0.65 or 0)
        if s.done or r.isCurrent then
            d.fill:SetVertexColor(col[1], col[2], col[3], 1)
            d.icon:SetVertexColor(0.08, 0.06, 0.03)
        else
            d.fill:SetVertexColor(0.07, 0.055, 0.04, 1)
            d.icon:SetVertexColor(col[1], col[2], col[3])
        end
        d.ring:SetVertexColor(col[1], col[2], col[3], (s.done or r.isCurrent) and 1 or 0.6)
        M.SetIcon(d.icon, s.done and "check" or look.icon, 13)
        local lc, la = s.done and C.green or C.gold, s.done and 0.55 or 0.16
        r.lineTop:SetColorTexture(lc[1], lc[2], lc[3], la); r.lineBot:SetColorTexture(lc[1], lc[2], lc[3], la)
        r.lineTop:SetShown(not isFirst); r.lineBot:SetShown(not isLast)
        local a = (s.done or s.skipped) and 0.5 or 1
        r.main:SetAlpha(a); r.sub:SetAlpha(a); r.tag:SetAlpha(a); d:SetAlpha(s.skipped and 0.5 or 1)
    end
    local h = 6 + r.tag:GetStringHeight() + 2 + r.main:GetStringHeight()
        + ((sub or "") ~= "" and (2 + r.sub:GetStringHeight()) or 0) + 8
    return math.max(ROW_MIN, math.ceil(h))
end

function UI:OnUpdate(st, jump)
    if not self.frame or not self.frame:IsShown() then return end
    local d, cur = st.dungeon, st.cur
    local h = self.head
    if self.artOf ~= d then
        self.artOf = d
        if d.art then h.art:SetTexture(d.art) else h.art:SetTexture(d.icon) end
        h.art:SetVertexColor(d.art and 1 or 0.45, d.art and 1 or 0.4, d.art and 1 or 0.35)
    end
    if d.art then M.Cover(h.art, d, math.max(1, h:GetWidth()), HEAD_H)
    else h.art:SetTexCoord(0.1, 0.9, 0.4, 0.6) end
    h.name:SetText(d.name)
    h.info:SetText(("%s %s"):format(L("Niveaux", "Levels"), d.levels))
    h.ring:Set(st.total > 0 and st.done / st.total or 0, st.total > 0 and st.done >= st.total and C.green or C.gold)
    h.ring.text:SetText(("%d/%d"):format(st.done, st.total))
    self:RefreshGroupButton(d)
    self.foot.text:SetText("DQF v" .. ns.VERSION)
    self:RenderPhases(st)
    self:RenderCard(st)
    if DQF_DB.collapsed then
        local want = Collapsed()
        if math.abs(self.frame:GetHeight() - want) > 0.5 and not InCombatLockdown() then ns.Anim.Height(self.frame, want) end
        return
    end

    local listW = self.list:GetWidth()
    if not listW or listW <= 0 then return end
    -- rows have variable heights: find how many fit from the end (max offset)
    local display = self:DisplayList(d)
    local avail = self.list:GetHeight() - 2
    self.measure = self.measure or CreateRow(self.rowBox)
    self.measure:Hide()
    local used, fitEnd = 0, 0
    for i = #display, 1, -1 do
        used = used + self:FillRow(self.measure, display[i]) + ROW_GAP
        if used > avail and fitEnd > 0 then break end
        fitEnd = fitEnd + 1
    end
    local maxOffset = math.max(0, #display - fitEnd)
    if jump and DQF_DB.autoFollow and st.step then
        for i, s in ipairs(display) do
            if s == st.step then self.offset = math.min(i - 1, maxOffset) break end
        end
    end
    self.offset = math.min(self.offset, maxOffset)
    self.maxOffset = maxOffset
    local y, n = 0, 0
    for idx = self.offset + 1, #display do
        local r = self.rows[n + 1]
        if not r then r = CreateRow(self.rowBox); self.rows[n + 1] = r end
        local rh = self:FillRow(r, display[idx], cur, true, idx == 1, idx == #display)
        -- last row: cut by the bottom of the list, unless almost nothing would show
        local cut = -y + rh > avail + 2
        if n > 0 and cut and avail + y < 26 then break end
        n = n + 1
        r.step = display[idx]
        r:ClearAllPoints()
        r:SetPoint("TOPLEFT", 0, y)
        r:SetPoint("RIGHT", maxOffset > 0 and -6 or 0, 0)
        r:SetHeight(rh)
        r:Show()
        y = y - rh - ROW_GAP
        if cut then break end
    end
    for i = n + 1, #self.rows do self.rows[i]:Hide(); self.rows[i].step = nil end
    self.visible = n
    self.updatingBar = true
    self.bar:SetMinMaxValues(0, maxOffset)
    self.bar:SetValue(self.offset)
    self.bar:SetShown(maxOffset > 0)
    self.updatingBar = false
end

----------------------------------------------------------------------
-- Docked frames: rounded icons (the frames come from ns.DockedFrame)
----------------------------------------------------------------------
local TargetsInit = ns.Targets.Init
function ns.Targets:Init()
    TargetsInit(self)
    for _, b in ipairs(self.rows) do
        M.MaskAll(b.iconBg, b.icon, "MaskIcon")
        b.stripe:Hide()
        b:GetHighlightTexture():SetVertexColor(C.gold[1], C.gold[2], C.gold[3], 0.12)
    end
end
local ItemInit = ns.ItemButton.Init
function ns.ItemButton:Init()
    ItemInit(self)
    M.MaskAll(self.button.iconBg, self.button.icon, "MaskIcon")
    self.button:GetHighlightTexture():SetVertexColor(C.gold[1], C.gold[2], C.gold[3], 0.10)
end

----------------------------------------------------------------------
-- Guide arrow: gold arrow alone, green when close
----------------------------------------------------------------------
local ARRIVED_YARDS = 6 -- as in UI\Arrow.lua
function A:Init()
    local f = CreateFrame("Frame", "DQF_Arrow", UIParent)
    f:SetSize(44, 68)
    f:SetMovable(true); f:EnableMouse(true); f:SetClampedToScreen(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", function(s) if not DQF_DB.locked then s:StartMoving() end end)
    f:SetScript("OnDragStop", function(s)
        s:StopMovingOrSizing()
        local p, _, rp, x, y = s:GetPoint()
        DQF_DB.arrowPos = { p, rp, x, y }
    end)
    f:SetScript("OnMouseUp", function(_, btn) if btn ~= "RightButton" then return end
        A:Toggle(false)
        ns.Options.Refresh()
        DEFAULT_CHAT_FRAME:AddMessage("|cff33ff99DQF|r " .. L(
            "flèche masquée. Elle revient quand tu suis un guide, ou avec /dqf arrow.",
            "arrow hidden. It comes back when you follow a guide, or with /dqf arrow."))
    end)
    f.shadow = f:CreateTexture(nil, "BACKGROUND")
    f.shadow:SetSize(37, 37); f.shadow:SetPoint("TOP", 1, -4)
    f.shadow:SetTexture(T .. "Arrow"); f.shadow:SetVertexColor(0, 0, 0, 0.6)
    f.tex = f:CreateTexture(nil, "ARTWORK")
    f.tex:SetSize(36, 36); f.tex:SetPoint("TOP", 0, -2)
    f.tex:SetTexture(T .. "Arrow")
    f.title = M.FS(f, 11, C.gold)
    f.title:SetPoint("TOP", f.tex, "BOTTOM", 0, -3)
    f.title:SetWidth(210); f.title:SetJustifyH("CENTER")
    f.dist = M.FS(f, 11, C.white)
    f.dist:SetPoint("TOP", f.title, "BOTTOM", 0, -2); f.dist:SetJustifyH("CENTER")
    f.elapsed = 0
    f:SetScript("OnUpdate", function(s, e)
        s.elapsed = s.elapsed + e
        if s.elapsed < 0.05 then return end
        s.elapsed = 0
        ns.Timed("Arrow:Tick", A.Tick, A)
    end)
    f:SetScript("OnShow", function() M.Tween(f, "alpha", 1, 0.25, function(v) f:SetAlpha(v) end, 0) end)
    self.frame = f
    f:SetScale(DQF_DB.arrowScale or 1)
    self:RestorePosition()
    self:Refresh()
end

-- Following a guide (button or menu) brings the arrow back: a right-click on
-- it switches it off for good, and the player then finds a guide without arrow
local SelectDungeon = UI.SelectDungeon
function UI:SelectDungeon(key)
    if not DQF_DB.arrowShown then
        DQF_DB.arrowShown = true
        ns.Options.Refresh()
    end
    SelectDungeon(self, key)
end

local Tick = A.Tick
function A:Tick()
    local f = self.frame
    Tick(self)
    f.shadow:SetAlpha(f.tex:GetAlpha() * 0.6)
end

function A:Point(pc, px, py, mapID, x, y)
    local f = self.frame
    local tc, tx, ty = ns.WorldPos(mapID, x, y)
    local facing = GetPlayerFacing()
    if not (tc and pc and facing) or tc ~= pc then
        -- other continent / unknown position: no direction
        f.tex:SetAlpha(0.3); f.tex:SetRotation(0); f.shadow:SetRotation(0); f.tex:SetVertexColor(1, 1, 1)
        f.dist:SetText(ns.ZoneName(mapID))
        return
    end
    local dx, dy = tx - px, ty - py
    local dist = math.sqrt(dx * dx + dy * dy)
    f.tex:SetAlpha(1)
    if dist < ARRIVED_YARDS then
        f.tex:SetRotation(0); f.shadow:SetRotation(0)
        f.tex:SetVertexColor(C.green[1], C.green[2], C.green[3])
        f.dist:SetText(L("Arrivé !", "Arrived!"))
        return
    end
    local angle = math.atan2(dy, dx) - facing
    f.tex:SetRotation(angle); f.shadow:SetRotation(angle)
    local g = math.max(0, math.min(1, 1 - dist / 300)) -- gold far away, green when close
    local col = { C.gold[1] + (C.green[1] - C.gold[1]) * g, C.gold[2] + (C.green[2] - C.gold[2]) * g, C.gold[3] + (C.green[3] - C.gold[3]) * g }
    f.tex:SetVertexColor(col[1], col[2], col[3])
    f.dist:SetText(string.format(L("%d mètres", "%d yards"), dist))
end
end)
