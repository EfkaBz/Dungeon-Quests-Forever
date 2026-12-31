local _, ns = ...
local L = ns.L
local M = ns.Modern
local C, T = M.C, M.T

-- Default theme: Dungeon Home (big window). A rail on the left, a "stage"
-- with the picture of the dungeon behind the top of the page, and the pages.
-- Navigation, history and saved state: UI\Journal\Journal.lua.

ns.OnModern(function()
local J, W = ns.Journal, ns.Widgets

local RAIL, TOP_H, HEAD_H, STAGE_H = 76, 50, 176, 330
local MIN_W, MIN_H, MAX_W, MAX_H = 880, 540, 1500, 1050
M.STAGE_H = STAGE_H

local function State() return DQF_DB.journal end

----------------------------------------------------------------------
-- Stage: picture of a dungeon behind the page (two layers: cross-fade),
-- slow zoom, sparks
----------------------------------------------------------------------
local function BuildStage(f)
    local s = CreateFrame("Frame", nil, f)
    s:SetPoint("TOPLEFT", RAIL, -1.5); s:SetPoint("TOPRIGHT", -1.5, -1.5); s:SetHeight(STAGE_H)
    s.layers = {}
    for i = 1, 2 do
        local t = s:CreateTexture(nil, "BACKGROUND", nil, i)
        t:SetAllPoints(); t:SetAlpha(0)
        M.MaskCorners(s, t, 13, { "TR" })
        M.MaskAll(s, t, "MaskFade", s)
        s.layers[i] = t
    end
    local top = M.Fade(s, "BORDER", 0, "VERTICAL", C.ink, 0, C.ink, 0.82)
    top:SetPoint("TOPLEFT"); top:SetPoint("TOPRIGHT"); top:SetHeight(100)
    M.MaskCorners(s, top, 13, { "TR" })
    local left = M.Fade(s, "BORDER", 1, "HORIZONTAL", C.ink, 0.86, C.ink, 0)
    left:SetPoint("TOPLEFT"); left:SetPoint("BOTTOMRIGHT", s, "BOTTOM", 60, 0)
    M.MaskAll(s, left, "MaskFade", s)
    -- darker where the page starts
    local bottom = M.Fade(s, "BORDER", 2, "VERTICAL", C.ink, 0.75, C.ink, 0)
    bottom:SetPoint("BOTTOMLEFT"); bottom:SetPoint("BOTTOMRIGHT"); bottom:SetHeight(230)
    M.MaskAll(s, bottom, "MaskFade", s)
    s.embers = M.Embers(s, 14, 170)
    s.time = 0
    s:SetScript("OnUpdate", function(self, e)
        self.time = self.time + e
        if self.time - (self.drawn or 0) < 0.03 then return end
        self.drawn = self.time
        self:Frame()
    end)
    function s:Frame()
        local zoom = 1.06 + 0.05 * math.sin(self.time / 9)
        for _, t in ipairs(self.layers) do
            if t.dungeon and t.dungeon.art and t:GetAlpha() > 0 then
                M.Cover(t, t.dungeon, math.max(1, self:GetWidth()), STAGE_H, zoom)
            end
        end
    end
    -- d = dungeon to show (nil: nothing)
    function s:Set(d)
        if d and not d.art then d = nil end
        if self.dungeon == d and self.ready then return end
        self.dungeon, self.ready = d, true
        local back, front = self.layers[1], self.layers[2]
        self.layers[1], self.layers[2] = front, back -- the new picture goes on the other layer
        if d then
            back:SetTexture(d.art)
            back.dungeon = d
        end
        M.Tween(back, "alpha", d and 1 or 0, 0.6, function(v) back:SetAlpha(v) end)
        M.Tween(front, "alpha", 0, 0.6, function(v) front:SetAlpha(v) end)
        self:Frame()
    end
    return s
end
function J:SetStage(d) if self.stage then self.stage:Set(d) end end

----------------------------------------------------------------------
-- Rail
----------------------------------------------------------------------
local function RailButton(parent, icon, label, onClick, tip)
    local b = CreateFrame("Button", nil, parent)
    b:SetSize(RAIL - 12, 54)
    b.box = M.Slice(b, "RoundFill", "BACKGROUND", 0, 11)
    b.glow = b:CreateTexture(nil, "BACKGROUND", nil, 1)
    b.glow:SetSize(78, 60); b.glow:SetPoint("CENTER", 0, 6)
    b.glow:SetTexture(T .. "Glow"); b.glow:SetBlendMode("ADD")
    b.mark = b:CreateTexture(nil, "ARTWORK")
    b.mark:SetTexture(M.WHITE); b.mark:SetSize(3, 26); b.mark:SetPoint("LEFT", -5, 0)
    b.icon = M.Icon(b, icon, 24)
    b.icon:SetPoint("TOP", 0, -7)
    b.text = M.FS(b, 10)
    b.text:SetPoint("BOTTOM", 0, 6); b.text:SetWidth(RAIL - 12); b.text:SetJustifyH("CENTER")
    b.text:SetText(label)
    b.on, b.tip, b.tipAnchor = 0, tip, "ANCHOR_RIGHT"
    local function Paint()
        local v, on = b.dqfTween and b.dqfTween.hover or 0, b.on
        local k = math.max(on, v * 0.6)
        b.box:Color(C.gold, 0.05 * v + 0.10 * on)
        b.glow:SetVertexColor(C.ember[1], C.ember[2], C.ember[3], 0.42 * on)
        b.mark:SetVertexColor(C.gold[1], C.gold[2], C.gold[3], on)
        for _, r in ipairs({ b.icon, b.text }) do
            r[r.SetTextColor and "SetTextColor" or "SetVertexColor"](r,
                C.muted[1] + (C.gold[1] - C.muted[1]) * k, C.muted[2] + (C.gold[2] - C.muted[2]) * k, C.muted[3] + (C.gold[3] - C.muted[3]) * k)
        end
    end
    M.Hover(b, Paint)
    b:SetScript("OnClick", function() PlaySound(841); onClick() end)
    function b:SetSelected(sel)
        M.Tween(self, "on", sel and 1 or 0, 0.25, function(v) b.on = v; Paint() end)
    end
    return b
end

function J:BuildSideTabs()
    local rail = CreateFrame("Frame", nil, self.frame)
    rail:SetPoint("TOPLEFT", 1.5, -1.5); rail:SetPoint("BOTTOMLEFT", 1.5, 1.5); rail:SetWidth(RAIL - 1.5)
    rail.bg = M.Solid(rail, "BACKGROUND", C.black, 0.34)
    rail.bg:SetAllPoints()
    M.MaskCorners(rail, rail.bg, 13, { "TL", "BL" })
    local line = M.Fade(rail, "BORDER", 0, "VERTICAL", C.gold, 0.05, C.gold, 0.35)
    line:SetPoint("TOPRIGHT", 0, -14); line:SetPoint("BOTTOMRIGHT", 0, 14); line:SetWidth(1)
    local logo = rail:CreateTexture(nil, "ARTWORK")
    logo:SetSize(42, 42); logo:SetPoint("TOP", 0, -12)
    logo:SetTexture("Interface\\AddOns\\Dungeon_Quests_Forever\\Media\\icon")
    M.MaskAll(rail, logo, "MaskIcon")
    self.rail, self.sideTabs = rail, {}
    local list = {
        { "dungeons", "dungeon", L("Donjons", "Dungeons") }, { "raids", "raid", L("Raids", "Raids") },
        { "attunement", "key", L("Accès", "Access") }, { "overworld", "world", L("Monde", "World") },
    }
    for i, e in ipairs(list) do
        local b = RailButton(rail, e[2], e[3], function()
            J.pages.home:SetCategory(e[1])
            J:ShowHome()
        end, J.CategoryLabel(e[1]))
        b.cat = e[1]
        b:SetPoint("TOP", 0, -68 - (i - 1) * 58)
        self.sideTabs[i] = b
    end
    local options = RailButton(rail, "options", L("Options", "Options"), function() ns.Options:Toggle() end, L("Options", "Options"))
    options:SetPoint("BOTTOM", 0, 10)
    self.lootTab = RailButton(rail, "filter", L("Butin", "Loot"), function() ns.LootFilter:Toggle() end,
        L("Filtrer le butin des boss : recettes, classe, statistiques.", "Filter boss loot: recipes, class, stats."))
    self.lootTab:SetPoint("BOTTOM", options, "TOP", 0, 4)
end

function J:RefreshSideTabs()
    if not self.sideTabs then return end
    local cat = State().homeCategory or "dungeons"
    if self.view == "dungeon" and self.dungeon then cat = ns.Category(self.dungeon) end
    for _, t in ipairs(self.sideTabs) do t:SetSelected(t.cat == cat and self.view ~= "results") end
    self.lootTab:SetSelected(ns.LootFilter:IsActive())
end

----------------------------------------------------------------------
-- Title bar
----------------------------------------------------------------------
local function SearchBox(top)
    local box = CreateFrame("EditBox", nil, top)
    box:SetSize(230, 26)
    box.bg = M.Pill(box, 26, "BACKGROUND")
    box.rim = M.Pill(box, 26, "BORDER", 0, "PillEdge")
    box:SetFontObject("GameFontHighlightSmall")
    box:SetTextInsets(30, 28, 0, 0)
    box:SetAutoFocus(false)
    box:SetMaxLetters(60)
    box.icon = M.Icon(box, "search", 15, C.gold)
    box.icon:SetPoint("LEFT", 10, 0)
    box.hint = M.FS(box, 11, C.muted)
    box.hint:SetPoint("LEFT", 31, 0)
    box.clear = M.IconButton(box, "close", 18, function() box:SetText(""); box:ClearFocus() end)
    box.clear:SetPoint("RIGHT", -5, 0)
    box.focus = 0
    local function Paint()
        local v = math.max(box.focus, box.dqfTween and box.dqfTween.hover or 0)
        box.bg:Color(C.ink, 0.72)
        box.rim:Color(C.gold, 0.28 + 0.55 * v)
    end
    M.Hover(box, Paint)
    box.tip, box.tipAnchor = function() return L("Rechercher (donjon, boss, objet, quête)", "Search (dungeon, boss, item, quest)") end, "ANCHOR_BOTTOM"
    box:SetScript("OnEscapePressed", function(s) s:SetText(""); s:ClearFocus() end)
    box:SetScript("OnEnterPressed", function(s) s:ClearFocus(); J:Search(s:GetText()) end)
    box:SetScript("OnTextChanged", function(s, user)
        local empty = s:GetText() == ""
        s.hint:SetShown(empty and not s:HasFocus()); s.clear:SetShown(not empty)
        if not user then return end
        s.pending = (s.pending or 0) + 1
        local n = s.pending
        C_Timer.After(0.35, function()
            if n == s.pending and s:GetText() ~= "" then J:Search(s:GetText()) end
        end)
    end)
    box:SetScript("OnEditFocusGained", function(s) s.hint:Hide(); M.Tween(s, "focus", 1, 0.15, function(v) s.focus = v; Paint() end) end)
    box:SetScript("OnEditFocusLost", function(s)
        s.hint:SetShown(s:GetText() == "")
        M.Tween(s, "focus", 0, 0.2, function(v) s.focus = v; Paint() end)
    end)
    box.clear:Hide()
    return box
end

local function BuildTop(f)
    local top = CreateFrame("Frame", nil, f)
    top:SetPoint("TOPLEFT", RAIL, -1.5); top:SetPoint("TOPRIGHT", -1.5, -1.5); top:SetHeight(TOP_H)
    top:SetFrameLevel(f:GetFrameLevel() + 40)
    top:EnableMouse(true); top:RegisterForDrag("LeftButton")
    top:SetScript("OnDragStart", function() f:GetScript("OnDragStart")(f) end)
    top:SetScript("OnDragStop", function() f:GetScript("OnDragStop")(f) end)
    top:SetScript("OnMouseUp", function(_, btn) if btn == "RightButton" then J:Back() end end)
    top.back = M.IconButton(top, "back", 28, function() J:Back() end,
        function() return L("Retour (ou clic droit dans le vide)", "Back (or right-click an empty area)") end)
    top.back:SetPoint("LEFT", 14, 0)
    top.title = M.FS(top, 14, C.white)
    top.title:SetPoint("LEFT", top.back, "RIGHT", 10, 0)
    top.version = M.FS(top, 10, C.muted)
    top.version:SetPoint("BOTTOMLEFT", top.title, "BOTTOMRIGHT", 7, 1)
    top.version:SetText("v" .. ns.VERSION)
    top.close = M.IconButton(top, "close", 28, function() ns.Anim.Hide(f) end, function() return CLOSE or "Close" end)
    top.close:SetPoint("RIGHT", -12, 0)
    top.lang = M.Dropdown(top, 66, 26, "world", J.LangItems,
        function() return L("Langue de l'addon (recharge l'interface)", "Addon language (reloads the UI)") end)
    top.lang:SetPoint("RIGHT", top.close, "LEFT", -10, 0)
    top.theme = M.Dropdown(top, 120, 26, "palette", ns.UIThemeItems,
        function() return L("Thème de l'addon (recharge l'interface)", "Addon theme (reloads the UI)") end)
    top.theme:SetPoint("RIGHT", top.lang, "LEFT", -8, 0)
    top.bug = ns.BugButton(top)
    top.bug:SetPoint("RIGHT", top.theme, "LEFT", -8, 0)
    top.search = SearchBox(top)
    top.search:SetPoint("RIGHT", top.bug, "LEFT", -10, 0)
    return top
end

----------------------------------------------------------------------
-- Header of a dungeon: ring, name, actions, ribbon of the run, tabs
----------------------------------------------------------------------
local function Tab(parent, onClick)
    local t = CreateFrame("Button", nil, parent)
    t:SetSize(90, 28)
    t.bg = M.Pill(t, 28, "BACKGROUND")
    t.rim = M.Pill(t, 28, "BORDER", 0, "PillEdge")
    t.text = M.FS(t, 13)
    t.text:SetPoint("CENTER")
    t.on = 0
    local function Paint()
        local v, on = t.dqfTween and t.dqfTween.hover or 0, t.on
        t.bg:Color({ 0.10 + 0.90 * on, 0.08 + 0.70 * on, 0.055 + 0.10 * on }, 0.55 + 0.45 * on)
        t.rim:Color(C.gold, 0.18 + 0.4 * v + 0.4 * on)
        t.text:SetTextColor(C.text[1] * (1 - on) + 0.12 * on, C.text[2] * (1 - on) + 0.07 * on, C.text[3] * (1 - on) + 0.01 * on)
        t.text:SetShadowColor(0, 0, 0, 0.8 * (1 - on))
    end
    M.Hover(t, Paint)
    t:SetScript("OnClick", function() PlaySound(841); onClick() end)
    function t:SetSelected(sel) M.Tween(self, "on", sel and 1 or 0, 0.2, function(v) t.on = v; Paint() end) end
    function t:SetLabel(s) self.text:SetText(s); self:SetWidth(math.ceil(self.text:GetStringWidth()) + 34) end
    return t
end

local function BuildHead(f)
    local h = CreateFrame("Frame", nil, f)
    h:SetPoint("TOPLEFT", RAIL + 18, -TOP_H - 2); h:SetPoint("TOPRIGHT", -20, -TOP_H - 2); h:SetHeight(HEAD_H)
    h.ring = M.Ring(h, 68)
    h.ring:SetPoint("TOPLEFT", 0, -2)
    h.name = M.FS(h, 26, C.white)
    h.name:SetPoint("TOPLEFT", h.ring, "TOPRIGHT", 16, -4)
    h.info = M.Chips(h, 20)
    h.info:SetPoint("TOPLEFT", h.name, "BOTTOMLEFT", 0, -9)

    h.track = M.Button(h, "", 150, 30, function() J:TrackCurrent() end,
        function() return L("Afficher ce guide dans la petite fenêtre de suivi des étapes.",
            "Show this guide in the small step tracker window.") end, "primary", "flag")
    h.route = M.Button(h, "", 130, 30, function() ns.Route:Toggle(J.dungeon); J:RefreshHeader() end,
        function() return L("Itinéraire jusqu'à l'entrée : tracé sur la carte et suivi par la flèche.",
            "Route to the entrance: drawn on the map and followed by the arrow.") end, nil, "route")
    h.entrance = M.Button(h, "", 130, 30, function() ns.EntrancePins:ShowEntrance(J.dungeon) end,
        function() return L("Place un marqueur sur l'entrée du donjon et ouvre la carte.",
            "Marks the dungeon entrance and opens the map.") end, nil, "pin")

    -- ribbon: the run from the first to the last step
    h.ribbon = CreateFrame("Frame", nil, h)
    h.ribbon:SetPoint("TOPLEFT", 0, -82); h.ribbon:SetPoint("TOPRIGHT", 0, -82); h.ribbon:SetHeight(48)
    h.ribbon.parts = {}

    h.tabs = {}
    for _, name in ipairs({ "quests", "bosses", "map" }) do h.tabs[name] = Tab(h, function() J:ShowTab(name) end) end
    h.tabs.quests:SetPoint("BOTTOMLEFT", 0, 6)
    return h
end

local function RibbonPart(parent)
    local p = CreateFrame("Frame", nil, parent)
    p:SetHeight(48)
    p.box = M.Slice(p, "RoundFill", "BACKGROUND", 0, 10)
    p.rim = M.Slice(p, "RoundEdge", "BORDER", 0, 10)
    p.icon = M.Icon(p, "flag", 14, C.gold)
    p.icon:SetPoint("TOPLEFT", 10, -7)
    p.text = M.FS(p, 11)
    p.text:SetPoint("LEFT", p.icon, "RIGHT", 6, 0)
    p.count = M.FS(p, 11, C.muted)
    p.count:SetPoint("TOPRIGHT", -10, -8)
    p.text:SetPoint("RIGHT", p.count, "LEFT", -6, 0)
    p.line = M.Solid(p, "BORDER", C.gold, 0.22, 1)
    p.line:SetHeight(2); p.line:SetPoint("LEFT", 14, -11); p.line:SetPoint("RIGHT", -14, -11)
    p.dots = {}
    p:EnableMouse(true)
    p:SetScript("OnEnter", function(s)
        GameTooltip:SetOwner(s, "ANCHOR_BOTTOM")
        GameTooltip:AddLine(s.title, 1, 0.82, 0)
        GameTooltip:AddLine(("%d/%d %s"):format(s.data.done, s.data.total, L("étapes", "steps")), 1, 1, 1)
        for i = 1, #s.data.steps do
            local st = s.data.steps[i]
            if not st.done and not st.skipped then
                GameTooltip:AddLine(L("Prochaine étape : ", "Next step: ") .. ns.StepTitle(st, J.dungeon), 0.8, 0.8, 0.8, true)
                break
            end
        end
        GameTooltip:Show()
    end)
    p:SetScript("OnLeave", GameTooltip_Hide)
    p:SetScript("OnMouseUp", function(_, btn) if btn == "RightButton" then J:Back() end end)
    return p
end

function J:RenderRibbon()
    local d, box = self.dungeon, self.head.ribbon
    local w = box:GetWidth()
    if not d or not w or w <= 0 then return end
    if not d.list or d ~= ns.CurrentDungeon() then ns.Progress.Evaluate(d) end
    local list = M.Phases(d.list)
    local cur
    for _, s in ipairs(d.list or {}) do if not s.done and not s.skipped then cur = s break end end
    local gap, minW, all = 8, 118, 0
    for _, e in ipairs(list) do all = all + #e.steps end
    local free = w - gap * math.max(0, #list - 1) - minW * #list
    if free < 0 then minW, free = (w - gap * (#list - 1)) / #list, 0 end
    local x, allDone, total = 0, 0, 0
    for i, e in ipairs(list) do
        local p = box.parts[i] or RibbonPart(box)
        box.parts[i] = p
        p.data, p.title = e, M.PhaseName(e.phase)
        local pw = minW + free * #e.steps / math.max(1, all)
        p:ClearAllPoints()
        p:SetPoint("TOPLEFT", x, 0); p:SetWidth(pw)
        x = x + pw + gap
        allDone, total = allDone + e.done, total + e.total
        local now = cur and (cur.phase or 0) == e.phase
        local over = e.done >= e.total
        p.box:Color(now and { 0.25, 0.155, 0.055 } or C.ink, 0.66)
        p.rim:Color(over and C.green or C.gold, now and 0.75 or 0.24)
        M.SetIcon(p.icon, over and "check" or (e.phase % 2 == 1 and "sword" or (e.phase == 0 and "flag" or "turnin")), 14)
        local col = over and C.green or (now and C.gold or C.text)
        p.icon:SetVertexColor(col[1], col[2], col[3]); p.text:SetTextColor(col[1], col[2], col[3])
        p.text:SetText(p.title)
        p.count:SetText(e.done .. "/" .. e.total)
        -- one node per step, smaller when there are many
        local n = #e.steps
        local room = pw - 28
        local size = math.max(4, math.min(11, room / math.max(1, n) * 0.72))
        for k, s in ipairs(e.steps) do
            local dot = p.dots[k]
            if not dot then
                dot = p:CreateTexture(nil, "ARTWORK")
                dot:SetTexture(T .. "Disc")
                p.dots[k] = dot
            end
            dot:SetSize(s == cur and size + 4 or size, s == cur and size + 4 or size)
            dot:ClearAllPoints()
            dot:SetPoint("CENTER", p, "LEFT", 14 + (n > 1 and room * (k - 1) / (n - 1) or room / 2), -11)
            local c = s.done and C.green or (s == cur and C.gold or (s.skipped and C.dim or C.muted))
            dot:SetVertexColor(c[1], c[2], c[3], s.skipped and 0.5 or 1)
            dot:Show()
        end
        for k = n + 1, #p.dots do p.dots[k]:Hide() end
        p:Show()
    end
    for i = #list + 1, #box.parts do box.parts[i]:Hide() end
    local ring = self.head.ring
    ring:Set(total > 0 and allDone / total or 0, total > 0 and allDone >= total and C.green or C.gold)
    ring.text:SetText(total > 0 and ("%d%%"):format(allDone / total * 100) or "-")
end

function J:RefreshHeader()
    local d, h = self.dungeon, self.head
    if not d or not h then return end
    self:SetStage(d)
    h.name:SetText(d.name)
    local quests = ns.QuestInfo.VisibleQuests(d, UnitFactionGroup("player"))
    local done = 0
    for _, e in ipairs(quests) do if ns.QuestInfo.State(e.quest) == 3 then done = done + 1 end end
    local chips = { { L("Niveaux ", "Levels ") .. d.levels, C.gold } }
    if d.new then chips[#chips + 1] = { "Forever", C.green } end
    if d.raid then chips[#chips + 1] = { L("Raid %d", "Raid %d"):format(d.raidSize or 40), C.ember } end
    if #quests > 0 then chips[#chips + 1] = { ("%d/%d %s"):format(done, #quests, L("quêtes", "quests")), C.text } end
    if d.bossInfo then chips[#chips + 1] = { ("%d %s"):format(#d.bossInfo.bosses, L("boss", "bosses")), C.text } end
    if d.faction then chips[#chips + 1] = { d.faction == "Horde" and FACTION_HORDE or FACTION_ALLIANCE, d.faction == "Horde" and C.red or C.blue } end
    if d.comingSoon then chips[#chips + 1] = { L("Bientôt sur Forever", "Coming soon on Forever"), C.muted } end
    if d.attunement then chips[#chips + 1] = { ns.Attune.StatusText(ns.Attune.Status(d)), C.text } end
    h.info:Set(chips)

    -- actions, from right to left
    h.track:SetLabel(L("Suivre ce guide", "Follow this guide")); h.track:FitText(28)
    h.route:SetLabel(ns.Route:IsActive(d) and L("Arrêter l'itinéraire", "Stop route") or L("Itinéraire", "Route")); h.route:FitText(28)
    h.entrance:SetLabel(L("Montrer l'entrée", "Show entrance")); h.entrance:FitText(28)
    h.track:SetShown(not d.comingSoon and #d.steps > 0)
    h.entrance:SetShown(d.entrance ~= nil)
    h.route:SetShown(d.entrance ~= nil and ns.Route:CanRoute(d) or false)
    local prev
    for _, b in ipairs({ h.track, h.route, h.entrance }) do
        if b:IsShown() then
            b:ClearAllPoints()
            if prev then b:SetPoint("RIGHT", prev, "LEFT", -8, 0) else b:SetPoint("BOTTOMRIGHT", 0, 5) end
            prev = b
        end
    end

    h.tabs.bosses:SetShown(d.bossInfo ~= nil)
    h.tabs.map:SetShown(ns.JournalMap and ns.JournalMap.HasMap(d) or false)
    h.tabs.bosses:ClearAllPoints(); h.tabs.bosses:SetPoint("LEFT", h.tabs.quests, "RIGHT", 8, 0)
    h.tabs.map:ClearAllPoints()
    h.tabs.map:SetPoint("LEFT", d.bossInfo and h.tabs.bosses or h.tabs.quests, "RIGHT", 8, 0)
    for name, t in pairs(h.tabs) do t:SetSelected(name == self.tab) end
    self:RenderRibbon()
end

----------------------------------------------------------------------
-- Window
----------------------------------------------------------------------
function J:Build()
    local f = CreateFrame("Frame", "DQF_Journal", UIParent)
    tinsert(UISpecialFrames, "DQF_Journal")
    local size = State().modernSize
    f:SetSize(size and size[1] or math.max(MIN_W, math.min(1060, UIParent:GetWidth() - 60)),
        size and size[2] or math.max(MIN_H, math.min(700, UIParent:GetHeight() - 60)))
    f:SetFrameStrata("MEDIUM")
    f:SetToplevel(true)
    f:SetClampedToScreen(true); f:EnableMouse(true); f:SetMovable(true); f:SetResizable(true)
    if f.SetResizeBounds then f:SetResizeBounds(MIN_W, MIN_H, MAX_W, MAX_H)
    else f:SetMinResize(MIN_W, MIN_H); f:SetMaxResize(MAX_W, MAX_H) end
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", function(s) if not DQF_DB.locked then s:StartMoving() end end)
    f:SetScript("OnDragStop", function(s) s:StopMovingOrSizing(); J:SavePosition() end)
    f:SetScript("OnMouseUp", function(_, btn) if btn == "RightButton" then J:Back() end end)
    f:SetScript("OnShow", function() PlaySound(SOUNDKIT and SOUNDKIT.IG_SPELLBOOK_OPEN or 829); J:OnShow() end)
    f:SetScript("OnHide", function() PlaySound(SOUNDKIT and SOUNDKIT.IG_SPELLBOOK_CLOSE or 830) end)
    M.Window(f, 14)
    self.frame = f
    ns.Anim.Window(f, true)
    f:Hide()

    self.stage = BuildStage(f)
    self.head = BuildHead(f)
    self.head:SetFrameLevel(self.stage:GetFrameLevel() + 6)
    local body = CreateFrame("Frame", nil, f)
    body:SetFrameLevel(self.stage:GetFrameLevel() + 6)
    self.body = body
    self.top = BuildTop(f)

    local grip = M.Grip(f, function() if not DQF_DB.locked then f:StartSizing("BOTTOMRIGHT") end end, function()
        f:StopMovingOrSizing()
        State().modernSize = { f:GetWidth(), f:GetHeight() }
        J:SavePosition()
    end)
    grip:SetPoint("BOTTOMRIGHT", -4, 4)
    grip:SetFrameLevel(f:GetFrameLevel() + 50)
    W.OnResize(f, function() J:Layout(); if J.view == "dungeon" then J:RenderRibbon() end end)

    self:BuildSideTabs()
    for _, page in pairs(self.pages) do
        page.frame = CreateFrame("Frame", nil, body)
        page.frame:SetAllPoints()
        page.frame:Hide()
        page:Build(page.frame)
    end
    self:RestorePosition()
    self:ApplyTexts()
end

function J:ApplyTexts()
    if not self.frame then return end
    local h = self.head
    h.tabs.quests:SetLabel(L("Quêtes", "Quests"))
    h.tabs.bosses:SetLabel(L("Boss & butin", "Bosses & loot"))
    h.tabs.map:SetLabel(L("Carte", "Map"))
    self.top.search.hint:SetText(L("Recherche", "Search") .. "...")
    self.top.lang:SetLabel(ns.Lang():upper()); self.top.lang:FitText()
    self.top.theme:SetLabel(ns.UIThemeName("default")); self.top.theme:FitText()
end

function J:Layout()
    if not self.frame then return end
    local dungeonView = self.view == "dungeon"
    self.head:SetShown(dungeonView)
    self.top.back:SetAlpha(self.history and #self.history > 1 and 1 or 0.45)
    self.body:ClearAllPoints()
    self.body:SetPoint("TOPLEFT", self.frame, "TOPLEFT", RAIL + 18, -TOP_H - (dungeonView and HEAD_H + 8 or 4))
    self.body:SetPoint("BOTTOMRIGHT", self.frame, "BOTTOMRIGHT", -14, 16)
    local page = self.current and self.pages[self.current]
    if page and page.Layout then page:Layout() end
end

-- the home page moves the picture with its own scroll position
local ShowPage = J.ShowPage
function J:ShowPage(name, d, arg)
    M.Tween(self.stage, "dim", 1, 0.3, function(v) J.stage:SetAlpha(v) end)
    if name == "results" then self:SetStage(nil) end
    ShowPage(self, name, d, arg)
end
end)
