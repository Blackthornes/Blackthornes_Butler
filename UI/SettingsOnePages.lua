-- Blackthornes Butler: its own pages in the one Settings window
-- (UI/OneSettings.lua, step 4 of the build the owner said yes to,
-- 2026-12-04). Words from the Butler word table. Every row writes the saved
-- key the old Settings page writes; no key was renamed. The old pages stay
-- until step 5. UI/Settings.lua joins with these pages.
--
-- The lists (Characters That Get Them, Keep in Your Bags, Keep Across
-- Characters, Mail Rules) and the pickers are the old page's own, drawn by
-- a copy of SettingsUI that keeps its controls apart (`OnePages.copy`), so
-- the old Sync functions draw them here too. A list that grows moves the
-- rows under it down (`Flex`).

local _, ns = ...
local L = ns.L or setmetatable({ Format = string.format }, { __index = function(_, key) return key end })

local Theme = ns.Theme
local Widgets = ns.Widgets

local OnePages = {}
ns.OnePages = OnePages

OnePages.PAGES = {
    { key = "errands", text = L["Errands"] },
    { key = "keep", text = L["Keep"] },
    { key = "order", text = L["Order"] },
    { key = "bankalt", text = L["Bank Alt"] },
    { key = "gold", text = L["Gold"] },
    { key = "panels", text = L["Panels"] },
}

local Page = {}
OnePages.Page = Page

