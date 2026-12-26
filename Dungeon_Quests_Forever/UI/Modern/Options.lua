local _, ns = ...
local L = ns.L
local M = ns.Modern
local C, T = M.C, M.T

-- Default theme: options window and loot filter. Same settings as the Classic
-- windows (UI\Options.lua, UI\Journal\LootFilter.lua).

ns.OnModern(function()
local O, LF, W, J = ns.Options, ns.LootFilter, ns.Widgets, ns.Journal

local function Apply()
    ns.UI:ApplySettings()
    ns.Minimap:ApplySettings()
    ns.Arrow:Refresh()
    ns.EntrancePins:Refresh()
    ns.WorldMapDungeon:Refresh()
    ns.Update()
end

-- window shared by both: title, close button, drag
local function Shell(name, w, h, icon, title)
    local f = CreateFrame("Frame", name, UIParent)
    f:SetSize(w, h)
    f:SetFrameStrata("DIALOG")
    f:SetToplevel(true)
    f:SetMovable(true); f:EnableMouse(true); f:SetClampedToScreen(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", f.StopMovingOrSizing)
    M.Window(f, 14)
    tinsert(UISpecialFrames, name)
    f.icon = M.Icon(f, icon, 24, C.gold)
    f.icon:SetPoint("TOPLEFT", 18, -14)
    f.title = M.FS(f, 17, C.white)
    f.title:SetPoint("LEFT", f.icon, "RIGHT", 10, 0)
    f.title:SetText(title)
    f.close = M.IconButton(f, "close", 28, function() ns.Anim.Hide(f) end)
    f.close:SetPoint("TOPRIGHT", -12, -12)
    ns.Anim.Window(f, true)
    f:Hide()
    return f
end

----------------------------------------------------------------------
-- Options
----------------------------------------------------------------------
local WIN_W, PAD, LINE = 700, 16, 29
local COL_W = (WIN_W - 3 * PAD) / 2

local function Section(f, icon, title, x, y, w, h)
    local card = CreateFrame("Frame", nil, f)
    card:SetPoint("TOPLEFT", x, y); card:SetSize(w, h)
    M.Box(card, { r = 12, fill = { C.stone2, 0.7 }, fill2 = { C.ink, 0.7 }, edge = { C.gold, 0.2 } })
    card.icon = M.Icon(card, icon, 17, C.gold)
    card.icon:SetPoint("TOPLEFT", 14, -11)
    card.title = M.FS(card, 13, C.gold)
    card.title:SetPoint("LEFT", card.icon, "RIGHT", 7, 0)
    card.title:SetText(title)
    card.y = -38
    return card
end

-- line with a switch on the right; the whole line can be clicked
local function Row(card, label, key, tip, x, w)
    local r = CreateFrame("Button", nil, card)
    r:SetPoint("TOPLEFT", x or 6, card.y); r:SetSize(w or COL_W - 12, LINE - 2)
    r.bg = M.Slice(r, "RoundFill", "BACKGROUND", 0, 7)
    r.text = M.FS(r, 12)
    r.text:SetPoint("LEFT", 9, 0); r.text:SetPoint("RIGHT", -54, 0)
    r.text:SetText(label)
    r.switch = M.Switch(r, function() return DQF_DB[key] end, function(v) DQF_DB[key] = v; Apply() end)
    r.switch:SetPoint("RIGHT", -8, 0)
    M.Hover(r, function(v) r.bg:Color(C.gold, 0.08 * v) end)
    if tip then
        r.tipFill, r.tipAnchor = true, "ANCHOR_RIGHT"
        r.tip = function(t) t:AddLine(label, 1, 1, 1); t:AddLine(tip, 1, 0.82, 0, true) end
    end
    r:SetScript("OnClick", function() r.switch:Click() end)
    if not x then card.y = card.y - LINE end
    return r
end

local function SliderRow(card, label, key, min, max, step, apply)
    local t = M.FS(card, 12)
    t:SetPoint("TOPLEFT", 15, card.y); t:SetText(label)
    local s = M.Slider(card, COL_W - 30 - 50, min, max, step, function() return DQF_DB[key] end, function(v)
        DQF_DB[key] = v
        if apply then apply(v) else ns.UI:ApplySettings() end
    end, function(v) return ("%d%%"):format(v * 100 + 0.5) end)
    s:SetPoint("TOPLEFT", 15, card.y - 16)
    card.y = card.y - 43
end

local function DropRow(card, icon, label, items, text, tip)
    local t = M.FS(card, 12)
    t:SetPoint("TOPLEFT", 15, card.y - 6); t:SetText(label)
    local b = M.Dropdown(card, 160, 26, icon, items, tip)
    b:SetPoint("TOPRIGHT", -12, card.y)
    b:SetLabel(text)
    b.tipAnchor = "ANCHOR_RIGHT"
    card.y = card.y - 33
end

function O:Build()
    local f = Shell("DQF_OptionsFrame", WIN_W, 600, "options", L("Options", "Options"))
    f:SetPoint("CENTER")
    f.version = M.FS(f, 11, C.muted)
    f.version:SetPoint("BOTTOMLEFT", f.title, "BOTTOMRIGHT", 9, 1)
    f.version:SetText("Dungeon Quests Forever v" .. ns.VERSION)

    local x1, x2, top = PAD, PAD * 2 + COL_W, -54
    local function H(n) return 38 + n * LINE + 8 end

    local disp = Section(f, "eye", L("Affichage", "Display"), x1, top, COL_W, H(6))
    Row(disp, L("Verrouiller les fenêtres", "Lock frames"), "locked",
        L("Empêche de déplacer et redimensionner les fenêtres.", "Prevents moving and resizing the frames."))
    Row(disp, L("Flèche de guidage", "Guide arrow"), "arrowShown",
        L("Flèche qui pointe vers le prochain objectif.", "Arrow pointing to the next objective."))
    Row(disp, L("Bouton de la minimap", "Minimap button"), "minimapShown")
    Row(disp, L("Cadre des cibles", "Targets frame"), "targetsShown",
        L("Boutons pour cibler les PNJ et monstres de l'étape.", "Buttons to target the NPCs and mobs of the step."))
    Row(disp, L("Masquer les étapes terminées", "Hide completed steps"), "hideDone")
    Row(disp, L("Suivre l'étape en cours", "Follow current step"), "autoFollow",
        L("La liste défile toute seule jusqu'à l'étape en cours.", "The list scrolls to the current step automatically."))

    local lookH = 38 + 3 * 43 + 2 * 33 + 6
    local look = Section(f, "palette", L("Apparence", "Appearance"), x2, top, COL_W, lookH)
    DropRow(look, "palette", L("Thème", "Theme"), ns.UIThemeItems, ns.UIThemeName("default"),
        function() return L("Thème de l'addon (recharge l'interface)", "Addon theme (reloads the UI)") end)
    local lang = L("Auto (jeu)", "Auto (game)")
    for _, l in ipairs(ns.LANGS) do if l[1] == DQF_DB.lang then lang = l[3] end end
    DropRow(look, "world", L("Langue", "Language"), J.LangItems, lang, function()
        return L("Changer la langue recharge l'interface.\nLes textes des guides non traduits restent en anglais.\n"
            .. "Le coréen et le chinois ne s'affichent que sur un client dans ces langues.",
          "Changing the language reloads the UI.\nGuide texts not translated yet stay in English.\n"
            .. "Korean and Chinese only display on a client in those languages.")
    end)
    look.y = look.y - 2
    SliderRow(look, L("Taille", "Scale"), "scale", 0.6, 1.6, 0.05)
    SliderRow(look, L("Opacité", "Opacity"), "alpha", 0.3, 1, 0.05)
    SliderRow(look, L("Taille de la flèche", "Arrow size"), "arrowScale", 0.5, 3, 0.05, function(v) ns.Arrow:SetScale(v) end)

    local yMap = top - math.max(H(6), lookH) - 12
    local map = Section(f, "map", L("Carte", "Map"), x1, yMap, COL_W, H(4))
    Row(map, L("Points sur la carte du monde", "World map pins"), "mapPins",
        L("Affiche l'étape en cours sur la carte.", "Shows the current step on the map."))
    Row(map, L("Points sur la minimap", "Minimap pins"), "minimapPins")
    Row(map, L("Toujours afficher les entrées", "Always show entrances"), "entrancePins",
        L("Affiche toutes les entrées de donjon sur la carte du monde.", "Shows every dungeon entrance on the world map."))
    Row(map, L("Boss sur la carte du donjon (M)", "Bosses on the dungeon map (M)"), "dungeonWorldMap",
        L("Dans un donjon, la carte du monde montre les boss (positions apprises en jouant) et un bouton vers Dungeon Home.",
          "Inside a dungeon, the world map shows the bosses (positions learned while playing) and a button to Dungeon Home."))

    local shift = "\n" .. L("(Maj enfoncée : désactivé)", "(hold Shift to disable)")
    local auto = Section(f, "auto", L("Automatisation", "Automation"), x2, yMap, COL_W, H(4))
    Row(auto, L("Accepter/rendre les quêtes", "Quest auto accept/turn in"), "autoQuest",
        L("Accepte et rend automatiquement les quêtes des guides de donjon.", "Automatically accepts and turns in dungeon guide quests.") .. shift)
    Row(auto, L("Choix de récompense auto", "Quest auto rewards"), "autoRewards",
        L("Choisit la récompense qui se revend le plus cher.", "Picks the reward with the highest vendor price.") .. shift)
    Row(auto, L("Vol automatique", "Flight path automation"), "autoFlight",
        L("Prend le vol vers le point le plus proche du prochain objectif.", "Flies to the flight point closest to the next objective.") .. shift)
    Row(auto, L("Passer les dialogues", "Skip gossip"), "skipGossip",
        L("Choisit l'option quand un PNJ n'en propose qu'une.", "Selects the option when an NPC offers only one.") .. shift)

    local yOther = yMap - H(4) - 12
    local other = Section(f, "gear", L("Divers", "Other"), x1, yOther, WIN_W - 2 * PAD, H(1))
    Row(other, L("Itinéraire automatique", "Automatic route"), "autoRoute",
        L("Itinéraire vers l'entrée même sans trajet préparé : maître de vol le plus proche, puis l'entrée.",
          "Route to the entrance even without a prepared one: closest flight master, then the entrance."), 6, COL_W - 12)
    Row(other, L("Alerte de nouvelle version", "New version alert"), "versionCheck",
        L("Prévient dans le chat quand un membre du groupe ou de la guilde a une version plus récente.",
          "Tells you in the chat when a group or guild member has a newer version."), COL_W + PAD + 6, COL_W - 12)

    f:SetHeight(-yOther + H(1) + 58)
    local reset = M.Button(f, L("Réinitialiser la progression", "Reset progress"), 210, 28, function() ns.Confirm("DQF_RESET") end, nil, nil, "refresh")
    reset:FitText(30); reset:SetPoint("BOTTOMLEFT", PAD, 15)
    local pos = M.Button(f, L("Replacer les fenêtres", "Reset positions"), 170, 28, function() SlashCmdList.DQF("reset") end)
    pos:FitText(30); pos:SetPoint("BOTTOMRIGHT", -PAD, 15)
    self.frame = f
end

function O:ApplyAccent() end

----------------------------------------------------------------------
-- Loot filter
----------------------------------------------------------------------
local function S() return DQF_DB.lootFilter end

local function FilterRow(f, y, label, get, set)
    local r = CreateFrame("Button", nil, f)
    r:SetPoint("TOPLEFT", 10, y); r:SetPoint("TOPRIGHT", -10, y); r:SetHeight(27)
    r.bg = M.Slice(r, "RoundFill", "BACKGROUND", 0, 7)
    r.text = M.FS(r, 12)
    r.text:SetPoint("LEFT", 9, 0); r.text:SetPoint("RIGHT", -54, 0)
    r.switch = M.Switch(r, get, function(v) set(v); LF:Changed() end)
    r.switch:SetPoint("RIGHT", -8, 0)
    M.Hover(r, function(v) r.bg:Color(C.gold, 0.08 * v) end)
    r:SetScript("OnClick", function() r.switch:Click() end)
    function r:Sync() self.text:SetText(label()); self.switch:Sync() end
    LF.checks[#LF.checks + 1] = r
    return r
end

-- stat: a pill that lights up when it is wanted
local function StatPill(f, st)
    local b = CreateFrame("Button", nil, f)
    b:SetHeight(24)
    b.bg = M.Pill(b, 24, "BACKGROUND")
    b.rim = M.Pill(b, 24, "BORDER", 0, "PillEdge")
    b.text = M.FS(b, 11)
    b.text:SetPoint("LEFT", 8, 0); b.text:SetPoint("RIGHT", -8, 0); b.text:SetJustifyH("CENTER")
    b.on = 0
    local function Paint()
        local v, on = b.dqfTween and b.dqfTween.hover or 0, b.on
        b.bg:Color({ 0.12 + 0.88 * on, 0.095 + 0.68 * on, 0.06 + 0.10 * on }, 0.9)
        b.rim:Color(C.gold, 0.2 + 0.5 * math.max(v, on))
        b.text:SetTextColor(C.text[1] * (1 - on) + 0.12 * on, C.text[2] * (1 - on) + 0.07 * on, C.text[3] * (1 - on) + 0.01 * on)
        b.text:SetShadowColor(0, 0, 0, 0.8 * (1 - on))
    end
    M.Hover(b, Paint)
    b:SetScript("OnClick", function()
        local s = S()
        s.stats = s.stats or {}
        s.stats[st[1]] = not s.stats[st[1]] or nil
        PlaySound(s.stats[st[1]] and 856 or 857)
        b:Sync()
        LF:Changed()
    end)
    function b:Sync()
        self.text:SetText(LF.StatLabel(st))
        M.Tween(self, "on", S().stats and S().stats[st[1]] and 1 or 0, 0.18, function(v) b.on = v; Paint() end)
    end
    LF.checks[#LF.checks + 1] = b
    return b
end

function LF:Build()
    local width = 370
    local f = Shell("DQF_LootFilter", width, 460, "filter", L("Filtre de butin", "Loot filter"))
    self.top, self.checks = { title = f.title }, {}
    local y = -52
    FilterRow(f, y, function() return M.Paint(L("Activer le filtre", "Enable the filter"), C.gold) end,
        function() return S().enabled end, function(v) S().enabled = v end)
    FilterRow(f, y - 29, function() return L("Afficher les recettes / patrons", "Show recipes / patterns") end,
        function() return S().recipes end, function(v) S().recipes = v end)
    FilterRow(f, y - 58, function() return L("Seulement ce que ma classe peut utiliser", "Only loot my class can use") end,
        function() return S().classOnly end, function(v) S().classOnly = v end)
    y = y - 58 - 29

    self.levelLabel = M.FS(f, 12)
    self.levelLabel:SetPoint("TOPLEFT", 19, y - 7)
    local box = CreateFrame("EditBox", nil, f)
    box:SetSize(46, 24)
    box:SetPoint("TOPRIGHT", -16, y - 2)
    box.bg = M.Pill(box, 24, "BACKGROUND")
    box.bg:Color(C.ink, 0.9)
    box.rim = M.Pill(box, 24, "BORDER", 0, "PillEdge")
    M.Hover(box, function(v) box.rim:Color(C.gold, 0.3 + 0.5 * v) end)
    box:SetFontObject("GameFontHighlightSmall")
    box:SetJustifyH("CENTER")
    box:SetAutoFocus(false); box:SetNumeric(true); box:SetMaxLetters(2)
    box:SetScript("OnEnterPressed", function(b) b:ClearFocus() end)
    box:SetScript("OnEscapePressed", function(b) b:ClearFocus() end)
    box:SetScript("OnTextChanged", function(b, user)
        if not user then return end
        local v = tonumber(b:GetText())
        S().minLevel = (v and v > 0) and v or nil
        LF:Changed()
    end)
    self.levelBox = box
    y = y - 40

    self.statsTitle = W.Heading(f, "")
    self.statsTitle:SetPoint("TOPLEFT", 19, y)
    self.statsTitle.line:SetWidth(width - 38)
    y = y - 28
    local cols, pw = 3, (width - 32 - 12) / 3
    for i, st in ipairs(LF.STATS) do
        local b = StatPill(f, st)
        b:SetWidth(pw)
        b:SetPoint("TOPLEFT", 16 + ((i - 1) % cols) * (pw + 6), y - math.floor((i - 1) / cols) * 30)
    end
    y = y - math.ceil(#LF.STATS / cols) * 30 - 2
    FilterRow(f, y, function() return L("Toutes les stats cochées (sinon : au moins une)", "All ticked stats (otherwise: at least one)") end,
        function() return S().matchAll end, function(v) S().matchAll = v end)

    self.clearBtn = M.Button(f, "", 110, 28, function()
        local t = S()
        t.classOnly, t.minLevel, t.stats, t.matchAll = false, nil, {}, false
        LF:Sync(); LF:Changed()
    end)
    self.clearBtn:SetPoint("BOTTOMLEFT", 16, 15)
    self.showBtn = M.Button(f, "", 170, 28, function()
        S().enabled = true
        LF:Sync(); LF:Changed()
        J:ShowResults("loot")
    end, nil, "primary")
    self.showBtn:SetPoint("BOTTOMRIGHT", -16, 15)
    f:SetHeight(-y + 29 + 56)
    f:SetScript("OnShow", function() LF:Sync() end)
    ns.Anim.Window(f, true)
    self.frame = f
end
end)

-- last file of the theme: every file is there, the theme can be used
-- (see ns.MODERN in Core\Core.lua)
ns.ModernReady = true
