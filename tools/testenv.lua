-- Shared test environment: enough of the WoW client to load the addon.
--
-- Not a test itself -- runtests.py only runs tools/test_*.lua -- this is what
-- each suite calls to get a loaded addon and a chat frame that remembers what
-- was printed to it.
--
--   local env = dofile(lfs_cwd .. "/tools/testenv.lua")
--   local ns = env.Load()

local env = {}

local ROOT = lfs_cwd or "."
local ADDON = "Blackthornes_Butler"

--------------------------------------------------------------------------------
-- Widgets
--------------------------------------------------------------------------------

-- Does the game guard this frame: a secure button, or one that holds one.
local function Guarded(frame)
    if rawget(frame, "_secure") then return true end
    for _, child in ipairs(rawget(frame, "_children") or {}) do
        if Guarded(child) then return true end
    end
    return false
end

-- The game refuses to place a guarded frame against a label or a texture,
-- in a fight or out of one, and the error stops whatever was drawing.
local function RefuseRegion(frame, method, to)
    if type(to) == "table" and rawget(to, "_region") and Guarded(frame) then
        error(method .. "(): Cannot anchor protected frames to regions", 3)
    end
end

-- Any method a test does not care about answers as a no-op, so a window can
-- build its panels, labels and anchors undisturbed.
local function Stub(fields)
    local frame = fields or {}

    frame._shown = frame._shown or false
    frame._height = frame._height or 300
    -- False, not nil, until set: a missing field would answer a function.
    frame._width = frame._width or false
    frame._text = frame._text or ""

    function frame:Show() self._shown = true end
    function frame:Hide() self._shown = false end
    function frame:IsShown() return self._shown end
    function frame:SetShown(value) self._shown = value and true or false end

    function frame:SetHeight(value) self._height = value end
    function frame:GetHeight() return self._height end
    function frame:SetWidth(value) self._width = value end
    function frame:GetWidth() return self._width or 500 end
    function frame:SetSize(width, height) self._width, self._height = width, height end

    function frame:SetText(value) self._text = tostring(value or "") end
    function frame:SetTextColor(r, g, b) self._color = { r, g, b } end
    function frame:GetText() return self._text end
    -- About as wide as the game's small font: 6 pixels a character. With
    -- env.sizedFonts on, the width follows the font size instead: half the
    -- size a letter, the whole size for a Chinese character.
    function frame:SetFont(font, size, flags) self._fontSize = size end
    function frame:GetStringWidth()
        local text = self._text or ""
        local size = rawget(self, "_fontSize")
        if not (env.sizedFonts and size) then return #text * 6 end
        local width = 0
        -- One step per character: a lead byte starts one, and a lead byte
        -- of 0xE2 or more (three bytes) is counted as Chinese.
        for byte in text:gmatch("[%z\1-\127\194-\244]") do
            width = width + (byte:byte() >= 0xE2 and size or size / 2)
        end
        return width
    end

    function frame:SetScript(script, fn) self._scripts[script] = fn end
    function frame:GetScript(script) return self._scripts[script] end
    -- Runs after whatever script was there, as the game's HookScript does.
    function frame:HookScript(script, fn)
        local before = self._scripts[script]
        self._scripts[script] = function(...)
            if before then before(...) end
            return fn(...)
        end
    end

    function frame:GetPoint()
        local p = self._point
        if p and #p == 5 then return p[1], p[2], p[3], p[4], p[5] end
        return "CENTER", nil, "CENTER", 0, 40
    end
    -- Nil until a test places the frame on screen, as before layout.
    function frame:GetLeft() return self._left end
    function frame:GetTop() return self._top end
    function frame:GetFrameLevel() return rawget(self, "_frameLevel") or 1 end
    function frame:SetFrameLevel(value) self._frameLevel = value end
    function frame:GetFrameStrata() return rawget(self, "_strata") or "MEDIUM" end
    function frame:SetFrameStrata(value) self._strata = value end
    function frame:SetAttribute(key, value) self._attributes[key] = value end
    function frame:GetAttribute(key) return self._attributes[key] end

    -- Recorded so a test can check where something was anchored.
    -- Every anchor is kept by its point too, as the game holds a LEFT and
    -- a RIGHT at once.
    function frame:SetPoint(...)
        RefuseRegion(self, "SetPoint", (select(2, ...)))
        self._point = { ... }
        local anchors = rawget(self, "_anchors") or {}
        rawset(self, "_anchors", anchors)
        anchors[(...)] = { ... }
    end
    function frame:SetAllPoints(to) RefuseRegion(self, "SetAllPoints", to) end
    function frame:SetAlpha(value) self._alpha = value end
    function frame:GetAlpha() return rawget(self, "_alpha") or 1 end
    -- Children, in the order made or moved in, as the game's GetChildren
    -- gives them.
    function frame:SetParent(parent)
        local before = rawget(self, "_parent")
        if before == parent then return end
        if type(before) == "table" and rawget(before, "_children") then
            for i, child in ipairs(before._children) do
                if child == self then table.remove(before._children, i) break end
            end
        end
        self._parent = parent
        if type(parent) == "table" then
            local kids = rawget(parent, "_children") or {}
            rawset(parent, "_children", kids)
            kids[#kids + 1] = self
        end
    end
    function frame:GetParent() return rawget(self, "_parent") end
    function frame:GetChildren() return unpack(rawget(self, "_children") or {}) end
    function frame:GetCenter() return self._cx or 0, self._cy or 0 end
    function frame:GetEffectiveScale() return 1 end

    function frame:RegisterEvent(event) self._events[event] = true end
    function frame:UnregisterEvent(event) self._events[event] = nil end

    function frame:CreateTexture() return Stub({ _region = true }) end
    function frame:CreateFontString() return Stub({ _region = true }) end

    function frame:SetValue(value) self._value = value end
    function frame:GetValue() return self._value or 0 end

    frame._scripts = frame._scripts or {}
    frame._events = frame._events or {}
    frame._attributes = frame._attributes or {}

    return setmetatable(frame, { __index = function(self, key)
        local noop = function() end
        rawset(self, key, noop)
        return noop
    end })
end

env.Stub = Stub

--------------------------------------------------------------------------------
-- Client
--------------------------------------------------------------------------------

function env.InstallClient()
    -- The tooltip block hooks the game once for every copy; each suite
    -- starts with a game nobody hooked.
    _G.BlackthornesTooltipBlock = nil
    env.chat = {}

    _G.UIParent = Stub({ _height = 2160 })
    -- The arrows' shared table (one Blackthornes arrow at a time) would
    -- carry one suite's arrow into the next.
    _G.BlackthornesArrows = nil
    -- The one Settings window's sign-up list, likewise.
    _G.BlackthornesOneSettings = nil

    -- A default-sized minimap, and a cursor parked somewhere unambiguous so a
    -- simulated drag lands at a known angle.
    _G.Minimap = Stub({ _width = 140, _cx = 500, _cy = 500 })
    _G.GetCursorPosition = function() return 600, 500 end

    local function Tooltip()
        return Stub({
            _lines = {},
            SetOwner = function(self) self._lines = {} end,
            AddLine = function(self, text) self._lines[#self._lines + 1] = text end,
            AddDoubleLine = function(self, left, right) self._lines[#self._lines + 1] = left .. " | " .. right end,
            NumLines = function(self) return #self._lines end,
            ClearLines = function(self) self._lines = {} end,
        })
    end
    _G.GameTooltip = Tooltip()
    _G.ItemRefTooltip = Tooltip()

    -- Timers run straight away: a test has nothing to wait for.
    _G.C_Timer = {
        After = function(_, fn) fn() end,
        NewTicker = function(_, fn) return Stub({ _fn = fn }) end,
    }

    -- Theme asks for the default font through pcall and falls back on its
    -- own, so leaving GameFontNormal absent exercises that path.
    _G.GameFontNormal = nil
    _G.Settings = nil
    _G.InterfaceOptions_AddCategory = nil

    _G.CreateFrame = function(_, name, parent, template)
        local frame = Stub({ _secure = type(template) == "string" and template:find("Secure", 1, true) ~= nil })
        frame:SetParent(parent)
        if name then _G[name] = frame end
        return frame
    end

    _G.DEFAULT_CHAT_FRAME = {
        AddMessage = function(_, message) env.chat[#env.chat + 1] = message end,
    }

    _G.SlashCmdList = {}
    _G.UISpecialFrames = {}
    _G.geterrorhandler = function() return function(err) error(err, 0) end end

    -- Suites share one Lua state; what one suite saved must not leak into the
    -- next.
    _G.BlackthornesButlerDB = nil
    _G.BlackthornesSisterNote = nil
    _G.BlackthornesButlerCharDB = nil
    _G.UnitClass = nil
    _G.UnitLevel = nil
    _G.UnitExists = nil
    _G.UnitName = nil

    -- No bags, vendor or item calls until a suite fakes them (env.FakeBags).
    _G.C_Container = nil
    _G.C_Item = nil
    _G.C_TooltipInfo = nil
    _G.MerchantFrame = nil
    _G.InCombatLockdown = nil
    _G.GetMoney = nil
    _G.NUM_BAG_SLOTS = nil
end

--------------------------------------------------------------------------------
-- Bags
--------------------------------------------------------------------------------

--- A client with bags, items and a vendor. `items` is a list of
--- { bag, slot, id, name, count, quality, price, quest, noValue, class },
--- `price` what a vendor pays for one (nil: the item has not loaded yet).
--- Returns the fake, whose `bags[bag][slot]` the suite can change and whose
--- `used` lists the slots sold through UseContainerItem.
function env.FakeBags(items)
    local fake = { bags = {}, info = {}, used = {}, money = 0, numSlots = 16 }
    for bag = 0, 4 do fake.bags[bag] = {} end

    function fake.Put(item)
        fake.bags[item.bag][item.slot] = item
        fake.info[item.id] = item
    end
    for _, item in ipairs(items or {}) do fake.Put(item) end

    local function Link(item)
        return item.link or ("|cffffffff|Hitem:%d::::::::|h[%s]|h|r"):format(item.id, item.name)
    end

    _G.NUM_BAG_SLOTS = 4
    _G.C_Container = {
        GetContainerNumSlots = function(bag) return bag == 0 and fake.numSlots or 0 end,
        GetContainerItemInfo = function(bag, slot)
            local item = fake.bags[bag] and fake.bags[bag][slot]
            if not item then return nil end
            return {
                itemID = item.id, hyperlink = Link(item), stackCount = item.count or 1,
                quality = item.quality or 1, isLocked = item.locked or false,
                hasNoValue = item.noValue or false, isBound = item.bound or false,
                hasLoot = item.openable or false, iconFileID = 134400,
            }
        end,
        GetContainerItemQuestInfo = function(bag, slot)
            local item = fake.bags[bag] and fake.bags[bag][slot]
            if item and item.quest == "starts" then
                return { isQuestItem = false, questID = 99, isActive = false }
            elseif item and item.quest == "item" then
                return { isQuestItem = true, questID = nil, isActive = false }
            end
            return { isQuestItem = false, isActive = false }
        end,
        UseContainerItem = function(bag, slot)
            local item = fake.bags[bag][slot]
            fake.used[#fake.used + 1] = bag .. ":" .. slot
            if item and fake.canSell then
                fake.money = fake.money + (item.price or 0) * (item.count or 1)
                fake.bags[bag][slot] = nil
            end
        end,
    }
    _G.C_Item = {
        GetItemInfo = function(id)
            local item = fake.info[id]
            if not item or item.price == nil then return nil end
            return item.name, Link(item), item.quality, 1, 1, "Misc", "Misc", item.stack or 20, "", 134400, item.price,
                item.class or 15, item.subclass or 0, item.bind or 0
        end,
        GetItemInfoInstant = function(id)
            local item = fake.info[id]
            return id, "Misc", "Misc", item and item.equipLoc or "", 134400, item and item.class or 15, item and item.subclass or 0
        end,
        RequestLoadItemDataByID = function(id) fake.requested = id end,
    }
    _G.GetMoney = function() return fake.money end
    _G.time = _G.time or os.time
    _G.MerchantFrame = env.Stub()

    env.bags = fake
    return fake
end

--- Turn every module on, as PLAYER_LOGIN does.
function env.Enable(ns)
    for _, module in ipairs(ns.moduleOrder) do
        if module.OnEnable then module:OnEnable() end
    end
end

--- Send an event to the addon as the client would.
function env.Fire(event, ...)
    local handler = _G.BlackthornesButlerEventFrame:GetScript("OnEvent")
    -- The game shows and hides its vendor window with these.
    if event == "MERCHANT_SHOW" and _G.MerchantFrame then _G.MerchantFrame:Show() end
    if event == "MERCHANT_CLOSED" and _G.MerchantFrame then _G.MerchantFrame:Hide() end
    handler(_G.BlackthornesButlerEventFrame, event, ...)
end

--------------------------------------------------------------------------------
-- Loading
--------------------------------------------------------------------------------

--- The Lua files the TOC loads, in order. Read from the TOC itself, so a new
-- file is tested the moment it is listed and there is no second list here to
-- forget.
function env.TocFiles()
    local files = {}
    local handle = assert(io.open(ROOT .. "/" .. ADDON .. ".toc", "r"))
    for line in handle:lines() do
        line = line:gsub("\r$", "")
        if line ~= "" and not line:find("^#") and line:find("%.lua$") then
            files[#files + 1] = (line:gsub("\\", "/"))
        end
    end
    handle:close()
    return files
end

--- Load the addon exactly as the TOC does, and return its namespace.
--- `locale` ("deDE") loads it as a client in that language would.
function env.Load(locale)
    env.InstallClient()
    _G.GetLocale = nil
    if locale then _G.GetLocale = function() return locale end end

    local ns = {}
    for _, file in ipairs(env.TocFiles()) do
        local chunk = assert(loadfile(ROOT .. "/" .. file))
        chunk(ADDON, ns)
    end

    -- ADDON_LOADED installs saved variables; tests that skip the event loop
    -- still need ns.db to exist.
    ns.LoadSavedVariables()
    -- "One Window:" is on unless unticked; suites test Butler's own windows
    -- unless they tick it (test_onewindow.lua checks the default).
    if ns.db then ns.db.oneWindow = false end
    -- Set Up Butler shows once on a new account; suites test the rest of
    -- Butler unless they clear this (test_quicksetup.lua does).
    if ns.db then ns.db.quickSetupShown = true end
    -- A new save draws Glass (2026-12-17); suites test the house look unless
    -- they pick Glass (test_glassdefault.lua checks the default), and the
    -- one-time card about it stays shut unless a suite opens it.
    if ns.db then ns.db.windowStyle = "titanforged" end
    if ns.SharedChoices and type(ns.SharedChoices.board) == "table" then
        ns.SharedChoices.board.glassCard = true
    end

    return ns
end

--- `text` without colour codes, for checks on words that name items in
--- their rarity colour (Items:ColorName). Anything not a string as it is.
function env.Plain(text)
    if type(text) ~= "string" then return text end
    return (text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""))
end

--- The row in the Butler window's groups for an item, by name or item ID,
--- then its group. The first one when there are several.
function env.FindRow(ns, key)
    for _, group in ipairs(ns.Verdicts:Groups()) do
        for _, row in ipairs(group.rows) do
            if row.name == key or row.itemID == key then return row, group end
        end
    end
end

--- Every row for an item, by name or item ID: { row, group } pairs in order.
function env.FindRows(ns, key)
    local rows, groups = {}, {}
    for _, group in ipairs(ns.Verdicts:Groups()) do
        for _, row in ipairs(group.rows) do
            if row.name == key or row.itemID == key then rows[#rows + 1], groups[#groups + 1] = row, group end
        end
    end
    return rows, groups
end

--- Hold every C_Timer.After until the function this returns is called.
function env.HoldTimers()
    local queued = {}
    _G.C_Timer.After = function(_, fn) queued[#queued + 1] = fn end
    return function()
        while #queued > 0 do
            local now = queued
            queued = {}
            for _, fn in ipairs(now) do fn() end
        end
    end
end

--- Item tooltips' post calls, as Forever has them: the list they join.
function env.TooltipCalls()
    local calls = {}
    _G.Enum = { TooltipDataType = { Item = 0 } }
    _G.TooltipDataProcessor = {
        AddTooltipPostCall = function(kind, fn) calls[#calls + 1] = { kind = kind, fn = fn } end,
    }
    return calls
end

--- Tradeskills' Holdings: the character playing and one alt.
function env.Holdings(name, key)
    return function()
        return {
            { key = "me", short = "Me Here", realm = "R", faction = "Horde", isCurrent = true },
            { key = key or "bob", short = name, realm = "R", faction = "Horde" },
        }
    end
end

--- The game's one bag window with buttons for the first `slots` slots.
--- Returns it and its buttons.
function env.BagWindow(slots, shown)
    _G.NUM_CONTAINER_FRAMES = 0
    local buttons = {}
    for slot = 1, slots do
        buttons[slot] = env.Stub({ GetBagID = function() return 0 end, GetID = function() return slot end,
            IsVisible = function() return true end, _width = 37 })
    end
    local window = env.Stub({ _shown = shown })
    window.EnumerateValidItems = function() return ipairs(buttons) end
    _G.ContainerFrameCombinedBags = window
    return window, buttons
end

--- A map of Elwynn Forest with the player at `x`, half way down. Returns
--- where the player is, to move them.
function env.ElwynnMap(x)
    local MAPS = {
        [37] = { name = "Elwynn Forest", mapType = 3, parentMapID = 13, continent = 0,
            top = 0, left = 0, width = 3000, height = 2000 },
        [13] = { name = "Eastern Kingdoms", mapType = 2, parentMapID = 947 },
        [947] = { name = "Azeroth", mapType = 1 },
    }
    local where = { map = 37, x = x, y = 0.50 }
    _G.CreateVector2D = function(vx, vy) return { x = vx, y = vy, GetXY = function(self) return self.x, self.y end } end
    _G.C_Map = {
        GetBestMapForUnit = function() return where.map end,
        GetPlayerMapPosition = function() return _G.CreateVector2D(where.x, where.y) end,
        GetMapInfo = function(mapID)
            local map = MAPS[mapID]
            if not map then return nil end
            return { name = map.name, mapType = map.mapType, parentMapID = map.parentMapID, mapID = mapID }
        end,
        GetMapChildrenInfo = function() return {} end,
        GetWorldPosFromMapPos = function(mapID, vector)
            local map = MAPS[mapID]
            if not (map and map.width) then return nil end
            return map.continent, { GetXY = function()
                return map.top - vector.y * map.height, map.left - vector.x * map.width end }
        end,
        GetMapWorldSize = function(mapID)
            local map = MAPS[mapID]
            if map and map.width then return map.width, map.height end
        end,
    }
    return where
end

--- Blackthornes UI "loaded", "enabled" (on, loads later), "unloadable",
--- "off" or "missing". Returns a function that puts the game's own back.
function env.FakeUI(state)
    state = state or "missing"
    local names = { "C_AddOns", "IsAddOnLoaded", "GetAddOnEnableState", "UnitName", "CreateColor" }
    local saved = {}
    for _, name in ipairs(names) do saved[name] = rawget(_G, name) end
    _G.UnitName = function() return "Tester" end
    _G.CreateColor = function(r, g, b, a) return { r = r, g = g, b = b, a = a } end
    _G.IsAddOnLoaded, _G.GetAddOnEnableState = nil, nil
    local function Is(name, a, b, c) return name == "Blackthornes_UI" and (state == a or state == b or state == c) end
    _G.C_AddOns = {
        IsAddOnLoaded = function(name) return Is(name, "loaded") end,
        GetAddOnEnableState = function(name) return Is(name, "loaded", "enabled", "unloadable") and 2 or 0 end,
        IsAddOnLoadable = function(name) return Is(name, "loaded", "enabled", "off") end,
    }
    return function()
        for _, name in ipairs(names) do _G[name] = saved[name] end
    end
end

--- Everything printed to chat since the addon loaded, as one string.
function env.ChatText()
    return table.concat(env.chat, "\n")
end

--------------------------------------------------------------------------------
-- Assertions
--------------------------------------------------------------------------------

function env.NewSuite(name)
    local suite = { name = name, checks = 0 }

    function suite.check(label, ok, detail)
        suite.checks = suite.checks + 1
        if not ok then
            error(("%s: %s%s"):format(name, label,
                detail and ("  -> " .. tostring(detail)) or ""), 0)
        end
    end

    function suite.done()
        print(("  %s: %d checks passed"):format(name, suite.checks))
    end

    return suite
end

--- The one Settings window's rows on one of this addon's pages, opened
--- and read as the player sees them: a list of { label, frame } in order,
--- and by label the first row with it (row.control is its control).
function env.SettingsRows(ns, addonKey, pageKey)
    local One = ns.OneSettings
    One:Open(addonKey, pageKey)
    local Window = One.Window
    Window:ShowPage(addonKey, pageKey)
    local list, byLabel = {}, {}
    for _, row in ipairs(Window:Content(addonKey, pageKey).kit.rows) do
        list[#list + 1] = row
        if row.label and not byLabel[row.label] then byLabel[row.label] = row.frame end
    end
    return byLabel, list
end

--- One row's control on the one Settings window, by its label.
function env.SettingsControl(ns, addonKey, pageKey, label)
    local row = env.SettingsRows(ns, addonKey, pageKey)[label]
    return row and row.control
end

--- Every frame under `frame`, its children's children too, in order.
function env.Descendants(frame, into)
    into = into or {}
    if type(frame) ~= "table" or type(rawget(frame, "GetChildren") or frame.GetChildren) ~= "function" then return into end
    for _, child in ipairs({ frame:GetChildren() }) do
        into[#into + 1] = child
        env.Descendants(child, into)
    end
    return into
end

--- Click a switch the way the player does.
function env.Click(control)
    local click = control and control:GetScript("OnClick")
    if click then click(control, "LeftButton") end
end

--- A frame on one of the one Settings window's pages by the words on it
--- (a chip or a button, whose label reads `text`), or nil.
function env.SettingsFind(ns, addonKey, pageKey, text)
    env.SettingsRows(ns, addonKey, pageKey)
    local shown = ns.OneSettings.Window:Content(addonKey, pageKey)
    for _, frame in ipairs(env.Descendants(shown.kit.content)) do
        local label = rawget(frame, "label")
        if type(label) == "table" and label.GetText and label:GetText() == text then return frame end
    end
end

--- The old lists' controls, kept by the copy of SettingsUI that draws them
--- on Butler's pages (UI/SettingsOnePages.lua).
function env.ListControls(ns)
    return ns.OnePages.Copy().controls
end
return env
