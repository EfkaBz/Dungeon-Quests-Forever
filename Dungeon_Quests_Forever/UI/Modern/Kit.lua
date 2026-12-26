local _, ns = ...
local L = ns.L
local M = {}
ns.Modern = M

-- ===================================================================
-- Default theme ("new interface"): colors, generated textures and widgets.
-- The other files of UI\Modern replace the drawing of the windows and keep
-- the logic of the Classic files (UI\*.lua, UI\Journal\*.lua): each one
-- registers a function with ns.OnModern, called once at ADDON_LOADED when
-- this theme is used (ns.MODERN, see Core.lua). In the Classic theme nothing
-- of this folder runs.
-- ===================================================================
local parts = {}
function ns.OnModern(fn) parts[#parts + 1] = fn end
-- The parts replace functions of the shared tables. If one of them fails (a
-- missing file, a change of the game...), everything is put back and the
-- Classic theme is used: the addon always opens.
function ns.StartModern()
    local tables = { ns, ns.UI, ns.Arrow, ns.Journal, ns.Options, ns.LootFilter, ns.Widgets, ns.Skin, ns.Items,
        ns.Targets, ns.ItemButton }
    for _, page in pairs(ns.Journal.pages) do tables[#tables + 1] = page end
    local saved = {}
    for i, t in ipairs(tables) do
        saved[i] = {}
        for k, v in pairs(t) do saved[i][k] = v end
    end
    for _, fn in ipairs(parts) do
        if not xpcall(fn, geterrorhandler()) then
            for i, t in ipairs(tables) do
                for k in pairs(t) do if saved[i][k] == nil then t[k] = nil end end
                for k, v in pairs(saved[i]) do t[k] = v end
            end
            ns.MODERN = false
            ns.BLIZZ = DQF_DB.theme == "blizzard"
            return
        end
    end
    -- an error while a window is built: say once how to get the Classic theme
    local told
    local function OnError(e)
        if not told then
            told = true
            DEFAULT_CHAT_FRAME:AddMessage("|cff33ff99DQF|r " .. ns.L(
                "le nouveau thème a rencontré une erreur. Pour revenir au thème Classique : /dqf theme classic",
                "the new theme ran into an error. To go back to the Classic theme: /dqf theme classic"))
        end
        return geterrorhandler()(e)
    end
    local function Guard(t, name)
        local fn = t[name]
        t[name] = function(...)
            local args, n = { ... }, select("#", ...)
            xpcall(function() fn(unpack(args, 1, n)) end, OnError)
        end
    end
    Guard(ns.UI, "Init"); Guard(ns.Arrow, "Init"); Guard(ns.Journal, "Build")
    Guard(ns.Options, "Build"); Guard(ns.LootFilter, "Build")
end

local T = "Interface\\AddOns\\Dungeon_Quests_Forever\\Media\\Modern\\"
local WHITE = "Interface\\Buttons\\WHITE8X8"
M.T, M.WHITE = T, WHITE

-- colors taken from the addon icon: dark stone, gold, ember
local C = {
    ink = { 0.035, 0.028, 0.020 }, stone = { 0.090, 0.070, 0.047 }, stone2 = { 0.135, 0.104, 0.066 },
    gold = { 1, 0.79, 0.16 }, ember = { 1, 0.52, 0.12 }, text = { 0.96, 0.90, 0.76 }, white = { 1, 1, 1 },
    muted = { 0.68, 0.61, 0.50 }, dim = { 0.46, 0.41, 0.33 },
    green = { 0.48, 0.88, 0.54 }, blue = { 0.45, 0.77, 1 }, red = { 1, 0.45, 0.35 }, black = { 0, 0, 0 },
}
M.C = C
-- step types: color and icon
M.STEP = {
    accept = { color = C.gold, icon = "accept" }, ["do"] = { color = { 1, 0.54, 0.29 }, icon = "sword" },
    turnin = { color = C.green, icon = "turnin" }, talk = { color = C.blue, icon = "talk" },
}
function M.Hex(c) return ("%02x%02x%02x"):format(c[1] * 255 + 0.5, c[2] * 255 + 0.5, c[3] * 255 + 0.5) end
function M.Paint(text, c) return "|cff" .. M.Hex(c) .. text .. "|r" end

----------------------------------------------------------------------
-- Texts (the game's font, any size)
----------------------------------------------------------------------
local fontFile
function M.FS(parent, size, color, layer)
    local fs = parent:CreateFontString(nil, layer or "OVERLAY", "GameFontHighlight")
    fontFile = fontFile or (GameFontNormal and GameFontNormal:GetFont()) or STANDARD_TEXT_FONT
    if fontFile then fs:SetFont(fontFile, size, "") end
    fs:SetShadowOffset(1, -1)
    fs:SetShadowColor(0, 0, 0, 0.8)
    fs:SetJustifyH("LEFT")
    fs:SetWordWrap(false)
    color = color or C.text
    fs:SetTextColor(color[1], color[2], color[3])
    return fs
end

----------------------------------------------------------------------
-- Tweens: M.Tween(owner, key, to, duration, fn[, from]) calls fn(value)
-- from the current value to `to` (ease out)
----------------------------------------------------------------------
local tweens, driver = {}, CreateFrame("Frame")
driver:Hide()
driver:SetScript("OnUpdate", function(_, elapsed)
    for i = #tweens, 1, -1 do
        local w = tweens[i]
        if not w then break end -- a callback stopped other tweens: next frame
        w.t = w.t + elapsed
        local p = w.dur > 0 and math.min(1, w.t / w.dur) or 1
        local v = w.from + (w.to - w.from) * (1 - (1 - p) ^ 3)
        w.owner.dqfTween[w.key] = v
        if p >= 1 then table.remove(tweens, i) end
        local ok, err = pcall(w.fn, v)
        if not ok then
            if p < 1 then table.remove(tweens, i) end -- never again: one error, not one per frame
            geterrorhandler()(err)
        end
    end
    if #tweens == 0 then driver:Hide() end
end)
function M.Tween(owner, key, to, dur, fn, from)
    owner.dqfTween = owner.dqfTween or {}
    local cur = owner.dqfTween[key]
    if from ~= nil or cur == nil then cur = from or 0 end
    for i = #tweens, 1, -1 do
        if tweens[i].owner == owner and tweens[i].key == key then table.remove(tweens, i) end
    end
    owner.dqfTween[key] = cur
    if math.abs(cur - to) < 0.0005 then
        owner.dqfTween[key] = to
        fn(to)
        return
    end
    tweens[#tweens + 1] = { owner = owner, key = key, from = cur, to = to, dur = dur, t = 0, fn = fn }
    driver:Show()
end

----------------------------------------------------------------------
-- Textures
----------------------------------------------------------------------
-- orient "VERTICAL": c1 at the bottom, c2 at the top; "HORIZONTAL": left, right
function M.Gradient(tex, orient, c1, a1, c2, a2)
    if CreateColor and tex.SetGradient and pcall(tex.SetGradient, tex, orient,
        CreateColor(c1[1], c1[2], c1[3], a1), CreateColor(c2[1], c2[2], c2[3], a2)) then return end
    if tex.SetGradientAlpha then
        tex:SetGradientAlpha(orient, c1[1], c1[2], c1[3], a1, c2[1], c2[2], c2[3], a2)
        return
    end
    tex:SetVertexColor((c1[1] + c2[1]) / 2, (c1[2] + c2[2]) / 2, (c1[3] + c2[3]) / 2, (a1 + a2) / 2)
end

function M.Fade(parent, layer, sub, orient, c1, a1, c2, a2)
    local t = parent:CreateTexture(nil, layer, nil, sub or 0)
    t:SetTexture(WHITE)
    M.Gradient(t, orient, c1, a1, c2, a2)
    return t
end

function M.Solid(parent, layer, c, a, sub)
    local t = parent:CreateTexture(nil, layer, nil, sub or 0)
    t:SetColorTexture(c[1], c[2], c[3], a or 1)
    return t
end

-- Rounded shapes cut in pieces so the corners keep their size.
-- shape:Color(c, a), shape:Grad(top, aTop, bottom, aBottom), :SetShown, :SetAlpha
local Shape = {}
Shape.__index = Shape
function Shape:Color(c, a)
    self.c, self.a = c, a or 1
    for _, t in ipairs(self) do t:SetVertexColor(c[1], c[2], c[3], a or 1) end
end
function Shape:Grad(top, at, bottom, ab)
    for i, t in ipairs(self) do
        local row = self.rows[i]
        if row == 1 then t:SetVertexColor(top[1], top[2], top[3], at)
        elseif row == 3 then t:SetVertexColor(bottom[1], bottom[2], bottom[3], ab)
        else M.Gradient(t, "VERTICAL", bottom, ab, top, at) end
    end
end
function Shape:SetShown(v) for _, t in ipairs(self) do t:SetShown(v) end end
function Shape:SetAlpha(a) for _, t in ipairs(self) do t:SetAlpha(a) end end
function Shape:Blend(mode) for _, t in ipairs(self) do t:SetBlendMode(mode) end end

local function Piece(s, f, file, layer, sub, row, l, r, t, b)
    local p = f:CreateTexture(nil, layer, nil, sub)
    p:SetTexture(file)
    p:SetTexCoord(l, r, t, b)
    s[#s + 1], s.rows[#s.rows + 1] = p, row
    return p
end

-- file: square texture with the same corners on each side; corner: size of a
-- corner on screen; out: how far the shape goes past the frame
function M.Slice(f, file, layer, sub, corner, out)
    out = out or 0
    local s = setmetatable({ rows = {} }, Shape)
    local function P(row, ...) return Piece(s, f, T .. file, layer, sub or 0, row, ...) end
    local tl, tr = P(1, 0, 0.5, 0, 0.5), P(1, 0.5, 1, 0, 0.5)
    local bl, br = P(3, 0, 0.5, 0.5, 1), P(3, 0.5, 1, 0.5, 1)
    tl:SetPoint("TOPLEFT", f, "TOPLEFT", -out, out); tr:SetPoint("TOPRIGHT", f, "TOPRIGHT", out, out)
    bl:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", -out, -out); br:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", out, -out)
    for _, t in ipairs({ tl, tr, bl, br }) do t:SetSize(corner, corner) end
    local a, b = 0.49, 0.51
    local top, bot = P(1, a, b, 0, 0.5), P(3, a, b, 0.5, 1)
    top:SetPoint("TOPLEFT", tl, "TOPRIGHT"); top:SetPoint("BOTTOMRIGHT", tr, "BOTTOMLEFT")
    bot:SetPoint("TOPLEFT", bl, "TOPRIGHT"); bot:SetPoint("BOTTOMRIGHT", br, "BOTTOMLEFT")
    local left, right = P(2, 0, 0.5, a, b), P(2, 0.5, 1, a, b)
    left:SetPoint("TOPLEFT", tl, "BOTTOMLEFT"); left:SetPoint("BOTTOMRIGHT", bl, "TOPRIGHT")
    right:SetPoint("TOPLEFT", tr, "BOTTOMLEFT"); right:SetPoint("BOTTOMRIGHT", br, "TOPRIGHT")
    local mid = P(2, a, b, a, b)
    mid:SetPoint("TOPLEFT", tl, "BOTTOMRIGHT"); mid:SetPoint("BOTTOMRIGHT", br, "TOPLEFT")
    return s
end

-- Rounded box. o: r (corner radius), fill = {color, alpha}, fill2 = {color, alpha}
-- (bottom of a gradient), edge = {color, alpha}, halo = {color, alpha, size}
-- -> f.fill, f.edge, f.halo
function M.Box(f, o)
    local corner = o.r * 32 / 28
    if o.halo then
        local size = o.halo[3] or 30
        f.halo = M.Slice(f, "Halo", "BACKGROUND", -8, size * 64 / 34, size)
        f.halo:Color(o.halo[1], o.halo[2])
        f.halo:Blend(o.halo[4] or "BLEND")
    end
    f.fill = M.Slice(f, "RoundFill", "BACKGROUND", -6, corner)
    if o.fill2 then f.fill:Grad(o.fill[1], o.fill[2] or 1, o.fill2[1], o.fill2[2] or 1)
    else f.fill:Color(o.fill[1], o.fill[2]) end
    if o.edge then
        f.edge = M.Slice(f, "RoundEdge", "BORDER", 0, corner)
        f.edge:Color(o.edge[1], o.edge[2])
    end
    return f
end

-- Horizontal pill (round ends) filling a frame of height h
function M.Pill(f, h, layer, sub, file)
    local s = setmetatable({ rows = {} }, Shape)
    local function P(...) return Piece(s, f, T .. (file or "PillFill"), layer or "BACKGROUND", sub or 0, 2, ...) end
    local l, r, m = P(0, 0.5, 0, 1), P(0.5, 1, 0, 1), P(0.49, 0.51, 0, 1)
    l:SetPoint("TOPLEFT"); l:SetPoint("BOTTOMLEFT"); l:SetWidth(h / 2)
    r:SetPoint("TOPRIGHT"); r:SetPoint("BOTTOMRIGHT"); r:SetWidth(h / 2)
    m:SetPoint("TOPLEFT", l, "TOPRIGHT"); m:SetPoint("BOTTOMRIGHT", r, "BOTTOMLEFT")
    return s
end

-- Icons of our own set (atlas 8 x 8)
local ICONS = { dungeon = 0, raid = 1, key = 2, world = 3, filter = 4, options = 5, search = 6, close = 7, down = 8,
    back = 9, next = 10, plus = 11, minus = 12, check = 13, sword = 14, accept = 15, turnin = 16, talk = 17, share = 18,
    menu = 19, book = 20, route = 21, pin = 22, group = 23, eye = 24, eyeoff = 25, map = 26, skull = 27, target = 28,
    bag = 29, chain = 30, palette = 31, gear = 32, lock = 33, auto = 34, refresh = 35, grip = 36, flag = 37, star = 38 }
function M.SetIcon(tex, name, size)
    local i = ICONS[name] or ICONS.star
    tex:SetTexture(T .. ((size or 20) > 22 and "Icons" or "IconsS"))
    local x, y = (i % 8) / 8, math.floor(i / 8) / 8
    tex:SetTexCoord(x, x + 0.125, y, y + 0.125)
end
function M.Icon(parent, name, size, c, layer, sub)
    local t = parent:CreateTexture(nil, layer or "ARTWORK", nil, sub or 0)
    t:SetSize(size, size)
    M.SetIcon(t, name, size)
    c = c or C.text
    t:SetVertexColor(c[1], c[2], c[3])
    return t
end

local function Mask(frame, tex, file)
    if not (frame.CreateMaskTexture and tex.AddMaskTexture) then return end
    local m = frame:CreateMaskTexture()
    m:SetTexture(T .. file, "CLAMP", "CLAMP")
    tex:AddMaskTexture(m)
    return m
end
-- cuts the whole picture: "MaskIcon" (square icons), "Disc", "MaskPoster" (3:4),
-- "MaskTile", "MaskFade" (vanishes at the bottom); over = region the mask covers
function M.MaskAll(frame, tex, file, over)
    local m = Mask(frame, tex, file)
    if m then m:SetAllPoints(over or tex) end
end
-- cuts corners of a picture of any size: corners = { "TL", "TR", "BL", "BR" } (3 at most)
local POINT = { TL = "TOPLEFT", TR = "TOPRIGHT", BL = "BOTTOMLEFT", BR = "BOTTOMRIGHT" }
function M.MaskCorners(frame, tex, r, corners)
    for _, c in ipairs(corners) do
        local m = Mask(frame, tex, "Mask" .. c)
        if m then
            m:SetSize(r * 64 / 56, r * 64 / 56)
            m:SetPoint(POINT[c], tex, POINT[c])
        end
    end
end

-- Picture of a dungeon cut to w x h without stretching it. zoom >= 1
function M.Cover(tex, d, w, h, zoom)
    local c = d.artCoord or { 0, 1, 0, 1 }
    -- the game's old loading screens are 4:3 pictures, the others are wide
    local screen = c[1] > 0.01 and 4 / 3 or 16 / 9
    local cw, ch = c[2] - c[1], c[4] - c[3]
    local have, want = cw * screen / ch, w / math.max(1, h)
    local uw, uh = cw, ch
    if have > want then uw = cw * want / have else uh = ch * have / want end
    uw, uh = uw / (zoom or 1), uh / (zoom or 1)
    local x, y = (c[1] + c[2]) / 2, (c[3] + c[4]) / 2
    tex:SetTexCoord(x - uw / 2, x + uw / 2, y - uh / 2, y + uh / 2)
end

-- ring of the boss pins on the maps
function M.PinRing(ring)
    ring:ClearAllPoints()
    ring:SetPoint("TOPLEFT", -2, 2); ring:SetPoint("BOTTOMRIGHT", 2, -2)
    ring:SetTexture(T .. "DiscEdge")
    ring:SetTexCoord(0, 1, 0, 1)
    ring:SetVertexColor(C.gold[1], C.gold[2], C.gold[3])
end

----------------------------------------------------------------------
-- Tooltip lines, hover
----------------------------------------------------------------------
-- tip: text, function returning a text, or function(tooltip) filling it (fill = true)
local function ShowTip(b)
    local tip = b.tip
    if not tip then return end
    GameTooltip:SetOwner(b, b.tipAnchor or "ANCHOR_TOP")
    if b.tipFill then tip(GameTooltip)
    else GameTooltip:AddLine(type(tip) == "function" and tip() or tip, 1, 1, 1, true) end
    GameTooltip:Show()
end
function M.Hover(b, fn, dur)
    b:SetScript("OnEnter", function(s) M.Tween(s, "hover", 1, dur or 0.16, fn); ShowTip(s) end)
    b:SetScript("OnLeave", function(s) M.Tween(s, "hover", 0, dur or 0.22, fn); GameTooltip_Hide() end)
    b:HookScript("OnHide", function(s) M.Tween(s, "hover", 0, 0, fn, 0) end)
    fn(0)
end

----------------------------------------------------------------------
-- Buttons
----------------------------------------------------------------------
-- style "primary" (gold) or nil (quiet); icon = name of our set;
-- template = secure template, whose own click must be kept (no onClick)
function M.Button(parent, text, width, height, onClick, tip, style, icon, template)
    local b = CreateFrame("Button", nil, parent, template)
    height = height or 24
    b:SetSize(width or 120, height)
    local primary = style == "primary"
    b.bg = M.Pill(b, height, "BACKGROUND", -4)
    b.rim = M.Pill(b, height, "BORDER", 0, "PillEdge")
    b.glow = M.Slice(b, "Halo", "BACKGROUND", -8, 14 * 64 / 34, 14)
    b.glow:Blend("ADD")
    b.text = M.FS(b, height >= 30 and 13 or 12, primary and { 0.12, 0.07, 0.01 } or C.text)
    if primary then b.text:SetShadowColor(1, 0.95, 0.7, 0.35) end
    if icon then
        b.icon = M.Icon(b, icon, height >= 30 and 18 or 15, primary and { 0.12, 0.07, 0.01 } or C.gold)
        b.icon:SetPoint("LEFT", height * 0.42, 0)
        b.text:SetPoint("CENTER", 9, 0)
    else
        b.text:SetPoint("CENTER")
    end
    b.text:SetText(text or "")
    M.Hover(b, function(v)
        if primary then
            b.bg:Color({ 1, 0.74 + 0.10 * v, 0.14 + 0.16 * v }, 1)
            b.rim:Color({ 1, 0.93, 0.62 }, 0.55 + 0.35 * v)
            b.glow:Color(C.ember, 0.22 + 0.30 * v)
        else
            b.bg:Color({ 0.16 + 0.16 * v, 0.12 + 0.11 * v, 0.075 + 0.05 * v }, 0.88)
            b.rim:Color(C.gold, 0.26 + 0.55 * v)
            b.glow:Color(C.ember, 0.22 * v)
        end
    end)
    b.tip = tip
    b:SetScript("OnMouseDown", function(s) s.text:SetAlpha(0.65) end)
    b:SetScript("OnMouseUp", function(s) s.text:SetAlpha(1) end)
    if not template then
        b:SetScript("OnClick", function(s, btn) PlaySound(856); if onClick then onClick(s, btn) end end)
    end
    function b:SetLabel(t) self.text:SetText(t) end
    b.SetText = b.SetLabel
    function b:FitText(pad)
        self:SetWidth(math.max(40, math.ceil(self.text:GetStringWidth() + (pad or 20) + (self.icon and 20 or 4))))
    end
    return b
end

-- Round icon button; tip as in ShowTip (fill = the function fills the tooltip)
function M.IconButton(parent, icon, size, onClick, tip, fill)
    local b = CreateFrame("Button", nil, parent)
    b:SetSize(size, size)
    b.disc = b:CreateTexture(nil, "BACKGROUND")
    b.disc:SetAllPoints(); b.disc:SetTexture(T .. "Disc")
    b.icon = M.Icon(b, icon, math.floor(size * 0.66 + 0.5))
    b.icon:SetPoint("CENTER")
    b.tip, b.tipFill = tip, fill
    M.Hover(b, function(v)
        b.disc:SetVertexColor(C.gold[1], C.gold[2], C.gold[3], 0.05 + 0.17 * v)
        b.icon:SetVertexColor(0.86 + 0.14 * v, 0.79 + 0.04 * v, 0.62 - 0.30 * v)
    end)
    b:SetScript("OnClick", function(s, btn) if onClick then onClick(s, btn) end end)
    function b:SetIcon(name) M.SetIcon(self.icon, name, self.icon:GetWidth()) end
    return b
end

-- Dropdown: pill with the current choice; items() gives the menu
function M.Dropdown(parent, width, height, icon, items, tip)
    local b = M.Button(parent, "", width, height, nil, tip, nil, icon)
    b.menuBelow = true
    b.arrow = M.Icon(b, "down", 14, C.gold)
    b.arrow:SetPoint("RIGHT", -8, 0)
    b.text:ClearAllPoints()
    b.text:SetPoint("LEFT", icon and height * 0.42 + 20 or 12, 0)
    b:SetScript("OnClick", function(s) PlaySound(856); ns.ShowMenu(s, items()) end)
    function b:FitText() self:SetWidth(math.ceil(self.text:GetStringWidth() + (icon and height * 0.42 + 20 or 12) + 28)) end
    return b
end

-- Switch: CheckButton with a sliding knob
function M.Switch(parent, get, set)
    local c = CreateFrame("CheckButton", nil, parent)
    c:SetSize(38, 20)
    c.bg = M.Pill(c, 20, "BACKGROUND", 0)
    c.rim = M.Pill(c, 20, "BORDER", 0, "PillEdge")
    c.knob = c:CreateTexture(nil, "ARTWORK")
    c.knob:SetSize(14, 14); c.knob:SetTexture(T .. "Disc")
    local function Draw(v)
        c.knob:SetPoint("LEFT", 3 + 18 * v, 0)
        c.bg:Color({ 0.17 + 0.83 * v, 0.13 + 0.50 * v, 0.09 + 0.05 * v }, 0.95)
        c.rim:Color(C.gold, 0.25 + 0.5 * v)
        c.knob:SetVertexColor(0.66 + 0.34 * v, 0.6 + 0.38 * v, 0.5 + 0.38 * v)
    end
    function c:Sync(now)
        self:SetChecked(get() and true or false)
        M.Tween(self, "knob", self:GetChecked() and 1 or 0, now and 0 or 0.18, Draw)
    end
    c:SetScript("OnClick", function(s)
        PlaySound(s:GetChecked() and 856 or 857)
        set(s:GetChecked() and true or false)
        s:Sync()
    end)
    c:SetScript("OnShow", function(s) s:Sync(true) end)
    c:Sync(true)
    return c
end

-- Slider with a filled track; fmt(value) -> text
function M.Slider(parent, width, min, max, step, get, set, fmt)
    local s = CreateFrame("Slider", nil, parent)
    s:SetOrientation("HORIZONTAL")
    s:SetSize(width, 18)
    local track = CreateFrame("Frame", nil, s)
    track:SetPoint("LEFT"); track:SetPoint("RIGHT"); track:SetHeight(6)
    track:SetFrameLevel(math.max(0, s:GetFrameLevel() - 1))
    M.Pill(track, 6, "BACKGROUND"):Color({ 0.2, 0.155, 0.10 }, 1)
    local fill = CreateFrame("Frame", nil, track)
    fill:SetPoint("LEFT"); fill:SetHeight(6)
    fill:SetFrameLevel(track:GetFrameLevel())
    M.Pill(fill, 6, "BORDER"):Color(C.gold, 1)
    s:SetThumbTexture(T .. "Disc")
    s:GetThumbTexture():SetSize(16, 16)
    s:GetThumbTexture():SetVertexColor(1, 0.95, 0.80)
    s:SetMinMaxValues(min, max)
    s:SetValueStep(step)
    s:SetObeyStepOnDrag(true)
    s:EnableMouseWheel(true)
    s:SetScript("OnMouseWheel", function(self, d) self:SetValue(self:GetValue() + d * step) end)
    s.value = M.FS(s, 12, C.gold)
    s.value:SetPoint("LEFT", s, "RIGHT", 10, 0)
    local function Draw(v)
        fill:SetWidth(math.max(6, width * (v - min) / (max - min)))
        s.value:SetText(fmt(v))
    end
    s:SetScript("OnValueChanged", function(self, v)
        Draw(v)
        if not self.syncing then set(v) end
    end)
    function s:Sync()
        self.syncing = true
        self:SetValue(get())
        self.syncing = false
        Draw(get())
    end
    s:SetScript("OnShow", s.Sync)
    s:Sync()
    return s
end

-- Progress bar: bar:Set(0-1[, color]) (animated)
function M.Bar(parent, height, color)
    local b = CreateFrame("Frame", nil, parent)
    b:SetHeight(height)
    b.track = M.Pill(b, height, "BACKGROUND")
    b.track:Color({ 0, 0, 0 }, 0.55)
    b.on = CreateFrame("Frame", nil, b)
    b.on:SetPoint("LEFT"); b.on:SetHeight(height)
    b.fill = M.Pill(b.on, height, "ARTWORK")
    b.fill:Color(color or C.gold, 1)
    b.value = 0
    local function Draw(v)
        b.value = v
        local w = b:GetWidth()
        b.on:SetShown(v > 0.001)
        b.on:SetWidth(math.max(height, (w or 0) * v))
    end
    function b:Set(v, c)
        if c then self.fill:Color(c, 1) end
        M.Tween(self, "value", math.max(0, math.min(1, v or 0)), 0.5, Draw)
    end
    b:SetScript("OnSizeChanged", function() Draw(b.value) end)
    Draw(0)
    return b
end

-- Progress ring: ring:Set(0-1[, color]) ; ring.text in the middle
function M.Ring(parent, size, thin)
    local file = thin and "RingThin" or "Ring"
    local r = CreateFrame("Frame", nil, parent)
    r:SetSize(size, size)
    r.back = r:CreateTexture(nil, "BACKGROUND")
    r.back:SetAllPoints(); r.back:SetTexture(T .. "Disc"); r.back:SetVertexColor(0.04, 0.03, 0.02, 0.72)
    r.track = r:CreateTexture(nil, "BORDER")
    r.track:SetAllPoints(); r.track:SetTexture(T .. file); r.track:SetVertexColor(1, 0.9, 0.7, 0.16)
    -- two halves cut at the middle, each holding half a ring that turns
    local halves = {}
    for i, side in ipairs({ "RIGHT", "LEFT" }) do
        local clip = CreateFrame("Frame", nil, r)
        clip:SetPoint("TOP" .. side); clip:SetPoint("BOTTOM" .. side); clip:SetWidth(size / 2)
        clip:SetClipsChildren(true)
        local hold = CreateFrame("Frame", nil, clip)
        hold:SetPoint("TOP" .. side); hold:SetSize(size, size)
        local t = hold:CreateTexture(nil, "ARTWORK")
        t:SetAllPoints(); t:SetTexture(T .. file .. "Half")
        halves[i] = t
    end
    local top = CreateFrame("Frame", nil, r)
    top:SetAllPoints()
    r.text = M.FS(top, math.floor(size * 0.24), C.white)
    r.text:SetPoint("CENTER"); r.text:SetJustifyH("CENTER")
    r.color = C.gold
    local function Draw(v)
        local deg = v * 360
        halves[1]:SetShown(deg > 0.5)
        halves[1]:SetRotation(math.rad(180 - math.min(180, deg)))
        halves[2]:SetShown(deg > 180)
        halves[2]:SetRotation(math.rad(180 - deg))
        for _, t in ipairs(halves) do t:SetVertexColor(r.color[1], r.color[2], r.color[3]) end
    end
    function r:Set(v, color, now)
        if color then self.color = color end
        v = math.max(0, math.min(1, v or 0))
        M.Tween(self, "value", v, now and 0 or 0.6, Draw)
        Draw(self.dqfTween.value)
    end
    Draw(0)
    return r
end

-- Small label in a pill: chip:Set(text, color)
function M.Chip(parent, height)
    local c = CreateFrame("Frame", nil, parent)
    height = height or 20
    c:SetSize(40, height)
    c.bg = M.Pill(c, height, "BACKGROUND")
    c.rim = M.Pill(c, height, "BORDER", 0, "PillEdge")
    c.text = M.FS(c, height >= 20 and 11 or 10)
    c.text:SetPoint("CENTER")
    function c:Set(text, color)
        color = color or C.text
        self.text:SetText(text)
        self.text:SetTextColor(color[1], color[2], color[3])
        self.bg:Color(C.ink, 0.72)
        self.rim:Color(color, 0.35)
        self:SetWidth(math.ceil(self.text:GetStringWidth()) + height)
    end
    return c
end

-- Row of chips: chips:Set({ {text, color}, ... }) ; returns the width used
function M.Chips(parent, height, gap)
    local row = CreateFrame("Frame", nil, parent)
    row:SetSize(10, height or 20)
    row.list = {}
    function row:Set(items)
        local x = 0
        for i, it in ipairs(items) do
            local c = self.list[i] or M.Chip(self, height)
            self.list[i] = c
            c:Set(it[1], it[2])
            c:ClearAllPoints()
            c:SetPoint("LEFT", x, 0)
            c:Show()
            x = x + c:GetWidth() + (gap or 6)
        end
        for i = #items + 1, #self.list do self.list[i]:Hide() end
        self:SetWidth(math.max(10, x))
        return x
    end
    return row
end

-- Rising sparks over the bottom of a frame (only drawn while it is shown)
function M.Embers(parent, count, height)
    local f = CreateFrame("Frame", nil, parent)
    f:SetAllPoints()
    for i = 1, count do
        local t = f:CreateTexture(nil, "OVERLAY")
        local size = 4 + (i * 7) % 6
        t:SetSize(size, size)
        t:SetTexture(T .. "Glow")
        t:SetBlendMode("ADD")
        t:SetVertexColor(1, 0.55 + 0.04 * (i % 5), 0.2)
        t:SetAlpha(0)
        local g = t:CreateAnimationGroup()
        g:SetLooping("REPEAT")
        local dur = 5 + (i * 1.7) % 5
        local up = g:CreateAnimation("Translation")
        up:SetOffset(((i * 37) % 50) - 25, height)
        up:SetDuration(dur)
        local a = g:CreateAnimation("Alpha")
        a:SetFromAlpha(0); a:SetToAlpha(0.8); a:SetDuration(dur * 0.3)
        local b = g:CreateAnimation("Alpha")
        b:SetFromAlpha(0.8); b:SetToAlpha(0); b:SetDuration(dur * 0.6); b:SetStartDelay(dur * 0.35)
        t.anim, t.at = g, ((i * 61) % 97) / 97
    end
    local dots = { f:GetRegions() }
    local function Place()
        local w = f:GetWidth() or 0
        for i, t in ipairs(dots) do
            t:ClearAllPoints()
            t:SetPoint("CENTER", f, "BOTTOMLEFT", w * t.at, (i * 13) % 40)
        end
    end
    f:SetScript("OnSizeChanged", Place)
    f:SetScript("OnShow", function() for _, t in ipairs(dots) do t.anim:Play() end end)
    f:SetScript("OnHide", function() for _, t in ipairs(dots) do t.anim:Stop() end end)
    Place()
    for _, t in ipairs(dots) do t.anim:Play() end
    return f
end

-- Light band crossing a frame of width w (clipped by the frame): f:Sweep()
function M.Sweep(f)
    local clip = CreateFrame("Frame", nil, f)
    clip:SetAllPoints()
    clip:SetClipsChildren(true)
    local hold = CreateFrame("Frame", nil, clip)
    hold:SetPoint("TOPLEFT"); hold:SetPoint("BOTTOMLEFT"); hold:SetWidth(70)
    local t = hold:CreateTexture(nil, "OVERLAY")
    t:SetAllPoints(); t:SetTexture(T .. "Shine"); t:SetBlendMode("ADD")
    t:SetVertexColor(1, 0.9, 0.6, 0.35)
    clip:Hide()
    function f:PlaySweep()
        clip:Show()
        local w = self:GetWidth() + 70
        M.Tween(self, "sweep", 1, 0.8, function(v)
            hold:SetPoint("TOPLEFT", -70 + w * v, 0); hold:SetPoint("BOTTOMLEFT", -70 + w * v, 0)
            if v >= 1 then clip:Hide() end
        end, 0)
    end
end

-- Window shell: rounded dark box with a gold hairline and an ember halo
function M.Window(f, r)
    return M.Box(f, { r = r or 14, fill = { C.stone, 0.97 }, fill2 = { C.ink, 0.985 }, edge = { C.gold, 0.42 },
        halo = { C.ember, 0.20, 30 } })
end

-- Corner to resize a window
function M.Grip(parent, onDown, onUp)
    local g = M.IconButton(parent, "grip", 18, nil, function() return L("Glisser pour redimensionner", "Drag to resize") end)
    g.disc:Hide()
    g:SetScript("OnMouseDown", onDown)
    g:SetScript("OnMouseUp", onUp)
    return g
end

----------------------------------------------------------------------
-- Tooltip: the game's one takes our look while it belongs to one of our
-- frames, and gets its own back as soon as it is used by something else
----------------------------------------------------------------------
local OURS = { DQF_Frame = true, DQF_Journal = true, DQF_OptionsFrame = true, DQF_LootFilter = true, DQF_Arrow = true }
local function IsOurs(owner)
    local ok, res = pcall(function()
        local f = owner
        for _ = 1, 25 do
            if not f or (f.IsForbidden and f:IsForbidden()) then return false end
            local name = f.GetName and f:GetName()
            if name and OURS[name] then return true end
            f = f:GetParent()
        end
        return false
    end)
    return ok and res
end
local tipSkin
local function SkinTip(on)
    local nine = GameTooltip.NineSlice
    if on and not tipSkin then
        tipSkin = CreateFrame("Frame", nil, GameTooltip)
        tipSkin:SetAllPoints()
        M.Box(tipSkin, { r = 9, fill = { C.stone2, 0.97 }, fill2 = { C.ink, 0.98 }, edge = { C.gold, 0.5 },
            halo = { C.black, 0.7, 16 } })
        local line = M.Fade(tipSkin, "BORDER", 1, "HORIZONTAL", C.gold, 0.9, C.ember, 0)
        line:SetPoint("TOPLEFT", 9, -1); line:SetPoint("TOPRIGHT", -40, -1); line:SetHeight(1.5)
    end
    if not tipSkin then return end
    if on then tipSkin:SetFrameLevel(GameTooltip:GetFrameLevel()) end
    tipSkin:SetShown(on)
    if nine then nine:SetAlpha(on and 0 or 1) end
end
local function HookTip()
    if not GameTooltip then return end
    hooksecurefunc(GameTooltip, "SetOwner", function(_, owner) SkinTip(IsOurs(owner)) end)
    GameTooltip:HookScript("OnHide", function() SkinTip(false) end)
end

----------------------------------------------------------------------
-- Menus (same items as ns.ShowMenu of UI\MainWindow.lua)
----------------------------------------------------------------------
local ROW, MENU_PAD = 24, 8
local menu = { levels = {} }
local OpenLevel

local function CloseFrom(n)
    for i = n, #menu.levels do menu.levels[i]:Hide() end
end
local function MenuRow(lv)
    local r = CreateFrame("Button", nil, lv)
    r:SetHeight(ROW)
    r.bg = M.Slice(r, "RoundFill", "BACKGROUND", 0, 8)
    r.text = M.FS(r, 12)
    r.text:SetPoint("LEFT", 28, 0)
    r.dot = r:CreateTexture(nil, "ARTWORK")
    r.dot:SetSize(12, 12); r.dot:SetPoint("LEFT", 9, 0); r.dot:SetTexture(T .. "DiscEdge")
    r.on = M.Icon(r, "check", 14, C.gold, "OVERLAY")
    r.on:SetPoint("CENTER", r.dot, "CENTER")
    r.more = M.Icon(r, "next", 13, C.muted)
    r.more:SetPoint("RIGHT", -6, 0)
    local function Paint(v)
        r.bg:Color(C.gold, 0.16 * v)
        local c = (r.item and r.item.isTitle) and C.gold or C.text
        r.text:SetTextColor(c[1], c[2], c[3])
    end
    r.Paint = Paint
    r:SetScript("OnEnter", function(s)
        if s.item.isTitle then return end
        M.Tween(s, "hover", 1, 0.1, Paint)
        CloseFrom(lv.n + 1)
        if s.item.children then OpenLevel(lv.n + 1, s.item.children, s) end
    end)
    r:SetScript("OnLeave", function(s) M.Tween(s, "hover", 0, 0.15, Paint) end)
    r:SetScript("OnClick", function(s)
        local it = s.item
        if it.isTitle or it.children then return end
        PlaySound(856)
        if it.check then
            -- options stay open: the tick follows the setting
            C_Timer.After(0, function()
                it[2]()
                if lv:IsShown() then lv:Fill(lv.items) end
            end)
            return
        end
        menu.root:Hide()
        if it[2] then C_Timer.After(0, it[2]) end
    end)
    return r
end

local function MenuLevel(n)
    local lv = CreateFrame("Frame", nil, menu.root)
    lv.n = n
    lv:SetFrameLevel(menu.root:GetFrameLevel() + n * 10)
    lv:SetClampedToScreen(true)
    lv:EnableMouse(true)
    M.Box(lv, { r = 11, fill = { C.stone2, 0.99 }, fill2 = { C.ink, 0.99 }, edge = { C.gold, 0.45 }, halo = { C.black, 0.75, 22 } })
    lv.rows = {}
    function lv:Fill(items)
        self.items = items
        local w = 120
        for i, it in ipairs(items) do
            local r = self.rows[i] or MenuRow(self)
            self.rows[i] = r
            r.item = it
            local state = it.checked and it.checked()
            r.text:SetText(it[1])
            r.text:ClearAllPoints()
            r.text:SetPoint("LEFT", it.isTitle and 10 or 28, 0)
            r.dot:SetShown(it.checked ~= nil)
            r.dot:SetVertexColor(C.gold[1], C.gold[2], C.gold[3], state and 0 or 0.4)
            r.on:SetShown(state and true or false)
            r.more:SetShown(it.children ~= nil)
            r:EnableMouse(not it.isTitle)
            r.Paint(0)
            r:Show()
            w = math.max(w, r.text:GetStringWidth() + 62)
        end
        for i = #items + 1, #self.rows do self.rows[i]:Hide() end
        for i = 1, #items do
            local r = self.rows[i]
            r:ClearAllPoints()
            r:SetPoint("TOPLEFT", MENU_PAD - 2, -MENU_PAD - (i - 1) * ROW)
            r:SetWidth(w)
        end
        self:SetSize(w + 2 * (MENU_PAD - 2), #items * ROW + 2 * MENU_PAD)
    end
    lv:Hide()
    menu.levels[n] = lv
    return lv
end

function OpenLevel(n, items, row)
    local lv = menu.levels[n] or MenuLevel(n)
    lv:Fill(items)
    lv:ClearAllPoints()
    if row then
        -- on the right of the row, or on its left when there is no room
        local right = row:GetRight() or 0
        if right + lv:GetWidth() + 10 > UIParent:GetWidth() then lv:SetPoint("TOPRIGHT", row, "TOPLEFT", -4, MENU_PAD)
        else lv:SetPoint("TOPLEFT", row, "TOPRIGHT", 4, MENU_PAD) end
    end
    lv:Show()
    M.Tween(lv, "alpha", 1, 0.14, function(v) lv:SetAlpha(v) end, 0)
    return lv
end

local function ShowMenu(anchor, items)
    local root = menu.root
    if not root then
        root = CreateFrame("Button", "DQF_ModernMenu", UIParent)
        root:SetAllPoints(UIParent)
        root:SetFrameStrata("FULLSCREEN_DIALOG")
        root:RegisterForClicks("AnyUp")
        root:SetScript("OnClick", root.Hide) -- click outside: close
        root:SetScript("OnHide", function() CloseFrom(1) end)
        root:Hide()
        tinsert(UISpecialFrames, "DQF_ModernMenu")
        menu.root = root
    end
    -- a second click on the same dropdown closes it (the click lands on root)
    CloseFrom(1)
    root:Show()
    local lv = OpenLevel(1, items)
    if anchor and anchor.menuBelow then
        lv:SetPoint("TOPRIGHT", anchor, "BOTTOMRIGHT", 0, -6)
    else
        local x, y = GetCursorPosition()
        local s = UIParent:GetEffectiveScale()
        lv:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", x / s - 6, y / s + 6)
    end
end

----------------------------------------------------------------------
-- Confirmation box: reads the texts and actions of StaticPopupDialogs
----------------------------------------------------------------------
-- "reload" = its button is the secure one that runs /reload, see ns.SecureReload
local asks = {}
local function BuildAsk(kind)
    local reload = kind == "reload"
    local name = reload and "DQF_ConfirmReload" or "DQF_Confirm"
    local ask = CreateFrame("Frame", name, UIParent)
    ask:SetFrameStrata("FULLSCREEN_DIALOG")
    ask:SetToplevel(true)
    ask:SetPoint("CENTER", 0, 120)
    ask:EnableMouse(true)
    M.Window(ask, 14)
    ask.text = M.FS(ask, 13)
    ask.text:SetPoint("TOP", 0, -24); ask.text:SetWidth(340)
    ask.text:SetWordWrap(true); ask.text:SetJustifyH("CENTER")
    if reload then
        ask.yes = M.Button(ask, "", 130, 28, nil, nil, "primary", nil, "SecureActionButtonTemplate")
        ns.SecureReload(ask.yes, ask)
    else
        ask.yes = M.Button(ask, "", 130, 28, function()
            local d = ask.info
            ask:Hide()
            if d and d.reload then ask.save(); ns.ReloadHint() -- in combat only
            elseif d and d.OnAccept then d.OnAccept(ask, ask.data) end
        end, nil, "primary")
    end
    ask.yes:SetPoint("BOTTOMRIGHT", ask, "BOTTOM", -6, 18)
    ask.no = M.Button(ask, "", 130, 28, function() ask:Hide() end)
    ask.no:SetPoint("BOTTOMLEFT", ask, "BOTTOM", 6, 18)
    ask:Hide()
    tinsert(UISpecialFrames, name)
    ns.Anim.Window(ask, true)
    return ask
end
local function Confirm(which, data)
    local info = StaticPopupDialogs[which]
    if not info then return end
    local kind = info.reload and not InCombatLockdown() and "reload" or "plain"
    for k, other in pairs(asks) do if k ~= kind and other:IsShown() then other:Hide() end end
    local ask = asks[kind]
    if not ask then ask = BuildAsk(kind); asks[kind] = ask end
    ask.info, ask.data = info, data
    ask.save = function() if info.save then info.save(data) end end
    ask.text:SetText(info.text)
    ask.yes:SetLabel(info.button1); ask.no:SetLabel(info.button2)
    ask:SetSize(400, 24 + math.ceil(ask.text:GetStringHeight()) + 24 + 28 + 18)
    ask:Hide()
    ask:Show()
end

----------------------------------------------------------------------
-- Replaces the building blocks used by the shared files
----------------------------------------------------------------------
ns.OnModern(function()
    local W, S = ns.Widgets, ns.Skin
    local THEME = { name = { "Par défaut", "Default" }, bg = C.stone, border = C.gold, bar = C.stone2, accent = C.gold }
    function ns.Theme() return THEME end
    function ns.ApplyTheme() end -- one look: nothing to repaint
    ns.ShowMenu, ns.Confirm = ShowMenu, Confirm
    HookTip()

    -- rounded panel with the backdrop functions the shared code calls
    function ns.Panel(parent, role, frameType, flat)
        local p = CreateFrame(frameType or "Frame", nil, parent)
        M.Box(p, { r = flat and 5 or 12, fill = { role == "bar" and C.stone2 or C.ink, 0.9 }, edge = { C.gold, 0.3 } })
        function p:SetBackdrop() end
        function p:SetBackdropColor(r, g, b, a) self.fill:Color({ r, g, b }, a) end
        function p:SetBackdropBorderColor(r, g, b, a) self.edge:Color({ r, g, b }, a) end
        return p
    end

    -- small windows docked under the tracker (targets, quest item)
    function ns.DockedFrame(name, title, height)
        local f = CreateFrame("Frame", name, DQF_Frame)
        f:SetHeight(height)
        f.body = CreateFrame("Frame", nil, f)
        f.body:SetAllPoints()
        M.Box(f.body, { r = 12, fill = { C.stone, 0.96 }, fill2 = { C.ink, 0.97 }, edge = { C.gold, 0.34 }, halo = { C.black, 0.55, 16 } })
        f.title = M.FS(f.body, 10, C.gold)
        f.title:SetPoint("TOPLEFT", 12, -8)
        f.title:SetText(title)
        f.ApplyTheme = function() end
        return f
    end

    -- square box with a gold tick
    function S.CheckBox(parent, size)
        local c = CreateFrame("CheckButton", nil, parent)
        c:SetSize(size, size)
        M.Box(c, { r = 4, fill = { C.ink, 0.9 }, edge = { C.gold, 0.5 } })
        c:SetCheckedTexture(T .. "IconsS")
        local t = c:GetCheckedTexture()
        M.SetIcon(t, "check", size)
        t:SetVertexColor(C.gold[1], C.gold[2], C.gold[3])
        return c
    end

    function W.Button(parent, text, width, height, onClick, tip) return M.Button(parent, text, width, height, onClick, tip) end

    function W.Heading(parent, text)
        local h = M.FS(parent, 12, C.gold)
        h:SetText(text)
        h.line = M.Fade(parent, "ARTWORK", 0, "HORIZONTAL", C.gold, 0.45, C.gold, 0)
        h.line:SetPoint("TOPLEFT", h, "BOTTOMLEFT", 0, -4)
        h.line:SetHeight(1)
        return h
    end

    -- same functions as the Classic one, with a smooth scroll and a slim bar;
    -- area.onScroll(value) is called when the position changes
    function W.ScrollArea(parent)
        local sf = CreateFrame("ScrollFrame", nil, parent)
        local child = CreateFrame("Frame", nil, sf)
        child:SetSize(1, 1)
        sf:SetScrollChild(child)
        sf.child = child
        sf:EnableMouseWheel(true)
        local bar = CreateFrame("Slider", nil, sf)
        bar:SetOrientation("VERTICAL")
        bar:SetWidth(5)
        bar:SetPoint("TOPRIGHT", 0, -4); bar:SetPoint("BOTTOMRIGHT", 0, 4)
        local track = M.Solid(bar, "BACKGROUND", C.white, 0.05)
        track:SetAllPoints()
        bar:SetThumbTexture(WHITE)
        bar:GetThumbTexture():SetSize(5, 40)
        bar:SetMinMaxValues(0, 0)
        bar:SetValue(0)
        M.Hover(bar, function(v) bar:GetThumbTexture():SetVertexColor(C.gold[1], C.gold[2], C.gold[3], 0.45 + 0.5 * v) end)
        bar:SetScript("OnValueChanged", function(_, v)
            sf:SetVerticalScroll(v)
            if sf.onScroll then sf.onScroll(v) end
        end)
        sf.bar = bar
        function sf:Glide(y, now)
            local _, max = bar:GetMinMaxValues()
            y = math.max(0, math.min(max, y))
            self.goal = y
            M.Tween(self, "scroll", y, now and 0 or 0.25, function(v) bar:SetValue(v) end, bar:GetValue())
        end
        sf:SetScript("OnMouseWheel", function(s, d)
            local moving = s.goal and s.dqfTween and math.abs((s.dqfTween.scroll or 0) - bar:GetValue()) < 1
            s:Glide((moving and s.goal or bar:GetValue()) - d * 70)
        end)
        bar:SetScript("OnMouseDown", function() sf.goal = nil end)
        sf:SetScript("OnSizeChanged", function(s, w)
            child:SetWidth(math.max(1, (w or s:GetWidth()) - 12))
            s:UpdateBar()
        end)
        function sf:UpdateBar()
            local h = self:GetHeight()
            local max = math.max(0, (self.contentHeight or 0) - h)
            bar:SetMinMaxValues(0, max)
            if bar:GetValue() > max then self.goal = nil; bar:SetValue(max) end
            bar:SetShown(max > 0.5)
            if max > 0 and h > 0 then
                bar:GetThumbTexture():SetHeight(math.max(30, h * h / (h + max)))
            end
        end
        function sf:SetContentHeight(h)
            self.contentHeight = h
            child:SetHeight(math.max(1, h))
            self:UpdateBar()
        end
        function sf:ScrollToTop() self:Glide(0, true); self:SetVerticalScroll(0) end
        function sf:ScrollTo(y) self:Glide(y) end
        return sf
    end

    -- list row: rounded, lights up under the mouse
    function W.Row(parent, height)
        height = height or 34
        local r = CreateFrame("Button", nil, parent)
        r:SetHeight(height)
        r.box = M.Slice(r, "RoundFill", "BACKGROUND", 0, 9)
        r.rim = M.Slice(r, "RoundEdge", "BORDER", 0, 9)
        r.icon = r:CreateTexture(nil, "ARTWORK")
        r.icon:SetSize(height - 8, height - 8)
        r.icon:SetPoint("LEFT", 6, 0)
        M.MaskAll(r, r.icon, "MaskIcon")
        -- two lines centered on the height of the row
        r.main = M.FS(r, height > 34 and 13 or 12)
        r.main:SetPoint("BOTTOMLEFT", r, "LEFT", height + 7, height > 34 and 0 or -1)
        r.main:SetPoint("RIGHT", -10, 0)
        r.sub = M.FS(r, height > 34 and 11 or 10, C.muted)
        r.sub:SetPoint("TOPLEFT", r, "LEFT", height + 7, height > 34 and -3 or -2)
        r.sub:SetPoint("RIGHT", -10, 0)
        local function Paint(v)
            local on = r.selected and 1 or 0
            r.box:Color(on == 1 and C.gold or C.white, on * 0.13 + 0.05 * v)
            r.rim:Color(C.gold, on * 0.6 + (1 - on) * 0.2 * v)
        end
        M.Hover(r, Paint)
        r:RegisterForClicks("LeftButtonUp", "RightButtonUp")
        function r:SetSelected(sel) self.selected = sel; Paint(self.dqfTween and self.dqfTween.hover or 0) end
        return r
    end

    -- item buttons: rounded icon, tile behind the wide ones
    local Create = ns.Items.Create
    function ns.Items.Create(parent, size, wide)
        local b = Create(parent, size, wide)
        M.MaskAll(b.iconBg, b.icon, "MaskIcon")
        if b.GetHighlightTexture and b:GetHighlightTexture() then b:GetHighlightTexture():SetAlpha(0) end
        if wide then
            b.tile = M.Slice(b, "RoundFill", "BACKGROUND", -7, 10)
            b.rim = M.Slice(b, "RoundEdge", "BORDER", -1, 10)
            b.iconBg:ClearAllPoints(); b.iconBg:SetPoint("LEFT", 7, 0)
        end
        local function Paint(v)
            if wide then b.tile:Color({ 0.16 + 0.1 * v, 0.125 + 0.07 * v, 0.08 + 0.03 * v }, 0.75); b.rim:Color(C.gold, 0.12 + 0.45 * v) end
        end
        Paint(0)
        b:HookScript("OnEnter", function() M.Tween(b, "hover", 1, 0.15, Paint) end)
        b:HookScript("OnLeave", function() M.Tween(b, "hover", 0, 0.2, Paint) end)
        return b
    end

    -- flow of the sheets: tiles for the items, our headings
    local TILE_H = 46
    local Flow = W.Flow
    function W.Flow(area, pad)
        local child = area.child
        local lines = W.Pool(function() return M.Fade(child, "ARTWORK", 0, "HORIZONTAL", C.gold, 0.4, C.gold, 0) end)
        local tiles = W.Pool(function() return ns.Items.Create(child, 32, true) end)
        local flow = Flow(area, pad)
        local Clear = flow.Clear
        function flow:Clear() Clear(self); lines:ReleaseAll(); tiles:ReleaseAll() end
        function flow:Heading(text)
            self:Space(10)
            local fs = self:Text(text, { font = "GameFontNormal", color = C.gold, gap = 5 })
            local ln = lines:Get()
            ln:ClearAllPoints()
            ln:SetPoint("TOPLEFT", self.pad, self.y)
            ln:SetSize(self:Width(), 1)
            self.y = self.y - 8
            return fs
        end
        function flow:Items(list, cols)
            cols = cols or math.max(1, math.floor(self:Width() / 220))
            local cw = (self:Width() + 8) / cols
            for i, e in ipairs(list) do
                local b = tiles:Get()
                b:SetSize(cw - 8, TILE_H)
                b:ClearAllPoints()
                b:SetPoint("TOPLEFT", self.pad + ((i - 1) % cols) * cw, self.y - math.floor((i - 1) / cols) * (TILE_H + 7))
                b:SetItem(e[1], e[2])
            end
            self.y = self.y - math.ceil(#list / cols) * (TILE_H + 7) - 2
        end
        return flow
    end
end)
