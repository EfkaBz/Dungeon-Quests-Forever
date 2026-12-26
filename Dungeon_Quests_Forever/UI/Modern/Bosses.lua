local _, ns = ...
local L = ns.L
local M = ns.Modern
local C, T = M.C, M.T

-- Default theme: bosses tab. The bosses stand on a path, in order; the loot of
-- the selected one is under it. Portraits, loot and filter come from
-- UI\Journal\Bosses.lua (RefreshLoot is the same function).

ns.OnModern(function()
local J, W = ns.Journal, ns.Widgets
local B = ns.JournalBosses

local PATH_H, SMALL, BIG, MIN_GAP = 116, 54, 74, 88
local TRASH_ICON, EXTRA_ICON = "Interface\\Icons\\INV_Misc_Bag_10", "Interface\\Icons\\INV_Box_01"

local function Portrait(parent, size)
    local p = CreateFrame("Frame", nil, parent)
    p:SetSize(size, size)
    p.glow = p:CreateTexture(nil, "BACKGROUND")
    p.glow:SetTexture(T .. "Glow"); p.glow:SetBlendMode("ADD")
    p.glow:SetPoint("TOPLEFT", -size * 0.5, size * 0.5); p.glow:SetPoint("BOTTOMRIGHT", size * 0.5, -size * 0.5)
    p.glow:SetVertexColor(C.ember[1], C.ember[2], C.ember[3], 0)
    p.back = p:CreateTexture(nil, "BORDER")
    p.back:SetAllPoints(); p.back:SetTexture(T .. "Disc"); p.back:SetVertexColor(0.08, 0.06, 0.04)
    p.tex = p:CreateTexture(nil, "ARTWORK")
    p.tex:SetPoint("TOPLEFT", 2, -2); p.tex:SetPoint("BOTTOMRIGHT", -2, 2)
    M.MaskAll(p, p.tex, "Disc")
    p.ring = p:CreateTexture(nil, "OVERLAY")
    p.ring:SetAllPoints(); p.ring:SetTexture(T .. "DiscEdge")
    return p
end

local function CreateNode(parent)
    local r = CreateFrame("Button", nil, parent)
    r:SetSize(MIN_GAP, PATH_H)
    r.portrait = Portrait(r, SMALL)
    r.portrait:SetPoint("CENTER", r, "TOP", 0, -44)
    r.name = M.FS(r, 11, C.muted)
    r.name:SetPoint("TOP", 0, -86); r.name:SetJustifyH("CENTER"); r.name:SetJustifyV("TOP")
    r.name:SetWordWrap(true)
    if r.name.SetMaxLines then r.name:SetMaxLines(2) end
    r.on = 0
    local function Paint()
        local v, on = r.dqfTween and r.dqfTween.hover or 0, r.on
        local size = SMALL + (BIG - SMALL) * on + 5 * v * (1 - on)
        r.portrait:SetSize(size, size)
        r.portrait.glow:SetAlpha(0.75 * on + 0.35 * v * (1 - on))
        r.portrait.glow:SetVertexColor(C.ember[1], C.ember[2], C.ember[3], 1)
        r.portrait.ring:SetVertexColor(C.gold[1], C.gold[2], C.gold[3], 0.4 + 0.6 * math.max(on, v))
        local c = on > 0.5 and C.gold or C.muted
        r.name:SetTextColor(c[1], c[2], c[3])
    end
    M.Hover(r, Paint)
    r:HookScript("OnEnter", function(s)
        GameTooltip:SetOwner(s, "ANCHOR_BOTTOM")
        GameTooltip:AddLine(s.title, 1, 0.82, 0)
        GameTooltip:AddLine(s.note, 1, 1, 1)
        GameTooltip:Show()
    end)
    r:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    r:SetScript("OnClick", function(s, btn)
        if btn == "RightButton" then J:Back() return end
        PlaySound(856)
        B:Select(s.index)
    end)
    function r:SetSelected(sel, now)
        M.Tween(self, "on", sel and 1 or 0, now and 0 or 0.3, function(v) r.on = v; Paint() end)
    end
    return r
end

function B:Build(f)
    B.frame = f
    local path = CreateFrame("Frame", nil, f)
    path:SetPoint("TOPLEFT"); path:SetPoint("TOPRIGHT", -4, 0); path:SetHeight(PATH_H)
    path.clip = CreateFrame("Frame", nil, path)
    path.clip:SetPoint("TOPLEFT", 28, 0); path.clip:SetPoint("BOTTOMRIGHT", -28, 0)
    path.clip:SetClipsChildren(true)
    path.canvas = CreateFrame("Frame", nil, path.clip)
    path.canvas:SetPoint("TOPLEFT"); path.canvas:SetSize(1, PATH_H)
    path.line = path.canvas:CreateTexture(nil, "BACKGROUND")
    path.line:SetTexture(M.WHITE); path.line:SetVertexColor(1, 0.9, 0.7, 0.15); path.line:SetHeight(2)
    path.past = path.canvas:CreateTexture(nil, "BORDER")
    path.past:SetTexture(M.WHITE); path.past:SetVertexColor(C.gold[1], C.gold[2], C.gold[3], 0.9); path.past:SetHeight(2)
    path.prev = M.IconButton(path, "back", 24, function() B:Slide(B.offset - 3) end)
    path.prev:SetPoint("TOPLEFT", 0, -32)
    path.next = M.IconButton(path, "next", 24, function() B:Slide(B.offset + 3) end)
    path.next:SetPoint("TOPRIGHT", 0, -32)
    path:EnableMouseWheel(true)
    path:SetScript("OnMouseWheel", function(_, d) B:Slide(B.offset - d) end)
    self.path, self.offset, self.rows = path, 0, W.Pool(function() return CreateNode(path.canvas) end)
    self.list = { ScrollToTop = function() B:Slide(0, true) end } -- called by B:Show
    W.OnResize(path, function() if f:IsShown() then B:RefreshList() end end)

    local right = CreateFrame("Frame", nil, f)
    right:SetPoint("TOPLEFT", path, "BOTTOMLEFT", 0, -6); right:SetPoint("BOTTOMRIGHT", -4, 0)
    M.Box(right, { r = 13, fill = { C.stone2, 0.62 }, fill2 = { C.ink, 0.72 }, edge = { C.gold, 0.22 } })
    local head = CreateFrame("Frame", nil, right)
    head:SetPoint("TOPLEFT"); head:SetPoint("TOPRIGHT"); head:SetHeight(76)
    head.portrait = Portrait(head, 54)
    head.portrait:SetPoint("LEFT", 16, -4)
    head.portrait.ring:SetVertexColor(C.gold[1], C.gold[2], C.gold[3])
    head.name = M.FS(head, 21, C.white)
    head.name:SetPoint("TOPLEFT", head.portrait, "TOPRIGHT", 14, -5)
    head.info = M.FS(head, 12, C.muted)
    head.info:SetPoint("TOPLEFT", head.name, "BOTTOMLEFT", 0, -6)
    head.mapBtn = M.Button(head, "", 120, 28, function()
        if B.index then J:ShowTab("map", { boss = B.index }) end
    end, function() return L("Voir l'emplacement du boss sur la carte du donjon.", "See where the boss is on the dungeon map.") end, nil, "map")
    head.mapBtn:SetPoint("RIGHT", -16, -4)
    head.name:SetPoint("RIGHT", head.mapBtn, "LEFT", -10, 0)
    head.info:SetPoint("RIGHT", head.mapBtn, "LEFT", -10, 0)
    self.head = head
    local loot = W.ScrollArea(right)
    loot:SetPoint("TOPLEFT", head, "BOTTOMLEFT", 6, 0); loot:SetPoint("BOTTOMRIGHT", -6, 8)
    W.OnResize(loot, function() if f:IsShown() then B:RefreshLoot() end end)
    self.loot = loot
    self.flow = W.Flow(loot, 10)
end

-- moves the path (n = bosses hidden on the left)
function B:Slide(n, now)
    self.offset = math.max(0, math.min(self.maxOffset or 0, n))
    M.Tween(self.path, "slide", -self.offset * (self.gap or MIN_GAP), now and 0 or 0.35, function(x)
        B.path.canvas:SetPoint("TOPLEFT", x, 0)
    end)
    self.path.prev:SetShown(self.offset > 0)
    self.path.next:SetShown(self.offset < (self.maxOffset or 0))
end

function B:RefreshList()
    local d, path = self.d, self.path
    if not d then return end
    self.rows:ReleaseAll()
    local entries = B.Entries(d)
    local n, w = #entries, path.clip:GetWidth()
    if not w or w <= 0 then return end
    local fit = math.max(1, math.floor(w / MIN_GAP))
    local gap = n > fit and w / fit or math.min(150, w / math.max(1, n))
    self.gap, self.maxOffset = gap, math.max(0, n - fit)
    path.canvas:SetWidth(math.max(w, gap * n))
    local x0 = n > fit and 0 or (w - gap * n) / 2
    local cur = 1
    local new = self.pathOf ~= d
    self.pathOf = d
    for i, e in ipairs(entries) do
        local r = self.rows:Get()
        r.index = e.index
        r:SetWidth(gap)
        r:ClearAllPoints()
        r:SetPoint("TOPLEFT", x0 + (i - 1) * gap, 0)
        r.name:SetWidth(gap - 8)
        r.title = B.EntryName(e)
        r.name:SetText(r.title)
        local count = #ns.LootFilter:PageLoot(B.EntryLoot(d, e))
        local note = ("%d %s"):format(count, count > 1 and L("objets", "items") or L("objet", "item"))
        if e.boss and e.boss.level then note = L("Niv. ", "Lv ") .. e.boss.level .. "   " .. note end
        if e.boss and e.boss.rare then note = note .. "   " .. L("(rare)", "(rare)") end
        if e.boss and e.boss.needItem then note = note .. "   " .. L("(clé)", "(key)") end
        r.note = note
        B.SetPortrait(r.portrait.tex, e.boss, e.trash and TRASH_ICON or (e.boss.extra and EXTRA_ICON) or d.icon)
        r:SetSelected(e.index == self.index, new)
        if e.index == self.index then cur = i end
    end
    local function X(i) return x0 + (i - 0.5) * gap end
    path.line:SetShown(n > 1)
    path.line:ClearAllPoints()
    path.line:SetPoint("TOPLEFT", X(1), -43); path.line:SetWidth(math.max(1, X(math.max(1, n)) - X(1)))
    path.past:SetShown(cur > 1)
    path.past:ClearAllPoints()
    path.past:SetPoint("TOPLEFT", X(1), -43)
    M.Tween(path, "past", X(cur) - X(1), 0.35, function(v) path.past:SetWidth(math.max(1, v)) end)
    -- keep the selected boss in view
    local o = self.offset
    if self.shownFor ~= self.index or new then
        self.shownFor = self.index
        if cur <= o + 1 or cur >= o + fit then o = cur - math.ceil(fit / 2) end
    end
    self:Slide(o, new)
end
end)
