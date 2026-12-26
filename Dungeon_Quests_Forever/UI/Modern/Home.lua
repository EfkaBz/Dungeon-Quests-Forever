local _, ns = ...
local L = ns.L
local M = ns.Modern
local C, T = M.C, M.T

-- Default theme: home page of Dungeon Home. Recommended dungeon over its
-- picture, level line, then one poster per dungeon. The choice of the
-- recommended dungeons is in UI\Journal\Home.lua (Home:Recommendations).

ns.OnModern(function()
local J, W, QI = ns.Journal, ns.Widgets, ns.QuestInfo
local Home = J.pages.home

local HERO_H, LEVELS_H, GAP = 224, 92, 14
local POSTER_W = 150 -- smallest width; height = width x 4/3

local function Done(d, faction)
    local quests, done = QI.VisibleQuests(d, faction), 0
    for _, e in ipairs(quests) do if QI.State(e.quest) == 3 then done = done + 1 end end
    return done, #quests
end

local function DungeonTip(b, d, action)
    GameTooltip:SetOwner(b, "ANCHOR_RIGHT")
    GameTooltip:AddLine(d.name, 1, 0.82, 0)
    GameTooltip:AddLine(L("Niveaux ", "Levels ") .. d.levels, 1, 1, 1)
    if d.entrance then GameTooltip:AddLine(ns.ZoneName(d.entrance.map), 0.8, 0.8, 0.8) end
    if d.bossInfo then GameTooltip:AddLine(("%d %s"):format(#d.bossInfo.bosses, L("boss", "bosses")), 0.8, 0.8, 0.8) end
    if d.attunement then
        GameTooltip:AddLine(ns.Attune.StatusText(ns.Attune.Status(d)))
        ns.Attune.AddAltLines(GameTooltip, d)
        GameTooltip:AddLine(" ")
    end
    GameTooltip:AddLine(action, 0.4, 0.8, 1)
    GameTooltip:Show()
end

----------------------------------------------------------------------
-- Posters
----------------------------------------------------------------------
local function CreatePoster(parent)
    local c = CreateFrame("Button", nil, parent)
    c.halo = M.Slice(c, "Halo", "BACKGROUND", -8, 20 * 64 / 34, 20)
    c.back = c:CreateTexture(nil, "BACKGROUND", nil, -5)
    c.back:SetAllPoints(); c.back:SetTexture(T .. "MaskPoster"); c.back:SetVertexColor(0.13, 0.10, 0.065)
    -- guides without a picture: their icon in a glow
    c.glow = c:CreateTexture(nil, "BACKGROUND", nil, -4)
    c.glow:SetPoint("CENTER", 0, 18); c.glow:SetTexture(T .. "Glow"); c.glow:SetBlendMode("ADD")
    c.glow:SetVertexColor(C.ember[1], C.ember[2], C.ember[3], 0.4)
    c.big = c:CreateTexture(nil, "BACKGROUND", nil, -3)
    c.big:SetPoint("CENTER", 0, 18); c.big:SetSize(54, 54); c.big:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    M.MaskAll(c, c.big, "MaskIcon")
    c.art = c:CreateTexture(nil, "BACKGROUND", nil, -2)
    c.art:SetAllPoints()
    M.MaskAll(c, c.art, "MaskPoster")
    c.fade = M.Fade(c, "BORDER", 0, "VERTICAL", C.ink, 0.98, C.ink, 0)
    c.fade:SetPoint("BOTTOMLEFT"); c.fade:SetPoint("BOTTOMRIGHT")
    M.MaskAll(c, c.fade, "MaskPoster")
    c.edge = c:CreateTexture(nil, "ARTWORK")
    c.edge:SetAllPoints(); c.edge:SetTexture(T .. "EdgePoster")
    local over = CreateFrame("Frame", nil, c)
    over:SetAllPoints()
    c.levels = M.Chip(over, 18); c.levels:SetPoint("TOPLEFT", 7, -7)
    c.tag = M.Chip(over, 18); c.tag:SetPoint("TOPRIGHT", -7, -7)
    c.prog = M.Bar(over, 5)
    c.prog:SetPoint("BOTTOMLEFT", 11, 11); c.prog:SetPoint("BOTTOMRIGHT", -11, 11)
    c.quests = M.FS(over, 10, C.muted)
    c.quests:SetPoint("BOTTOMLEFT", c.prog, "TOPLEFT", 0, 4); c.quests:SetPoint("RIGHT", -11, 0)
    c.name = M.FS(over, 13, C.white)
    c.name:SetPoint("BOTTOMLEFT", c.quests, "TOPLEFT", 0, 3); c.name:SetPoint("RIGHT", -9, 0)
    c.name:SetWordWrap(true); c.name:SetJustifyV("BOTTOM")
    c.seal = over:CreateTexture(nil, "ARTWORK")
    c.seal:SetSize(24, 24); c.seal:SetPoint("BOTTOMRIGHT", -9, 20)
    c.seal:SetTexture(T .. "Disc"); c.seal:SetVertexColor(C.green[1], C.green[2], C.green[3])
    c.sealIcon = M.Icon(over, "check", 16, C.ink, "OVERLAY")
    c.sealIcon:SetPoint("CENTER", c.seal)
    -- "hide dungeons" mode
    c.shade = over:CreateTexture(nil, "OVERLAY", nil, 6)
    c.shade:SetAllPoints(); c.shade:SetTexture(T .. "MaskPoster"); c.shade:SetVertexColor(0, 0, 0, 0.72)
    c.eye = M.Icon(over, "eyeoff", 34, C.red, "OVERLAY", 7)
    c.eye:SetPoint("CENTER", 0, 10)

    local function Paint(v)
        c.hoverV = v
        if c.d and c.d.art then M.Cover(c.art, c.d, 3, 4, 1.02 + 0.10 * v) end
        c.edge:SetVertexColor(C.gold[1], C.gold[2], C.gold[3], (c.fits and 0.65 or 0.22) + 0.35 * v)
        c.halo:Color(v > 0.01 and C.ember or C.black, v > 0.01 and 0.35 * v + 0.15 or 0.45)
    end
    c.Paint = Paint
    c:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    c:SetScript("OnClick", function(self, btn)
        if btn == "RightButton" then J:Back() return end
        if Home.editing then
            DQF_DB.hiddenDungeons[self.key] = not DQF_DB.hiddenDungeons[self.key] or nil
            PlaySound(856)
            Home:Refresh()
        else
            J:ShowDungeon(self.key)
        end
    end)
    c:SetScript("OnEnter", function(self)
        M.Tween(self, "hover", 1, 0.25, Paint)
        DungeonTip(self, self.d, Home.editing and L("Clic : masquer / afficher", "Click: hide / show") or L("Clic : ouvrir", "Click: open"))
    end)
    c:SetScript("OnLeave", function(self) M.Tween(self, "hover", 0, 0.3, Paint); GameTooltip_Hide() end)
    return c
end

local function FillPoster(c, key, w, faction, level)
    local d = ns.dungeons[key]
    local h = math.floor(w * 4 / 3)
    c.key, c.d = key, d
    c:SetSize(w, h)
    c.fade:SetHeight(h) -- the mask has the shape of the whole poster
    c.glow:SetSize(w * 1.1, w * 1.1)
    c.big:SetTexture(d.icon)
    if d.art then c.art:SetTexture(d.art); c.art:Show() else c.art:Hide() end
    c.big:SetShown(not d.art); c.glow:SetShown(not d.art)
    c.name:SetText(d.name)
    c.levels:Set(d.levels, C.gold)
    if d.comingSoon then c.tag:Set(L("Bientôt", "Soon"), C.muted)
    elseif d.raid then c.tag:Set(L("Raid %d", "Raid %d"):format(d.raidSize or 40), d.new and C.green or C.ember)
    elseif d.new then c.tag:Set("Forever", C.green) end
    c.tag:SetShown(d.comingSoon or d.raid or d.new or false)

    local lo, hi = Home.LevelRange(d)
    c.fits = not (d.attunement or d.overworld or d.raid) and level >= lo and level <= hi
    local done, total = Done(d, faction)
    local complete = total > 0 and done == total
    local text = ("%d/%d %s"):format(done, total, L("quêtes", "quests"))
    local value = total > 0 and done / total or 0
    if d.attunement then
        local state, sd, st = ns.Attune.Status(d)
        text, value, complete = ns.Attune.StatusText(state, sd, st), st > 0 and sd / st or 0, state == "done"
    elseif d.faction and d.faction ~= faction then
        text, value = M.Paint(L("Réservé à l'autre faction", "Other faction only"), C.red), 0
    elseif total == 0 then
        text = L("Aucune quête", "No quest")
    end
    c.quests:SetText(text)
    c.prog:Set(value, complete and C.green or C.gold)
    c.seal:SetShown(complete); c.sealIcon:SetShown(complete)
    local locked = d.comingSoon or (d.faction and d.faction ~= faction) or false
    c.art:SetDesaturated(locked and true or false)
    c:SetAlpha(locked and 0.72 or 1)
    local hidden = Home.editing and DQF_DB.hiddenDungeons[key] or false
    c.shade:SetShown(hidden); c.eye:SetShown(hidden)
    c.Paint(c.hoverV or 0)
end

----------------------------------------------------------------------
-- Hero: the dungeon recommended first, the two others as small tiles
----------------------------------------------------------------------
local function CreateTile(parent)
    local b = CreateFrame("Button", nil, parent)
    b:SetSize(240, 84)
    b.halo = M.Slice(b, "Halo", "BACKGROUND", -8, 14 * 64 / 34, 14)
    b.art = b:CreateTexture(nil, "BACKGROUND", nil, -2)
    b.art:SetAllPoints()
    M.MaskAll(b, b.art, "MaskTile")
    b.fade = M.Fade(b, "BORDER", 0, "HORIZONTAL", C.ink, 0.96, C.ink, 0.25)
    b.fade:SetAllPoints()
    M.MaskAll(b, b.fade, "MaskTile")
    b.edge = b:CreateTexture(nil, "ARTWORK")
    b.edge:SetAllPoints(); b.edge:SetTexture(T .. "EdgeTile")
    b.name = M.FS(b, 13, C.white)
    b.name:SetPoint("TOPLEFT", 14, -15); b.name:SetPoint("RIGHT", -12, 0)
    b.levels = M.FS(b, 11, C.gold)
    b.levels:SetPoint("TOPLEFT", b.name, "BOTTOMLEFT", 0, -4)
    b.reason = M.FS(b, 11, C.muted)
    b.reason:SetPoint("TOPLEFT", b.levels, "BOTTOMLEFT", 0, -4); b.reason:SetPoint("RIGHT", -12, 0)
    local function Paint(v)
        if b.rec and b.rec.d.art then M.Cover(b.art, b.rec.d, 240, 84, 1.02 + 0.08 * v) end
        b.edge:SetVertexColor(C.gold[1], C.gold[2], C.gold[3], 0.3 + 0.6 * v)
        b.halo:Color(C.black, 0.5)
    end
    b.Paint = Paint
    b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    b:SetScript("OnClick", function(self, btn)
        if btn == "RightButton" then J:Back() return end
        PlaySound(856)
        J:ShowDungeon(self.rec.key)
    end)
    b:SetScript("OnEnter", function(self)
        M.Tween(self, "hover", 1, 0.2, Paint)
        DungeonTip(self, self.rec.d, L("Clic : ouvrir", "Click: open"))
    end)
    b:SetScript("OnLeave", function(self) M.Tween(self, "hover", 0, 0.25, Paint); GameTooltip_Hide() end)
    return b
end

local function BuildHero(parent)
    local h = CreateFrame("Frame", nil, parent)
    h:SetHeight(HERO_H)
    h.eyebrow = M.FS(h, 11, C.gold)
    h.eyebrow:SetPoint("TOPLEFT", 0, -26)
    h.name = M.FS(h, 34, C.white)
    h.name:SetPoint("TOPLEFT", h.eyebrow, "BOTTOMLEFT", 0, -8)
    h.chips = M.Chips(h, 22)
    h.chips:SetPoint("TOPLEFT", h.name, "BOTTOMLEFT", 0, -12)
    h.open = M.Button(h, "", 160, 34, function() if h.rec then J:ShowDungeon(h.rec.key) end end, nil, "primary", "book")
    h.open:SetPoint("TOPLEFT", h.chips, "BOTTOMLEFT", 0, -16)
    h.follow = M.Button(h, "", 150, 34, function()
        if not h.rec then return end
        J.dungeon = h.rec.d
        J:TrackCurrent()
        J.dungeon = nil
    end, function() return L("Afficher ce guide dans la petite fenêtre de suivi des étapes.",
        "Show this guide in the small step tracker window.") end, nil, "flag")
    h.follow:SetPoint("LEFT", h.open, "RIGHT", 10, 0)
    h.route = M.Button(h, "", 130, 34, function() if h.rec then ns.Route:Toggle(h.rec.d); Home:Refresh() end end,
        function() return L("Itinéraire jusqu'à l'entrée : tracé sur la carte et suivi par la flèche.",
            "Route to the entrance: drawn on the map and followed by the arrow.") end, nil, "route")
    h.route:SetPoint("LEFT", h.follow, "RIGHT", 10, 0)
    h.tiles = { CreateTile(h), CreateTile(h) }
    h.tiles[1]:SetPoint("TOPRIGHT", -4, -26)
    h.tiles[2]:SetPoint("TOPRIGHT", h.tiles[1], "BOTTOMRIGHT", 0, -10)
    return h
end

function Home:RenderHero(w)
    local h, cat = self.hero, self:Category()
    local recs = (cat == "dungeons" and not self.editing) and self:Recommendations() or {}
    h:SetWidth(w)
    local rec = recs[1]
    h.rec = rec
    for i, b in ipairs(h.tiles) do
        local r = recs[i + 1]
        -- no room on narrow windows
        b:SetShown(r ~= nil and w > 760)
        if r then
            b.rec = r
            b.art:SetTexture(r.d.art or r.d.icon)
            if not r.d.art then b.art:SetTexCoord(0.1, 0.9, 0.35, 0.65) end
            b.name:SetText(r.d.name)
            b.levels:SetText(L("Niveaux ", "Levels ") .. r.d.levels)
            b.reason:SetText(Home.RecReason(r))
            b.Paint(b.dqfTween and b.dqfTween.hover or 0)
        end
    end
    h.open:SetShown(rec ~= nil); h.follow:SetShown(rec ~= nil)
    h.name:SetWidth(math.max(200, w - ((recs[2] and w > 760) and 270 or 20)))
    if rec then
        local d = rec.d
        J:SetStage(d)
        h.eyebrow:SetText(L("RECOMMANDÉ POUR TOI", "RECOMMENDED FOR YOU"))
        h.name:SetText(d.name)
        local chips = { { L("Niveaux ", "Levels ") .. d.levels, C.gold } }
        if rec.ready > 0 then chips[#chips + 1] = { L("%d à rendre", "%d to turn in"):format(rec.ready), C.green } end
        if rec.active > 0 then chips[#chips + 1] = { L("%d en cours", "%d in progress"):format(rec.active), C.gold } end
        if rec.new > 0 then chips[#chips + 1] = { L("%d à prendre", "%d to pick up"):format(rec.new), C.text } end
        if rec.fits then chips[#chips + 1] = { L("bon niveau", "right level"), C.blue }
        elseif UnitLevel("player") < rec.lo then chips[#chips + 1] = { L("niveau %d conseillé", "level %d advised"):format(rec.lo), C.red } end
        h.chips:Set(chips)
        h.open:SetLabel(L("Ouvrir le guide", "Open the guide")); h.open:FitText(32)
        h.follow:SetLabel(L("Suivre ce guide", "Follow this guide")); h.follow:FitText(32)
        h.route:SetLabel(ns.Route:IsActive(d) and L("Arrêter l'itinéraire", "Stop route") or L("Itinéraire", "Route")); h.route:FitText(32)
        h.route:SetShown(ns.Route:CanRoute(d) and true or false)
        return HERO_H
    end
    -- other categories: their name over the picture of their first guide
    h.route:Hide()
    local pic
    for _, key in ipairs(self.keys) do
        if ns.dungeons[key].art then pic = ns.dungeons[key] break end
    end
    J:SetStage(pic)
    h.eyebrow:SetText("DUNGEON QUESTS FOREVER")
    h.name:SetText(J.CategoryLabel(cat))
    h.chips:Set({ { ("%d %s"):format(#self.keys, #self.keys > 1 and L("guides", "guides") or L("guide", "guide")), C.gold } })
    return 130
end

----------------------------------------------------------------------
-- Level line: 10 to 60, one dot per dungeon, the player's level
----------------------------------------------------------------------
local LO, HI = 10, 60
local function BuildLevels(parent)
    local f = CreateFrame("Frame", nil, parent)
    f:SetHeight(LEVELS_H)
    M.Box(f, { r = 12, fill = { C.ink, 0.62 }, edge = { C.gold, 0.2 } })
    f.line = M.Solid(f, "BORDER", C.gold, 0.28)
    f.line:SetHeight(2)
    f.past = M.Solid(f, "ARTWORK", C.gold, 0.9)
    f.past:SetHeight(2)
    f.ticks = {}
    for lvl = LO, HI, 10 do
        local t = { lvl = lvl, bar = M.Solid(f, "BORDER", C.gold, 0.4), text = M.FS(f, 10, C.muted) }
        t.bar:SetSize(2, 8)
        t.text:SetText(lvl)
        f.ticks[#f.ticks + 1] = t
    end
    local me = CreateFrame("Frame", nil, f)
    me:SetSize(24, 24)
    me:SetFrameLevel(f:GetFrameLevel() + 6)
    me.glow = me:CreateTexture(nil, "BACKGROUND")
    me.glow:SetSize(58, 58); me.glow:SetPoint("CENTER"); me.glow:SetTexture(T .. "Glow"); me.glow:SetBlendMode("ADD")
    me.glow:SetVertexColor(C.ember[1], C.ember[2], C.ember[3], 0.8)
    me.disc = me:CreateTexture(nil, "BORDER")
    me.disc:SetAllPoints(); me.disc:SetTexture(T .. "Disc"); me.disc:SetVertexColor(C.gold[1], C.gold[2], C.gold[3])
    me.text = M.FS(me, 12, { 0.12, 0.07, 0.01 })
    me.text:SetPoint("CENTER"); me.text:SetShadowColor(0, 0, 0, 0)
    f.me = me
    f.dots = W.Pool(function()
        local b = CreateFrame("Button", nil, f)
        b:SetSize(13, 13)
        b.tex = b:CreateTexture(nil, "ARTWORK")
        b.tex:SetPoint("CENTER"); b.tex:SetTexture(T .. "Disc")
        M.Hover(b, function(v) b.tex:SetSize(9 + 4 * v, 9 + 4 * v) end)
        b:SetScript("OnClick", function(s) PlaySound(856); J:ShowDungeon(s.d.key) end)
        b:HookScript("OnEnter", function(s) DungeonTip(s, s.d, L("Clic : ouvrir", "Click: open")) end)
        return b
    end)
    return f
end

function Home:RenderLevels(w, y)
    local f = self.levels
    if self:Category() ~= "dungeons" or self.editing then f:Hide() return 0 end
    f:Show()
    f:ClearAllPoints()
    f:SetPoint("TOPLEFT", 0, -y); f:SetWidth(w)
    local x0, x1 = 26, w - 26
    local function X(lvl) return x0 + (x1 - x0) * (math.max(LO, math.min(HI, lvl)) - LO) / (HI - LO) end
    local lineY = -LEVELS_H + 30
    f.line:ClearAllPoints(); f.line:SetPoint("LEFT", f, "TOPLEFT", x0, lineY); f.line:SetPoint("RIGHT", f, "TOPLEFT", x1, lineY)
    for _, t in ipairs(f.ticks) do
        t.bar:ClearAllPoints(); t.bar:SetPoint("CENTER", f, "TOPLEFT", X(t.lvl), lineY)
        t.text:ClearAllPoints(); t.text:SetPoint("TOP", f, "TOPLEFT", X(t.lvl), lineY - 9)
    end
    local level = UnitLevel("player")
    f.me.text:SetText(level)
    M.Tween(f.me, "x", X(level), 0.7, function(x)
        f.me:ClearAllPoints(); f.me:SetPoint("CENTER", f, "TOPLEFT", x, lineY)
        f.past:ClearAllPoints(); f.past:SetPoint("LEFT", f, "TOPLEFT", x0, lineY)
        f.past:SetWidth(math.max(1, x - x0))
    end, f.me.dqfTween and f.me.dqfTween.x or x0)
    f.dots:ReleaseAll()
    -- dots that would touch go one lane up
    local lanes, faction = {}, UnitFactionGroup("player")
    for _, key in ipairs(self.keys) do
        local d = ns.dungeons[key]
        local lo, hi = Home.LevelRange(d)
        local x, lane = X((lo + hi) / 2), 1
        while lanes[lane] and x - lanes[lane] < 14 and lane < 4 do lane = lane + 1 end
        lanes[lane] = x
        local b = f.dots:Get()
        b.d = d
        b:ClearAllPoints(); b:SetPoint("CENTER", f, "TOPLEFT", x, lineY + 5 + lane * 13)
        local done, total = Done(d, faction)
        local c = (total > 0 and done == total) and C.green or ((level >= lo and level <= hi) and C.gold or C.muted)
        b.tex:SetVertexColor(c[1], c[2], c[3], d.comingSoon and 0.4 or 0.95)
    end
    return LEVELS_H + 16
end

----------------------------------------------------------------------
-- Page
----------------------------------------------------------------------
function Home:Build(f)
    local area = W.ScrollArea(f)
    area:SetPoint("TOPLEFT"); area:SetPoint("BOTTOMRIGHT")
    W.OnResize(area, function() if f:IsShown() then Home:Refresh() end end)
    -- the picture fades away while the page goes down
    area.onScroll = function(v)
        if J.view == "home" and J.stage then J.stage:SetAlpha(1 - 0.85 * math.min(1, v / 200)) end
    end
    self.area = area
    local child = area.child
    self.keys, self.recs = {}, {}
    self.hero = BuildHero(child)
    self.hero:SetPoint("TOPLEFT")
    self.levels = BuildLevels(child)
    local bar = CreateFrame("Frame", nil, child)
    bar:SetHeight(30)
    bar.title = M.FS(bar, 17, C.white)
    bar.title:SetPoint("LEFT", 0, 0)
    bar.count = M.FS(bar, 12, C.muted)
    bar.count:SetPoint("BOTTOMLEFT", bar.title, "BOTTOMRIGHT", 10, 1)
    self.bar = bar
    self.editBtn = M.Button(bar, "", 150, 26, function()
        Home.editing = not Home.editing
        Home:Refresh()
    end, function() return L("Choisir les donjons affichés sur cette page.", "Choose the dungeons shown on this page.") end, nil, "eye")
    self.editBtn:SetPoint("RIGHT", -2, 0)
    self.pool = W.Pool(function() return CreatePoster(child) end)
    self.empty = M.FS(child, 13, C.muted)
    self.empty:SetWordWrap(true)
end

function Home:Show()
    self.area:ScrollToTop()
    self.enter = true
    self:Refresh()
end

function Home:Refresh()
    local cat, faction, level = self:Category(), UnitFactionGroup("player"), UnitLevel("player")
    local keys = {}
    for _, key in ipairs(ns.dungeonOrder) do
        if ns.Category(ns.dungeons[key]) == cat and (self.editing or not DQF_DB.hiddenDungeons[key]) then keys[#keys + 1] = key end
    end
    table.sort(keys, function(a, b)
        local da, db = ns.dungeons[a], ns.dungeons[b]
        if da.order and db.order then return da.order < db.order end
        local la, lb = Home.FirstLevel(da), Home.FirstLevel(db)
        if la ~= lb then return la < lb end
        return da.name < db.name
    end)
    self.keys = keys
    self.pool:ReleaseAll()
    local w = self.area:GetWidth() - 14
    if w <= 100 then return end
    local y = self:RenderHero(w)
    y = y + self:RenderLevels(w, y)

    self.bar:ClearAllPoints()
    self.bar:SetPoint("TOPLEFT", 0, -y); self.bar:SetWidth(w)
    self.bar.title:SetText(J.CategoryLabel(cat))
    self.bar.count:SetText(#keys)
    self.editBtn:SetLabel(self.editing and L("Terminé", "Done") or L("Masquer des donjons", "Hide dungeons"))
    self.editBtn:FitText(26)
    y = y + 42

    local pad = 6 -- room for the halo of the posters
    local cols = math.max(1, math.floor((w - 2 * pad + GAP) / (POSTER_W + GAP)))
    local cw = math.floor((w - 2 * pad - (cols - 1) * GAP) / cols)
    local ch = math.floor(cw * 4 / 3)
    for i, key in ipairs(keys) do
        local c = self.pool:Get()
        local col, row = (i - 1) % cols, math.floor((i - 1) / cols)
        c:ClearAllPoints()
        c:SetPoint("TOPLEFT", pad + col * (cw + GAP), -y - row * (ch + GAP))
        FillPoster(c, key, cw, faction, level)
        -- the posters come in one after the other when the page opens
        if self.enter then
            local target, wait = c:GetAlpha(), math.min(i, 14) * 0.07
            c:SetAlpha(0)
            M.Tween(c, "enter", 1 + wait, 0.3 + wait, function(v) c:SetAlpha(target * math.max(0, math.min(1, v - wait))) end, 0)
        end
    end
    self.enter = false
    local rows = math.ceil(#keys / cols)
    self.empty:ClearAllPoints()
    self.empty:SetPoint("TOPLEFT", 4, -y - 10); self.empty:SetWidth(w - 40)
    self.empty:SetText(#keys == 0 and L("Tous les donjons sont masqués. Cliquer sur « Masquer des donjons » pour les réafficher.",
        "All dungeons are hidden. Click \"Hide dungeons\" to show them again.") or "")
    self.area:SetContentHeight(y + math.max(1, rows) * (ch + GAP) + 10)
end
end)