-- The old lists draw their rows this wide (UI/Settings.lua's column).
local LIST_WIDTH = 330

local function db() return ns.db end
local function OnKey(key) return function() return db()[key] ~= false end end
local function OffKey(key) return function() return db()[key] == true end end

local function Size(frame, fallback)
    local ok, width = pcall(frame.GetWidth, frame)
    return ok and tonumber(width) or fallback
end

local function Hover(control, text)
    if ns.SettingsUI and ns.SettingsUI.Hover then ns.SettingsUI.Hover(control, text) end
end

-- A stand-in for a label the old Sync writes and this page doesn't show.
local QUIET = { SetText = function() end, SetShown = function() end, Show = function() end, Hide = function() end }

--------------------------------------------------------------------------------
-- Rows that grow: the frames under a list move down as it grows
--------------------------------------------------------------------------------

--- The window, as the copy of OneSettings.lua that draws it keeps it. That
--- copy is often another addon's, so never ask this one's own Window.
local function DrawnWindow()
    local OneSettings = ns.OneSettings
    if not OneSettings then return nil end
    local drawer = OneSettings.Drawer and OneSettings.Drawer()
    local api = drawer and drawer.api or OneSettings
    return type(api) == "table" and rawget(api, "Window") or nil
end

--- The scroll follows a page that grew or shrank while it shows, and
--- stays where it was.
local function FitScroll(kit)
    local Window = DrawnWindow()
    local scroll = Window and Window.scroll
    if not (scroll and Window.shown and Window.shown.kit == kit) then return end
    local offset = scroll.offset
    pcall(scroll.SetHeight, scroll, kit.y)
    if offset then pcall(scroll.To, scroll, offset) end
end

local flexes = {}

local function Flex(kit)
    local flex = { kit = kit, holders = {} }
    flexes[#flexes + 1] = flex

    --- Put `frame` at the next spot, `height` tall to start with.
    function flex:Hold(frame, height, x)
        frame:SetParent(kit.content)
        frame:ClearAllPoints()
        frame:SetPoint("TOPLEFT", kit.content, "TOPLEFT", x or 0, -kit.y)
        local hold = { frame = frame, top = kit.y, base = height, now = height }
        self.holders[#self.holders + 1] = hold
        kit.y = kit.y + height
        return frame
    end

    --- The page is built: note where everything sits.
    function flex:Done()
        self.endY = kit.y
        self.frames = {}
        local held = {}
        for _, hold in ipairs(self.holders) do held[hold.frame] = hold end
        local children = { kit.content:GetChildren() }
        for _, child in ipairs(children) do
            local ok, point, relative, _, x, y = pcall(child.GetPoint, child, 1)
            if ok and point == "TOPLEFT" and relative == kit.content then
                -- The game hands back offsets a hair off what was set
                -- (Discord, 2026-12-06: a list then counted its own growth
                -- and sat under a gap, over the rows below it). A list
                -- keeps the spot it was held at; the rest are whole pixels.
                local hold = held[child]
                local top = hold and hold.top or math.floor(-(y or 0) + 0.5)
                self.frames[#self.frames + 1] = { frame = child, x = x or 0, y = top }
            end
        end
        for _, row in ipairs(kit.rows) do row.baseTop = row.baseTop or row.top end
        self:Measure()
    end

    local function Below(y)
        local delta = 0
        for _, hold in ipairs(flex.holders) do
            if hold.top < y - 0.5 then delta = delta + (hold.now - hold.base) end
        end
        return delta
    end

    --- Read each list's height again; move what is under one that changed.
    function flex:Measure()
        if not self.frames then return end
        local moved = false
        for _, hold in ipairs(self.holders) do
            local height = tonumber(rawget(hold.frame, "fixedHeight")) or Size(hold.frame, hold.base)
            if height ~= hold.now then
                hold.now = height
                moved = true
            end
        end
        if not moved and self.laid then return end
        self.laid = true
        for _, each in ipairs(self.frames) do
            each.frame:ClearAllPoints()
            each.frame:SetPoint("TOPLEFT", kit.content, "TOPLEFT", each.x, -(each.y + Below(each.y)))
        end
        for _, row in ipairs(kit.rows) do
            if row.baseTop then row.top = row.baseTop + Below(row.baseTop) end
        end
        kit.y = self.endY + Below(self.endY + 1)
        kit.content:SetHeight(math.max(1, kit.y))
        FitScroll(kit)
    end

    return flex
end

--------------------------------------------------------------------------------
-- The copy of SettingsUI that draws the old lists here
--------------------------------------------------------------------------------

local SYNCS = { "SyncUpgradeList", "SyncKeepHere", "SyncKeepAcross", "SyncAltsOut", "SyncMailRules",
    "SyncBankAlt", "SyncLists", "SyncGoldFor" }

--- The copy, made once. A Sync asked of SettingsUI by name (a list's own
--- clicks, /bbutler commands) draws this copy too.
function OnePages.Copy()
    if OnePages.copy then return OnePages.copy end
    local SettingsUI = ns.SettingsUI
    local copy = setmetatable({
        controls = { bankAltKinds = {}, bankAltKindTo = {}, bankAltKindTyped = {} },
        pages = { fitted = true, Fit = function() for _, flex in ipairs(flexes) do flex:Measure() end end },
        -- The old Sync functions skip a hidden window; this one is the
        -- one Settings window.
        frame = { IsShown = function()
            local Window = DrawnWindow()
            return Window ~= nil and Window.frame ~= nil and Window.frame:IsShown() ~= false
        end },
    }, { __index = SettingsUI })
    OnePages.copy = copy
    for _, name in ipairs(SYNCS) do
        local original = SettingsUI[name]
        if type(original) == "function" then
            SettingsUI[name] = function(self, ...)
                original(self, ...)
                if self == SettingsUI and OnePages.copy then pcall(original, OnePages.copy, ...) end
            end
        end
    end
    local Restock = ns.RestockList
    if Restock and type(Restock.Sync) == "function" then
        local original = Restock.Sync
        Restock.Sync = function(self, ...)
            original(self, ...)
            if self == Restock and OnePages.restock then pcall(original, OnePages.restock, ...) end
        end
    end
    return copy
end

--- A frame for an old list, `height` tall to start with.
local function ListFrame(kit, flex, height, width)
    local list = CreateFrame("Frame", nil, kit.content)
    list:SetWidth(width or LIST_WIDTH)
    list:SetHeight(height)
    list.fixedHeight = height
    list.rows = {}
    flex:Hold(list, height, 0)
    return list
end

--- A row with the old page's character picker at its right end.
local function PickerRow(kit, label, hover, onChange)
    local row = kit:Row(label, hover)
    local picker = ns.SettingsUI.CharacterPicker(row, 0, onChange)
    picker:ClearAllPoints()
    picker:SetPoint("RIGHT", row, "RIGHT", -26, 0)
    row.label:SetPoint("RIGHT", row, "RIGHT", -(26 + 180 + 10), 0)
    row.label:SetWordWrap(true)
    row.control = picker
    return row, picker
end

--- A row of toggle chips at its right end, each with its own hover.
local function Chips(kit, label, chips)
    local row = kit:Row(label, nil)
    local holder = CreateFrame("Frame", nil, row)
    holder:SetHeight(22)
    local made = {}
    for index, spec in ipairs(chips) do
        made[index] = Widgets.CreateToggleChip(holder, spec.text, function(checked) spec.set(checked and true or false) end,
            false)
        if spec.hover then Hover(made[index], spec.hover) end
    end
    local width = Widgets.PlaceChips(holder, made, 0, 0, 6)
    holder:SetWidth(tonumber(width) or (#made * 80))
    kit:Place(row, holder)
    kit:OnSync(function()
        for index, chip in ipairs(made) do chip:SetChecked(chips[index].get() and true or false) end
    end)
    return row, made
end

--- A money row (gold, silver, copper boxes).
local function Money(kit, label, hover, get, set)
    local row = kit:Row(label, hover)
    local box = Widgets.CreateMoneyBox(row, function(copper) set(copper) end)
    kit:Place(row, box)
    kit:OnSync(function() box:SetValue(get() or 0) end)
    return row, box
end

--- A number box with words after it.
local function Number(kit, label, hover, unit, onSave)
    local row = kit:Row(label, hover)
    local holder = CreateFrame("Frame", nil, row)
    holder:SetHeight(24)
    local box = Widgets.CreateSearchBox(holder, "0", nil, function() onSave() end, { plain = true })
    box:SetSize(60, 24)
    box:SetPoint("LEFT", holder, "LEFT", 0, 0)
    box.editBox:SetMaxLetters(4)
    if box.editBox.SetNumeric then box.editBox:SetNumeric(true) end
    box.editBox:HookScript("OnEditFocusLost", function() onSave() end)
    local width = 60
    if unit then
        local words = Theme.CreateLabel(holder, "small", "muted")
        words:SetPoint("LEFT", box, "RIGHT", 6, 0)
        words:SetText(unit)
        local ok, w = pcall(Theme.TextWidth, "small", unit)
        width = width + 6 + math.ceil(ok and tonumber(w) or 120)
    end
    holder:SetWidth(width)
    kit:Place(row, holder)
    return row, box
end

--- A button on a section's heading line, at its right end.
local function HeadingButton(section, text, onClick, anchor, primary)
    local button = Widgets.CreateButton(section, text, onClick, {
        height = 18, primary = primary,
        width = math.max(80, (function()
            local ok, w = pcall(Theme.TextWidth, "small", text)
            return math.ceil(ok and tonumber(w) or 60) + 24
        end)()),
    })
    if anchor then
        button:SetPoint("RIGHT", anchor, "LEFT", -6, 0)
    else
        button:SetPoint("BOTTOMRIGHT", section, "BOTTOMRIGHT", -26, 6)
    end
    return button
end

--------------------------------------------------------------------------------
-- Errands
--------------------------------------------------------------------------------

function Page.errands(kit)
    local Verdicts = ns.Verdicts
    kit:Section(L["Open Butler"])
    Chips(kit, L["Open Butler At:"], {
        { text = L["Vendors"], hover = L["Opens Butler at every vendor. Nothing sells until you click Sell."],
            get = OnKey("openAtVendor"), set = function(on) db().openAtVendor = on end },
        { text = L["Mailboxes"],
            hover = L["Opens Butler at every mailbox. Fill Mail fills in the mail and you press Send. Needs Blackthornes Tradeskills."],
            get = OnKey("openAtMailbox"), set = function(on) db().openAtMailbox = on end },
        { text = L["The Bank"], hover = L["Opens Butler at the bank when there's something to move."],
            get = OnKey("openAtBank"), set = function(on) db().openAtBank = on end },
    })
    kit:Switch(L["Butler Bar:"], L["In place of the Butler window. Click Open for the window."], OffKey("placeBar"),
        function(on) if ns.PlaceBar then ns.PlaceBar:SetOn(on) else db().placeBar = on end end)

    kit:Section(L["At a Vendor"])
    kit:Switch(L["Buy More:"], L["Shift-click an item at a vendor, then type how many."],
        function() return ns.BuyMany:IsOn() end, function(on) ns.BuyMany:SetOn(on) end)
    local margins = {}
    for _, percent in ipairs(Verdicts.AUCTION_MARGINS) do margins[#margins + 1] = { text = percent .. "%", value = percent } end
    kit:Pick(L["Auction Only Above:"], L["Below this, sell to the vendor."], margins,
        function() return Verdicts:AuctionMargin() end, function(percent) Verdicts:SetAuctionMargin(percent) end,
        { maxWidth = 1 })

    kit:Section(L["Mail and Bank"])
    kit:Switch(L["Fill the Next Mail:"], L["After you send one."], OnKey("fillNext"), function(on) db().fillNext = on end)
    kit:Switch(L["Name Picker:"], L["A Pick button by the mail's To box."],
        function() return ns.MailPicker:Enabled() end, function(on) ns.MailPicker:SetEnabled(on) end)
    kit:Switch(L["Mail Recipes to Alts:"], L["To the one with that profession who doesn't know it."],
        function() return Verdicts:AltRecipesOn() end, function(on) Verdicts:SetAltRecipes(on) end)
    kit:Switch(L["Jobs at Login:"], L["When this character has crafting or mail to do."], OnKey("jobsAtLogin"),
        function(on) db().jobsAtLogin = on end)
    kit:Switch(L["Quest Items:"], L["Keeps what your quests need."], function() return ns.Quests:IsOn() end,
        function(on) ns.Quests:SetOn(on) end)
    kit:Switch(L["Buy Quest Items:"], L["At the auction house, with a Buy button."], OffKey("questBuy"),
        function(on) ns.QuestBuy:SetOn(on) end)

    kit:Section(L["Mailbox"])
    kit:Switch(L["Mail Running Out:"], L["Tells you when mail on any of your characters is about to run out."],
        OffKey("mailRunsOut"), function(on) ns.MailRunsOut:SetOn(on) end)
    kit:Switch(L["Mail Contents:"], L["Shows what's in a mail when you point at it in the inbox."],
        function() return ns.MailContents:Enabled() end, function(on) ns.MailContents:SetEnabled(on) end)

    kit:Section(L["Disenchanting"])
    -- Disenchant Greens Here and Always Disenchant as one choice; a choice
    -- writes only the keys that change.
    kit:Pick(L["Greens on Your Disenchanter:"], nil, {
        { text = L["Off"], value = "off" }, { text = L["When It Pays"], value = "pays" },
        { text = L["Always"], value = "always" },
    }, function()
        if Verdicts:AlwaysDisenchantOn() then return "always" end
        return Verdicts:DisenchantGreensOn() and "pays" or "off"
    end, function(value)
        local greens, always = value ~= "off", value == "always"
        if Verdicts:DisenchantGreensOn() ~= greens then Verdicts:SetDisenchantGreens(greens) end
        if Verdicts:AlwaysDisenchantOn() ~= always then Verdicts:SetAlwaysDisenchant(always) end
    end, { maxWidth = 320 })

    kit:Section(L["Junk and Crafting"])
    Money(kit, L["Sell Below:"], L["0 turns it off."], function() return Verdicts:SellBelow() end,
        function(copper) Verdicts:SetSellBelow(copper) end)
    local drops = kit:Switch(L["Sell Common Gear Drops:"], nil,
        function() return Verdicts:CommonDropsOn() end, function(on) Verdicts:SetCommonDrops(on) end)
    -- Dimmed without Equipment, which says what is an upgrade: it does
    -- nothing then.
    kit:OnSync(function()
        local can = Verdicts.CanJudgeDrops()
        drops:SetAlpha(can and 1 or 0.4)
        drops.hover = can and L["White gear you loot goes under Sell unless it's an upgrade, in an equipment set or worth at least 1 gold more at auction."]
            or L["Needs Blackthornes Equipment."]
    end)
    kit:Switch(L["Craft When It Pays More:"], L["Needs Blackthornes Tradeskills."],
        function() return Verdicts:CraftPaysOn() end, function(on) Verdicts:SetCraftPays(on) end)
end

--------------------------------------------------------------------------------
-- Keep
--------------------------------------------------------------------------------

function Page.keep(kit)
    local Verdicts, SettingsUI = ns.Verdicts, ns.SettingsUI
    local copy = OnePages.Copy()
    local controls = copy.controls
    local flex = Flex(kit)

    kit:Section(L["Your Lists"])
    kit:Switch(L["Learn From My Picks:"], L["Your right-click picks always win."], OnKey("learn"), function(on)
        db().learn = on
        Verdicts:Changed(true)
    end)
    kit:Switch(L["Keep What I Buy Back:"], L["Items you buy back after Butler sells them are kept from then on."],
        OffKey("learnBuybacks"), function(on) db().learnBuybacks = on end)
    if ns.Kinds then
        local options = {
            { text = L["As Butler Says"], value = "butler" }, { text = L["Keep"], value = "keep" },
            { text = L["Sell"], value = "sell" }, { text = L["Bank"], value = "bank" },
        }
        for _, kind in ipairs(ns.Kinds.LIST) do
            kit:Pick(ns.Kinds.ROW_LABELS[kind], L["One choice for every item of this kind. A mark on one item still wins."],
                options, function() return ns.Kinds:Rule(kind) or "butler" end,
                function(value) ns.Kinds:SetRule(kind, value ~= "butler" and value or nil) end, { maxWidth = 1 })
        end
    end

    kit:Section(L["Leveling Professions"])
    kit:Switch(L["Keep Level-Up Materials:"], L["For crafts that still give skill points. Needs Blackthornes Tradeskills."],
        function() return Verdicts:KeepLevelUpOn() end, function(on) Verdicts:SetKeepLevelUp(on) end)
    kit:Switch(L["Send Level-Up Materials to Alts:"], L["What their orange and yellow crafts need, up to 300."],
        function() return Verdicts:AltLevelUpOn() end, function(on) Verdicts:SetAltLevelUp(on) end)
    kit:Row(L["Characters That Get Them:"], L["Turn one off to leave them out."])
    controls.altsList = ListFrame(kit, flex, 2)
    kit:Space(6)

    kit:Section(L["Upgrades for Your Characters"])
    kit:Switch(L["Mail Upgrades to Alts:"], L["Needs Blackthornes Equipment."],
        function() return Verdicts:AltUpgradesOn() end, function(on)
            Verdicts:SetAltUpgrades(on)
            kit:Sync()
        end)
    local within, reach = kit:Pick(L["Mail Upgrades Within:"],
        L["Gear stays in your bags until your alt is this close to the level it needs."], {
            { text = L["5 Levels"], value = 5 }, { text = L["10 Levels"], value = 10 },
            { text = L["20 Levels"], value = 20 }, { text = L["Any Level"], value = "any" },
        }, function() return Verdicts:AltUpgradeReach() end,
        function(reach) Verdicts:SetAltUpgradeReach(reach) end, { maxWidth = 420 })
    -- Greyed while nothing is mailed: it changes nothing then.
    controls.upgradeReach = reach
    kit:OnSync(function()
        local on = Verdicts:AltUpgradesOn()
        -- Glass fades the whole row, its gold pick with it. On the solid
        -- gold of the other looks faded words can't be read, so there the
        -- choices draw their own greyed look.
        local fade = ns.GlassLook and ns.GlassLook.On() or false
        within:SetAlpha((on or not fade) and 1 or 0.4)
        within.label:SetAlpha((on or fade) and 1 or 0.5)
        reach:SetAlpha((on or fade) and 1 or 0.8)
        reach:SetEnabled(on or fade)
        for _, choice in ipairs(reach.segments or {}) do choice:EnableMouse(on) end
    end)
    kit:Row(L["Characters That Get Them:"], L["Turn one off to leave them out."])
    controls.upgradeList = ListFrame(kit, flex, 22)
    kit:Space(6)

    -- What this character always carries: the old list, drawn by a copy of
    -- RestockList.
    local restockHead = kit:Section(L["Keep in Your Bags"])
    local restockList = ListFrame(kit, flex, 60)
    if ns.RestockList then
        local restock = setmetatable({ settings = copy }, { __index = ns.RestockList })
        OnePages.restock = restock
        restock:Build(restockHead, restockList, LIST_WIDTH)
    end
    kit:Space(6)

    kit:Section(L["Keep on Each Character"])
    local _, who = PickerRow(kit, L["Character:"],
        L["Right-click an item in the Butler window to keep some on the character you're on."], function()
            controls.keepWhat.index = 1
            copy:SyncKeepHere()
        end)
    controls.keepWho = who
    local _, what = PickerRow(kit, L["Item:"], nil, function() copy:SyncKeepHere() end)
    controls.keepWhat = what
    local function Picked()
        local state = copy.keepState
        return state.guids[controls.keepWho.index], state.items[controls.keepWhat.index]
    end
    local countRow = kit:Row(L["Keep:"], L["0 takes it off the list. Keep All keeps every one."])
    local holder = CreateFrame("Frame", nil, countRow)
    holder:SetHeight(24)
    local function SaveCount()
        local whom, item = Picked()
        if not (whom and item) then return end
        local text = controls.keepCount.editBox:GetText()
        if (text == nil or text == "") and ns.KeepHere.IsAll(item.count) then return end
        local count = tonumber(text) or 0
        if count == item.count then return end
        ns.KeepHere:Set(item.itemID, count, whom)
        copy:SyncKeepHere()
    end
    controls.keepCount = Widgets.CreateSearchBox(holder, "0", nil, SaveCount, { plain = true })
    controls.keepCount:SetSize(60, 24)
    controls.keepCount:SetPoint("LEFT", holder, "LEFT", 0, 0)
    controls.keepCount.editBox:SetMaxLetters(4)
    if controls.keepCount.editBox.SetNumeric then controls.keepCount.editBox:SetNumeric(true) end
    controls.keepCount.editBox:HookScript("OnEditFocusLost", SaveCount)
    controls.keepAll = Widgets.CreateButton(holder, L["Keep All"], function()
        local whom, item = Picked()
        if not (whom and item) or ns.KeepHere.IsAll(item.count) then return end
        ns.KeepHere:Set(item.itemID, ns.KeepHere.MOST, whom)
        copy:SyncKeepHere()
    end, { width = 100, height = 20 })
    controls.keepAll:SetPoint("LEFT", controls.keepCount, "RIGHT", 6, 0)
    holder:SetWidth(166)
    kit:Place(countRow, holder)
    local _, remove = kit:Button(L["Remove:"], nil, L["Remove"], function()
        local whom, item = Picked()
        if not (whom and item) then return end
        ns.KeepHere:Set(item.itemID, 0, whom)
        copy:SyncKeepHere()
    end)
    controls.keepRemove = remove
    kit:Switch(L["Count the Bank:"], L["What this character has in the bank counts toward the number."],
        function() return ns.KeepHere:CountsBank() end, function(on) ns.KeepHere:SetCountsBank(on) end)
    kit:Switch(L["Don't Craft With Kept Items:"],
        L["Your crafts won't use what you keep on this character. Needs Blackthornes Tradeskills."],
        function() return ns.KeepHere:OutOfCrafts() end, function(on) ns.KeepHere:SetOutOfCrafts(on) end)

    local acrossHead = kit:Section(L["Keep Across Characters"])
    controls.acrossAdd = HeadingButton(acrossHead, L["Add Item"], function()
        if ns.KeepAcrossUI then ns.KeepAcrossUI:Open() end
    end)
    local acrossList = ListFrame(kit, flex, 40)
    controls.acrossList = acrossList
    SettingsUI.BuildAcrossHeader(acrossList)
    controls.acrossCount = QUIET
    -- The two switches sync themselves; the old Sync skips a table with
    -- no SetChecked.
    controls.acrossBank, controls.acrossMail = {}, {}
    kit:Space(6)
    kit:Switch(L["Count the Bank:"], nil, function() return ns.KeepAcross and ns.KeepAcross:CountsBank() end,
        function(on) if ns.KeepAcross then ns.KeepAcross:SetCountsBank(on) end end)
    kit:Switch(L["Count the Mail:"], nil, function() return ns.KeepAcross and ns.KeepAcross:CountsMail() end,
        function(on) if ns.KeepAcross then ns.KeepAcross:SetCountsMail(on) end end)

    kit:OnSync(function()
        copy:SyncAltsOut()
        copy:SyncUpgradeList()
        if OnePages.restock then OnePages.restock:Sync() end
        copy:SyncKeepHere()
        copy:SyncKeepAcross()
        flex:Measure()
    end)
    flex:Done()
end

--------------------------------------------------------------------------------
-- Order
--------------------------------------------------------------------------------

function Page.order(kit)
    if not ns.RuleOrderUI then return end
    -- The old board, drawn by a copy of RuleOrderUI so both answer their
    -- own clicks.
    local board = setmetatable({}, { __index = ns.RuleOrderUI })
    OnePages.board = board
    local half = math.floor((kit.width - 8) / 2)
    local frame = board:Build(kit.content, half, 8, function(key)
        local Window = DrawnWindow()
        local map = { selling = "errands", general = "panels" }
        if Window and Window.ShowPage then Window:ShowPage("butler", map[key] or key) end
    end)
    local height = tonumber(rawget(frame, "fixedHeight")) or Size(frame, 400)
    kit:Custom(frame, height)
    frame:ClearAllPoints()
    frame:SetPoint("TOPLEFT", kit.content, "TOPLEFT", 0, -(kit.y - height))
    kit:OnSync(function() board:Refresh(true) end)
end

--------------------------------------------------------------------------------
-- Bank Alt
--------------------------------------------------------------------------------

-- The kinds' names as the rows show them; chat keeps kind.label.
local KIND_LABELS = {
    cloth = L["Cloth:"], leather = L["Leather:"], metal = L["Ore, Bars and Stone:"], herb = L["Herbs:"],
    meat = L["Meat and Cooking:"], elemental = L["Elemental:"], enchanting = L["Enchanting Materials:"],
    tradegoods = L["Other Trade Goods:"], boe = L["Gear That Binds When Worn:"],
}

local function WhenHover(when)
    if when == "vendor" then return L["The auction house and disenchanting go first."] end
    if when == "leftovers" then return L["Sends only what's left."] end
    return L["Sends what you turn on, even things that sell well."]
end

function Page.bankalt(kit)
    local BankAlt, SettingsUI = ns.BankAlt, ns.SettingsUI
    local copy = OnePages.Copy()
    local controls = copy.controls
    local flex = Flex(kit)

    kit:Section(L["Bank Alt"])
    local _, pick = PickerRow(kit, L["Send To:"],
        L["Gets the kinds of items you turn on. A name in amber isn't one of your characters here."], function()
            local picker = controls.bankAltPick
            BankAlt:SetName(picker.index > 1 and picker:GetName() or nil)
        end)
    controls.bankAltPick = pick
    kit:Box(L["Type a Name:"], L["For your other account. First and last name."], L["First Last"],
        function() return "" end, function(text)
            if text == "" then return end
            local name, why = BankAlt:TypeName(text)
            if not name and why then ns.Print(why) end
            copy:SyncBankAlt()
            kit:Sync()
        end)
    local whenChoices = {}
    for _, when in ipairs(BankAlt.WHEN) do whenChoices[#whenChoices + 1] = { text = BankAlt.WHEN_LABELS[when], value = when } end
    -- One short hover for the choice picked.
    local whenRow
    whenRow = kit:Pick(L["When:"], nil, whenChoices, function() return BankAlt:When() end, function(when)
        BankAlt:SetWhen(when)
        whenRow.hover = WhenHover(when)
    end, { maxWidth = 1 })
    kit:OnSync(function() whenRow.hover = WhenHover(BankAlt:When()) end)
    controls.bankAltWhen = { SetValue = function() end }
    local _, list = PickerRow(kit, L["Shopping List:"], L["Everything on this list goes to the bank alt too."], function()
        local picker = controls.bankAltList
        BankAlt:SetList(picker.index > 1 and picker:GetName() or nil)
    end)
    controls.bankAltList = list

    -- Rules for each of the player's Tradeskills lists.
    kit:Section(L["Your Tradeskills Lists"])
    local listRow = kit:Row("", nil)
    local SaveListKeep
    controls.listsPick = SettingsUI.CharacterPicker(listRow, 0, function()
        -- A number still being typed belongs to the list it was typed for:
        -- a click on this picker leaves the keyboard in the box, so it was
        -- saved on the list picked next (a bug pass, 2026-12-14).
        local edit = controls.listsKeep and controls.listsKeep.editBox
        if edit and edit:HasFocus() then
            SaveListKeep()
            edit:ClearFocus()
        end
        copy:SyncLists()
    end)
    controls.listsPick:ClearAllPoints()
    controls.listsPick:SetPoint("LEFT", listRow, "LEFT", 14, 0)
    controls.listsPick.least = LIST_WIDTH - 28
    controls.listsPick:SetWidth(LIST_WIDTH - 28)
    local _, mailTo = PickerRow(kit, L["Mail To:"], nil, function()
        local picked = copy:PickedList()
        if not picked then return end
        local picker = controls.listsMailTo
        ns.ListRules:SetMailTo(picked.id, picker.index > 1 and picker:GetName() or nil)
    end)
    controls.listsMailTo = mailTo
    function SaveListKeep()
        -- The list the box was filled for (UI/Settings.lua, SyncLists).
        local id = controls.listsKeep.forList
        if id == nil then return end
        local count = tonumber(controls.listsKeep.editBox:GetText()) or 0
        if count == (ns.ListRules:Get(id).keep or 0) then return end
        ns.ListRules:SetKeep(id, count)
    end
    local _, keepBox = Number(kit, L["Keep Here:"], nil, L["of each, on every character"], SaveListKeep)
    controls.listsKeep = keepBox

    -- Every mail rule in one list.
    local ruleHead = kit:Section(L["Mail Rules"])
    controls.ruleAdd = HeadingButton(ruleHead, L["Add Rule"], function() SettingsUI.AddRule() end, nil, true)
    controls.ruleKinds = HeadingButton(ruleHead, L["Show Kinds"], function()
        SettingsUI.ruleKinds = not SettingsUI.ruleKinds
        SettingsUI:SyncMailRules()
    end, controls.ruleAdd)
    -- The whole page wide, so long names and FROM have room.
    local ruleList = ListFrame(kit, flex, 40, math.max(LIST_WIDTH, tonumber(kit.width) or LIST_WIDTH))
    controls.ruleList = ruleList
    SettingsUI.BuildRuleHeader(ruleList)
    controls.ruleCount = QUIET
    kit:Space(6)

    kit:Section(L["What Goes There"])
    for _, kind in ipairs(BankAlt.KINDS) do
        local key = kind.key
        local hover = key == "boe"
            and L["Green or better weapons and armor that bind when worn and aren't an upgrade for you."] or nil
        local row = kit:Row(KIND_LABELS[key] or kind.label, hover)
        local holder = CreateFrame("Frame", nil, row)
        holder:SetHeight(24)
        holder:SetWidth(Widgets.SWITCH_WIDTH + 10 + 150)
        local box = Widgets.CreateSwitch(holder, "", function(checked) BankAlt:SetKind(key, checked) end, true)
        controls.bankAltKinds[key] = box
        local kindTyped
        local picker = SettingsUI.CharacterPicker(holder, 0, function()
            local p = controls.bankAltKindTo[key]
            if p.index == #p.names then
                p:Hide()
                kindTyped:Show()
                kindTyped:SetText("")
                if kindTyped.editBox.SetFocus then kindTyped.editBox:SetFocus() end
                return
            end
            BankAlt:SetKindTo(key, p.index > 1 and p:GetName() or nil)
        end)
        picker.least = 150
        picker:ClearAllPoints()
        picker:SetPoint("RIGHT", holder, "RIGHT", 0, 0)
        box:ClearAllPoints()
        box:SetPoint("RIGHT", picker, "LEFT", -10, 0)
        controls.bankAltKindTo[key] = picker
        local function Back()
            if not kindTyped:IsShown() then return end
            kindTyped:Hide()
            picker:Show()
            copy:SyncBankAlt()
        end
        kindTyped = Widgets.CreateSearchBox(holder, L["First Last"], nil, function(text)
            local name, why = BankAlt:TypeKindTo(key, text)
            if not name and why then ns.Print(why) end
            Back()
        end, { plain = true })
        kindTyped:SetSize(150, 24)
        kindTyped:SetPoint("RIGHT", holder, "RIGHT", 0, 0)
        kindTyped:Hide()
        kindTyped.editBox:HookScript("OnEditFocusLost", Back)
        controls.bankAltKindTyped[key] = kindTyped
        kit:Place(row, holder)
    end
    kit:Switch(L["Auction Items:"], L["Whatever kind it is."], function() return BankAlt:AuctionsOn() end,
        function(on) BankAlt:SetAuctions(on) end)
    kit:Switch(L["Full Stacks Only:"], L["Smaller stacks stay in your bags."], function() return BankAlt:FullStacksOn() end,
        function(on) BankAlt:SetFullStacks(on) end)
    kit:Switch(L["Store in Bank:"], L["When you click Move to Bank on the bank alt."], function() return BankAlt:StoreOn() end,
        function(on) BankAlt:SetStore(on) end)

    kit:OnSync(function()
        copy:SyncBankAlt()
        copy:SyncLists()
        copy:SyncMailRules()
        flex:Measure()
    end)
    flex:Done()
end

--------------------------------------------------------------------------------
-- Gold
--------------------------------------------------------------------------------

--------------------------------------------------------------------------------
-- Skipped Spells (the owner said yes from a mockup, 2026-12-06): under
-- Training in Jobs, each class spell this character skipped, with Bring
-- Back. The way back when no Train row shows. Hidden when none.
--------------------------------------------------------------------------------

local SKIP_ROW = 26

local function SkipRow(list, index)
    local row = list.rows[index]
    if row then return row end
    row = CreateFrame("Frame", nil, list)
    row:SetSize(LIST_WIDTH, SKIP_ROW)
    row.fill = row:CreateTexture(nil, "BACKGROUND")
    row.fill:SetAllPoints()
    local line = row:CreateTexture(nil, "BORDER")
    line:SetPoint("BOTTOMLEFT")
    line:SetPoint("BOTTOMRIGHT")
    line:SetHeight(1)
    line:SetColorTexture(Theme.Unpack("border", 0.6))
    row.icon = row:CreateTexture(nil, "ARTWORK")
    row.icon:SetSize(16, 16)
    row.icon:SetPoint("LEFT", 14, 0)
    row.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    row.name = Theme.CreateLabel(row, "small", "text")
    row.name:SetPoint("LEFT", row.icon, "RIGHT", 6, 0)
    local text = L["Bring Back"]
    row.back = Widgets.CreateButton(row, text, function()
        local id = rawget(row, "spellID")
        if id and ns.ClassTraining then ns.ClassTraining:SetLineSkipped(id, false) end
        if rawget(list, "Sync") then list.Sync() end
    end, { width = math.max(70, math.ceil(Theme.TextWidth("small", text) or 0) + 24), height = 20 })
    row.back:SetPoint("RIGHT", -6, 0)
    row.name:SetPoint("RIGHT", row.back, "LEFT", -6, 0)
    list.rows[index] = row
    return row
end

--- Draw the Skipped Spells rows; none shown, nothing takes room.
function OnePages.SyncSkippedSpells(list)
    local training = ns.ClassTraining
    local lines = training and training.SkippedLines and training:SkippedLines() or {}
    local y = 0
    list.head:SetShown(#lines > 0)
    if #lines > 0 then y = SKIP_ROW end
    for index, line in ipairs(lines) do
        local row = SkipRow(list, index)
        row.spellID = line.id
        row.fill:SetColorTexture(Theme.Unpack(index % 2 == 0 and "glass" or "glassAlt"))
        row.icon:SetTexture(training.Icon(line.entry))
        row.name:SetText(line.name or "?")
        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", list, "TOPLEFT", 0, -y)
        row:Show()
        y = y + SKIP_ROW
    end
    for index = #lines + 1, #list.rows do list.rows[index]:Hide() end
    if list.fixedHeight ~= y then
        list.fixedHeight = y
        list:SetHeight(math.max(1, y))
        if rawget(list, "flex") then list.flex:Measure() end
    end
end


function Page.gold(kit)
    local copy = OnePages.Copy()
    local controls = copy.controls
    local flex = Flex(kit)

    kit:Section(L["Gold Fund"])
    Money(kit, L["Keep at Least:"], L["Characters with more mail gold to ones with less. 0 turns it off."],
        function() return ns.Funds:Minimum() end, function(copper) ns.Funds:SetMinimum(copper) end)

    kit:Section(L["Gold Goals"])
    kit:Switch(L["Training in Jobs:"], L["With its cost."], function() return ns.ClassTraining:IsOn() end, function(on)
        ns.ClassTraining:SetOn(on)
        ns.Funds:Changed()
    end)
    local skipped = ListFrame(kit, flex, 0)
    skipped.fixedHeight = 0
    skipped.flex = flex
    skipped.head = CreateFrame("Frame", nil, skipped)
    skipped.head:SetSize(LIST_WIDTH, SKIP_ROW)
    skipped.head:SetPoint("TOPLEFT")
    local headFill = skipped.head:CreateTexture(nil, "BACKGROUND")
    headFill:SetAllPoints()
    headFill:SetColorTexture(Theme.Unpack("glass"))
    local headLine = skipped.head:CreateTexture(nil, "BORDER")
    headLine:SetPoint("BOTTOMLEFT")
    headLine:SetPoint("BOTTOMRIGHT")
    headLine:SetHeight(1)
    headLine:SetColorTexture(Theme.Unpack("border", 0.6))
    local headText = Theme.CreateLabel(skipped.head, "small", "text")
    headText:SetPoint("LEFT", 14, 0)
    headText:SetText(L["Skipped Spells:"])
    skipped.head:Hide()
    skipped.Sync = function() OnePages.SyncSkippedSpells(skipped) end
    controls.skippedSpells = skipped
    kit:Switch(L["Gold Goals:"], L["Class spells, profession training and riding."],
        function() return ns.GoldGoals:IsOn() end, function(on) ns.GoldGoals:SetOn(on) end)
    kit:Switch(L["Cheapest Skill-Up:"], L["Needs Blackthornes Tradeskills."], function() return ns.SkillUp:IsOn() end,
        function(on) ns.SkillUp:SetOn(on) end)

    kit:Section(L["One Character"])
    local _, pick = PickerRow(kit, L["Character:"], L["Give one character its own amount."], function()
        copy:SyncGoldFor()
    end)
    controls.goldPick = pick
    local ownRow = kit:Row(L["They Keep:"], L["0 means it can give all it has."])
    controls.goldFor = Widgets.CreateMoneyBox(ownRow, function(copper)
        local name = controls.goldPick:GetName()
        if name then ns.Funds:SetMinimumFor(name, copper) end
    end)
    kit:Place(ownRow, controls.goldFor)
    local _, usual = kit:Button(L["Back to Usual:"], nil, L["Reset"], function()
        local name = controls.goldPick:GetName()
        if name then ns.Funds:SetMinimumFor(name, nil) end
        copy:SyncGoldFor()
    end)
    controls.goldUsual = usual

    kit:OnSync(function()
        local names = {}
        for _, character in ipairs((ns.Funds:Characters())) do names[#names + 1] = character.name end
        table.sort(names)
        controls.goldPick:SetNames(names)
        copy:SyncGoldFor()
        OnePages.SyncSkippedSpells(skipped)
        flex:Measure()
    end)
    flex:Done()
end

--------------------------------------------------------------------------------
-- Panels
--------------------------------------------------------------------------------

function Page.panels(kit)
    kit:Section(L["Butler"])
    kit:Button(L["Butler:"], nil, L["Open"], function() ns.HandleSlash("window") end)
    kit:Button(L["All Characters:"], L["Every character's items in one list. Needs Blackthornes Tradeskills."], L["Open"],
        function() ns.HandleSlash("all") end)
    kit:Switch(L["Butler's Voice:"], nil, OnKey("voice"), function(on) db().voice = on end)
    kit:Switch(L["Right Now Card:"], L["What to do here, in order, with a button for each step."], OffKey("rightNow"),
        function(on)
            db().rightNow = on and true or nil
            if ns.UI then ns.UI:Refresh(true) end
        end)
    Chips(kit, L["Bag Helpers:"], {
        { text = L["Free Space"], hover = L["Shows free slots on your backpack button."], get = OnKey("freeSpace"),
            set = function(on) if ns.FreeSpace then ns.FreeSpace:SetEnabled(on) end end },
        { text = L["Trash Can"],
            hover = L["When your bags are full, a gold can marks the cheapest item Butler would sell. Click it to pick it up."],
            get = OnKey("trashCan"), set = function(on) if ns.Trash then ns.Trash:SetEnabled(on) end end },
        { text = L["Swap When Full"],
            hover = L["When your bags are full and you loot a quest item or something worth more, Butler offers to throw out your cheapest junk to make room. Nothing goes until you click Swap."],
            get = OffKey("swapWhenFull"), set = function(on) if ns.SwapWhenFull then ns.SwapWhenFull:SetEnabled(on) end end },
        { text = L["Marks on Bags"],
            hover = L["Shows Butler's marks on your bags: sell, mail, upgrade, quest, needed and kept items."],
            get = OffKey("bagMarks"), set = function(on) if ns.BagMarks then ns.BagMarks:SetOn(on) end end },
    })

    local BagWindow, BagView = ns.BagWindow, ns.BagView
    if BagWindow and BagView then
        kit:Section(L["Bags"])
        kit:Switch(L["Use Butler Bags:"],
            L["Opens Butler's bag window when you open your bags. The game's own bags are still there underneath."],
            function() return BagWindow:On() end, function(on) BagWindow:SetOn(on) end)
        kit:Switch(L["Butler Bank:"],
            L["At a banker, opens your bank in the Butler Bags style beside your bags. The game's bank is still there underneath."],
            function() return ns.BankWindow ~= nil and ns.BankWindow:Ticked() end,
            function(on) if ns.BankWindow then ns.BankWindow:SetOn(on) end end)
        local groups = {}
        for _, key in ipairs(BagView.GROUPS) do groups[#groups + 1] = { text = BagView.GROUP_WORDS[key], value = key } end
        kit:Pick(L["Group By:"], nil, groups, function() return BagView.GROUPS[BagWindow.GroupIndex()] end,
            function(key) BagView:SetGroupBy(key) end)
        local sizes = {}
        for _, key in ipairs(BagView.SIZES) do sizes[#sizes + 1] = { text = BagView.SIZE_WORDS[key], value = key } end
        kit:Pick(L["Item Size:"], nil, sizes, function() return BagView.SIZES[BagWindow.SizeIndex()] end,
            function(key) BagView:SetItemSize(key) end)
        kit:Switch(L["Item Level on Gear:"], nil, function() return BagView:ItemLevelOn() end,
            function(on) BagView:SetItemLevelOn(on) end)
        kit:Switch(L["New Item Glow:"], nil, function() return BagView:NewGlowOn() end,
            function(on) BagView:SetNewGlowOn(on) end)
    end
end

function OnePages.Build(pageKey, kit)
    local build = Page[pageKey]
    if build then build(kit) end
end
