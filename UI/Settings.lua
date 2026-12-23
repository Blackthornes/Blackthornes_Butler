-- Blackthornes Butler -- UI/Settings.lua
-- What stays of the old Settings window once the one Settings window
-- (UI/OneSettings.lua) holds every page (step 5, 2026-12-04): Window
-- Locations, Set Default and its saved keys, the old lists' Sync functions
-- and pickers that UI/SettingsOnePages.lua draws through a copy of this
-- module, the game's AddOns options entry, the slash commands and the
-- Join. The Settings tab, /bbutler settings and the gear open the one
-- window on Butler's pages.

local _, ns = ...
local L = ns.L

local SettingsUI = ns.NewModule("SettingsUI")

local Theme = ns.Theme
local Widgets = ns.Widgets

local PADDING = 18
-- From the window's top to the gold rule under the header row.
local HEADER = 44
-- The metal rim sits on the window's edge and reaches this far inward, with
-- room to spare (UI/Titanforged.lua).
local EDGE_PAD = 11

local COLUMN_WIDTH = 330
local COLUMN_GAP = 18
-- Where the controls start: room for a label like "Free Bag Space:" in the
-- game's font, which runs wider than it looks.
local CONTROL_X = 150
SettingsUI.PADDING, SettingsUI.COLUMN_WIDTH, SettingsUI.COLUMN_GAP = PADDING, COLUMN_WIDTH, COLUMN_GAP

local TITLE = "Blackthornes Butler"

--- Put the Butler window and this one back where they started. The place
--- every tab opens at is `windowLeft`/`windowTop`; the older keys are only
--- read when those are missing, so all of them are cleared. Inside the one
--- window the pages fill its area, so nothing is moved there: pulling a
--- page onto UIParent left it hanging off the one window until Butler was
--- opened again (a player's report, 2026-10-31). The cleared place is used
--- once the pages are back in their own window.
function SettingsUI:ResetPositions()
    local db = ns.db
    if not db then return end
    db.settingsPoint, db.settingsRelativePoint, db.settingsX, db.settingsY = nil, nil, nil, nil
    db.point, db.relativePoint, db.x, db.y = nil, nil, nil, nil
    db.windowLeft, db.windowTop = nil, nil
    local tabs = ns.ButlerTabs
    if tabs and tabs.Hosted and tabs:Hosted() then return end
    for _, window in ipairs({ ns.UI }) do
        local frame = window and rawget(window, "frame")
        if frame and frame:IsShown() then
            frame:ClearAllPoints()
            frame:SetPoint("CENTER", UIParent, "CENTER", 0, 40)
            if tabs and tabs.Settle then tabs:Settle(frame) end
        end
    end
end

--- Every Blackthornes window back where it started, in every addon loaded
--- (the owner, 2026-11-12): the one window, its docked spots, the small
--- windows and each addon's own. Settings and data stay the same.
function SettingsUI:ResetAllWindows()
    local shared = ns.SharedWindow
    if shared and shared.ResetAllSpots then
        shared.ResetAllSpots()
    else
        SettingsUI:ResetPositions()
    end
    ns.Print(L["Every window is back in its first spot."])
end

if ns.SharedWindow and ns.SharedWindow.AddSpotReset then
    ns.SharedWindow.AddSpotReset("Butler", function() SettingsUI:ResetPositions() end)
end

--------------------------------------------------------------------------------
-- Butler Settings: Set Default (the owner said build it, 2026-11-23)
--------------------------------------------------------------------------------

--- Every saved key a Settings control writes, and only those. Data, window
--- spots and the ALL ADDONS choices the five addons share are left out on
--- purpose. Keep Kept Items Out of Crafts and Keep on This Character's
--- Count the Bank (`keepCountsBank`) are two of those (shared with
--- Tradeskills, the newest winning): clearing Butler's own on and when let
--- Tradeskills' older one win again. tools/test_restoredefaults.lua clicks
--- every control and fails if one writes a key missing here. Tooltip Lines
--- (`tooltipShift`, on the ALL ADDONS Tooltips page but Butler's own key, as
--- in Farmer, Equipment and Pets), Sell Below and Keep at Least are put back
--- too (bug hunt 2026-12-15); one character's own gold amount
--- (`goldMinimumFor`) stays.
SettingsUI.SETTING_KEYS = {
    "altLevelUp", "altRecipes", "altsLeftOut", "altUpgradeReach", "altUpgrades", "arrowBy", "arrowCorpse", "arrowDanger", "arrowRoute", "arrowTeleports", "arrowTrail", "auctionMargin", "bagGroupBy", "bagItemLevel", "bagItemSize",
    "bagMarks", "bagNewGlow", "bagWindow", "bankAltAuctions", "bankWindow",
    "bankAltFullStacks", "bankAltStore", "bankAltWhen", "buyMany",
    "classTraining", "craftDetails", "craftPays", "disenchantAnyPrice",
    "disenchantGreens", "fillNext", "freeSpace", "goldGoals", "goldMinimum", "jobsAtLogin",
    "keepAcrossBank", "keepAcrossMail", "keepLevelUp", "learn", "learnBuybacks",
    "mailContents", "mailRunsOut", "namePicker", "openAtBank",
    "openAtMailbox", "openAtVendor", "placeBar", "questBuy", "questItems", "rightNow",
    "sellBelow", "sellCommonDrops", "settingsDescriptions", "skillUpLine", "swapWhenFull", "tooltipShift", "trashCan",
    "useTomTom", "vendorPrice", "verdictTip", "verdictTop", "voice", "wayArrowSize",
    "whoHas", "windowScale",
}

--- The same, for keys saved for one character.
SettingsUI.CHAR_SETTING_KEYS = {
}


--- Puts every Butler setting back to how it started, then reloads the
--- game's interface so every window reads them again. Saved data stays.
function SettingsUI:RestoreDefaults()
    local db, defaults = ns.db, ns.DEFAULTS or {}
    if type(db) ~= "table" then return false end
    for _, key in ipairs(SettingsUI.SETTING_KEYS) do
        local value = defaults[key]
        if type(value) == "table" and CopyTable then value = CopyTable(value) end
        db[key] = value
    end
    if type(ns.charDB) == "table" then
        local charDefaults = ns.CHAR_DEFAULTS or {}
        for _, key in ipairs(SettingsUI.CHAR_SETTING_KEYS) do
            ns.charDB[key] = charDefaults[key]
        end
    end

    -- Said after the reload, once. The one Settings window's Set Default
    -- reloads (restoreReloads): the game blocks ReloadUI from addon code.
    db.settingsRestored = true
    return true
end

--- The chat line after Set Default, said once.
function SettingsUI:SayRestored()
    if not (ns.db and ns.db.settingsRestored) then return end
    ns.db.settingsRestored = nil
    ns.Print(L["Every Butler setting is back to how it started."])
end

--- A control's words on the hover, the game's way.
function SettingsUI.Hover(control, text)
    if not (control and control.HookScript and text and text ~= "") then return end
    control:HookScript("OnEnter", function(self)
        local tip = rawget(_G, "GameTooltip")
        if not tip then return end
        tip:SetOwner(self, "ANCHOR_RIGHT")
        tip:SetText(text, 1, 1, 1, 1, true)
        tip:Show()
    end)
    control:HookScript("OnLeave", function()
        local tip = rawget(_G, "GameTooltip")
        if tip then tip:Hide() end
    end)
end

--- The player's characters on this realm and side by full name, in a
--- drop-down (the owner, 2026-10-23: drop-downs, never < > pickers), as
--- wide as the longest name so none is cut short. Also lists and items.
--- :SetNames(list), :GetName(), :Select(name); .index is the one picked,
--- and :Pick(index) is what a click on a line of its menu does.
function SettingsUI.CharacterPicker(row, x, onChange)
    local picker = Widgets.CreatePickDropdown(row, {}, nil,
        { width = 180, placeholder = L["No characters yet"] })
    picker:SetPoint("TOPLEFT", x, -1)
    picker.names, picker.index, picker.least = {}, 1, 180
    picker.text = picker.label

    local function Show()
        local count = #picker.names
        picker.index = math.max(1, math.min(picker.index, math.max(1, count)))
        local options = {}
        for index, name in ipairs(picker.names) do options[index] = { text = name, value = index } end
        picker.options = options
        -- Grows to the longest name; never narrower than `least`.
        picker:SetWidth(Widgets.DropdownWidth(options, picker.least))
        picker:SetValue(count > 0 and picker.index or nil)
    end

    function picker:Pick(index)
        if self.menu then self.menu:Hide() end
        index = tonumber(index)
        if not index or index < 1 or index > #self.names or index == self.index then return end
        self.index = index
        Show()
        if onChange then onChange() end
    end

    function picker:SetNames(names)
        local current = self.names[self.index]
        self.names = names
        self.index = 1
        for index, name in ipairs(names) do
            if name == current then self.index = index end
        end
        Show()
    end

    function picker:GetName()
        return self.names[self.index]
    end

    --- Show this name, or the first when it is nil or not there.
    function picker:Select(name)
        self.index = 1
        for index, each in ipairs(self.names) do
            if name ~= nil and each == name then self.index = index end
        end
        Show()
    end

    Show()
    return picker
end

--- The picked character's own amount (or the usual) in its money box.
function SettingsUI:SyncGoldFor()
    local controls = self.controls
    if not (controls and controls.goldPick) then return end
    local name = controls.goldPick:GetName()
    local own = name and ns.Funds:Override(name)
    controls.goldFor:SetValue(own or (name and ns.Funds:MinimumFor(name)) or 0)
    controls.goldUsual:SetShown(own ~= nil)
end

--- Level and class for a character's row, "32 Mage", from the notes Gold
--- Goals keeps by GUID; "" when Butler has none.
function SettingsUI.LevelClass(key)
    local data = key and ns.GoldGoals and ns.GoldGoals:Data().characters
    local note = data and data[key]
    if type(note) ~= "table" then return "" end
    local level, class = tonumber(note.level), note.className
    if level and type(class) == "string" then return ("%d %s"):format(level, class) end
    return type(class) == "string" and class or (level and tostring(level)) or ""
end

local UPGRADE_ROW = 22

-- Where a switch row's name starts: the switch, then a little gap.
local NAME_LEFT = 8 + (Widgets.SWITCH_WIDTH or 36) + 6

--- A switch row's name and the words that go with it (professions, level
--- and class). On the name's line when both fit; else on a second line under
--- the name, wrapped, so a long name never covers them and nothing is cut.
--- `rightEnd` is how far from the row's right edge the words must stop.
--- Returns the row's height and true when it took two lines.
function SettingsUI.PlaceDetail(row, name, detail, rightEnd, base)
    local nameRight = NAME_LEFT + Theme.TextWidth("small", name)
    local text = detail:GetText()
    local width = Theme.TextWidth("small", text)
    local stop = COLUMN_WIDTH - rightEnd
    detail:ClearAllPoints()
    if width == 0 or nameRight + 12 + width <= stop then
        detail:SetWordWrap(false)
        detail:SetJustifyH("RIGHT")
        detail:SetWidth(0)
        detail:SetPoint("RIGHT", row, "RIGHT", -rightEnd, 0)
        return base, false
    end
    local room = stop - NAME_LEFT
    detail:SetWordWrap(true)
    detail:SetJustifyH("LEFT")
    detail:SetWidth(room)
    detail:SetPoint("TOPLEFT", row, "TOPLEFT", NAME_LEFT, -(base - 3))
    local lineHeight = (Theme.sizes and Theme.sizes.small or 11) + 3
    local ok, measured = pcall(detail.GetStringHeight, detail)
    measured = ok and tonumber(measured) or nil
    local tall = math.max(measured or 0, math.ceil(width / math.max(1, room)) * lineHeight)
    return base - 3 + tall + 5, true
end

--- One row of Characters That Get Them under upgrades, built like the
--- level up list's rows (AltSendRow): the whole row is the tick, its
--- label the name; level and class on the right, then Undo when single
--- items are held back.
local function UpgradeRow(list, index)
    local row = list.rows[index]
    if row then return row end
    row = CreateFrame("Frame", nil, list)
    row:SetSize(COLUMN_WIDTH, UPGRADE_ROW)
    row.fill = Theme.Fill(row, "glass")
    row.line = row:CreateTexture(nil, "BORDER")
    row.line:SetPoint("BOTTOMLEFT")
    row.line:SetPoint("BOTTOMRIGHT")
    row.line:SetHeight(1)
    row.line:SetColorTexture(Theme.Unpack("border", 0.6))
    row.edge = row:CreateTexture(nil, "ARTWORK")
    row.edge:SetPoint("TOPLEFT")
    row.edge:SetPoint("BOTTOMLEFT")
    row.edge:SetWidth(2)
    row.edge:SetColorTexture(Theme.Unpack("accentHi"))
    row.edge:Hide()
    row.tick = Widgets.CreateSwitch(row, "", function(checked)
        if row.who then ns.Verdicts:HoldAllUpgrades(row.who, not checked) end
        SettingsUI:SyncUpgradeList()
    end)
    row.tick:SetPoint("TOPLEFT", 8, -2)
    row.tick:HookScript("OnEnter", function()
        row.fill:SetColorTexture(Theme.Unpack("glassHover"))
        row.edge:Show()
    end)
    row.tick:HookScript("OnLeave", function()
        row.fill:SetColorTexture(Theme.Unpack(row.band or "glass"))
        row.edge:Hide()
    end)
    row.name = row.tick.label
    row.undo = Widgets.CreateButton(row, L["Undo"], function()
        if not row.who then return end
        for _, itemID in ipairs(ns.Verdicts:HeldItems(row.who)) do
            ns.Verdicts:HoldUpgrade(itemID, row.who, false)
        end
        SettingsUI:SyncUpgradeList()
    end, { width = 70, height = 18 })
    row.undo:SetPoint("TOPRIGHT", -8, -2)
    row.class = Theme.CreateLabel(row, "small", "muted", "RIGHT")
    list.rows[index] = row
    return row
end

--- Draw Characters That Get Them again: your characters on this realm
--- and side, and anyone else something is held back from (so it can be
--- undone). Grows the page only when its height changed.
function SettingsUI:SyncUpgradeList()
    local list = self.controls and self.controls.upgradeList
    if not list then return end
    local entries, seen = {}, {}
    for _, entry in ipairs(ns.Errands:CharacterEntries()) do
        seen[entry.name] = true
        entries[#entries + 1] = entry
    end
    for _, name in ipairs(ns.Verdicts:HeldNames()) do
        if not seen[name] and not ns.Errands:IsMe(name) then
            entries[#entries + 1] = { name = name }
        end
    end
    table.sort(entries, function(a, b) return a.name < b.name end)
    local held = ns.db.noUpgradesFor or {}

    local y = 0
    for index, entry in ipairs(entries) do
        local row = UpgradeRow(list, index)
        row.who = entry.name
        row.band = (index % 2 == 0) and "glassAlt" or "glass"
        row.fill:SetColorTexture(Theme.Unpack(row.band))
        local on = not held[entry.name]
        row.tick:SetChecked(on)
        row.tick:SetWidth(COLUMN_WIDTH - 16)
        row.name:SetText(entry.name)
        row.name:SetTextColor(Theme.Unpack(on and "text" or "dim"))
        local count = #ns.Verdicts:HeldItems(entry.name)
        if count > 0 then
            row.undo:SetText(L.Format("Undo %d", count))
            row.undo:SetWidth(math.max(70, Theme.TextWidth("small", row.undo.label:GetText() or "") + 20))
        end
        row.undo:SetShown(count > 0)
        row.class:SetText(SettingsUI.LevelClass(entry.key))
        local rightEnd = 8
        if count > 0 then rightEnd = 8 + (row.undo:GetWidth() or 70) + 8 end
        local height, twoLines = SettingsUI.PlaceDetail(row, entry.name, row.class, rightEnd, UPGRADE_ROW)
        row.twoLines = twoLines
        row:SetHeight(height)
        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", list, "TOPLEFT", 0, -y)
        row:Show()
        y = y + height
    end
    for index = #entries + 1, #list.rows do list.rows[index]:Hide() end
    if #entries == 0 then
        if not rawget(list, "noneYet") then
            list.noneYet = Theme.CreateLabel(list, "small", "dim")
            list.noneYet:SetPoint("TOPLEFT", 8, -4)
            list.noneYet:SetText(L["No characters yet"])
        end
        y = UPGRADE_ROW
    end
    if rawget(list, "noneYet") then list.noneYet:SetShown(#entries == 0) end

    local height = math.ceil(y)
    if list.fixedHeight ~= height then
        list.fixedHeight = height
        list:SetHeight(height)
        if self.pages and self.pages.fitted then self.pages:Fit() end
    end
end

-- The characters and items the keep pickers step through.
SettingsUI.keepState = { guids = {}, items = {} }

--- Keep on each character: the characters with a list (the one playing
--- first), the picked one's items, and the picked item's number.
function SettingsUI:SyncKeepHere()
    local controls = self.controls
    if not (controls and controls.keepWho and ns.KeepHere) then return end
    local state = self.keepState
    local who = controls.keepWho
    local current = state.guids[who.index]
    local names, guids = {}, {}
    for _, each in ipairs(ns.KeepHere:Characters()) do
        names[#names + 1] = each.name
        guids[#guids + 1] = each.guid
    end
    state.guids = guids
    who:SetNames(names)
    who.index = 1
    for index, guid in ipairs(guids) do
        if guid == current then who.index = index end
    end
    who:Select(names[who.index])
    who.index = math.max(1, math.min(#guids, who.index))

    local what = controls.keepWhat
    local items = ns.KeepHere:Items(guids[who.index])
    local itemNames = {}
    for _, each in ipairs(items) do itemNames[#itemNames + 1] = ns.Items:ColorName(each.name, each.itemID) end
    local index = what.index or 1
    state.items = items
    what:SetNames(itemNames)
    what.index = math.max(1, math.min(#items, index))
    what:Select(itemNames[what.index])
    if #items == 0 then what.text:SetText(L["Nothing kept yet"]) end

    local picked = items[what.index]
    local all = picked and ns.KeepHere.IsAll(picked.count)
    controls.keepCount:SetText(picked and not all and tostring(picked.count) or "")
    if controls.keepAll then
        controls.keepAll:SetText(all and L["Keeping All"] or L["Keep All"])
        controls.keepAll:SetLabelColor(picked and not all and nil or "dim")
    end
    controls.keepRemove:SetLabelColor(picked and nil or "dim")
end

--------------------------------------------------------------------------------
-- Keep across characters: the list
--------------------------------------------------------------------------------

-- Where each column ends, from the list's left edge.
local ACROSS_KEEP_RIGHT = 214
local ACROSS_HAVE_RIGHT = 262
local ACROSS_NAME_WIDTH = 160
local ACROSS_ROW = 22
local ACROSS_LINE = 18
local ACROSS_HEADER = 18

-- Items whose characters are shown, by item ID, for this session only.
SettingsUI.acrossOpen = {}

--- The Item, Keep, Have and Status headings over the list.
function SettingsUI.BuildAcrossHeader(list)
    local function Heading(text, right, justify)
        local label = Theme.CreateLabel(list, "tiny", "heading", justify)
        label:SetText(text)
        if right then
            label:SetPoint("TOPRIGHT", list, "TOPLEFT", right, -3)
        else
            label:SetPoint("TOPLEFT", 8, -3)
        end
        return label
    end
    Heading(L["Item"])
    Heading(L["Keep"], ACROSS_KEEP_RIGHT, "RIGHT")
    Heading(L["Have"], ACROSS_HAVE_RIGHT, "RIGHT")
    Heading(L["Status"], COLUMN_WIDTH - 8, "RIGHT")
    list.rows, list.lines = {}, {}
    list.empty = Theme.CreateLabel(list, "small", "dim")
    list.empty:SetPoint("TOPLEFT", 8, -(ACROSS_HEADER + 4))
    list.empty:SetText(L["Nothing kept yet"])
end

--- How tall a label wants to be, or `least`.
local function TextHeight(label, least)
    local ok, height = pcall(label.GetStringHeight, label)
    height = ok and tonumber(height) or nil
    return math.max(least, height and (height + 8) or least)
end

--- An item's row: dark glass, its name, the numbers and a status.
local function AcrossRow(list, index)
    local row = list.rows[index]
    if row then return row end
    row = CreateFrame("Button", nil, list)
    row:SetWidth(COLUMN_WIDTH)
    row:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    row.fill = Theme.Fill(row, "glass")
    row.line = row:CreateTexture(nil, "BORDER")
    row.line:SetPoint("BOTTOMLEFT")
    row.line:SetPoint("BOTTOMRIGHT")
    row.line:SetHeight(1)
    row.line:SetColorTexture(Theme.Unpack("border", 0.6))
    row.edge = row:CreateTexture(nil, "ARTWORK")
    row.edge:SetPoint("TOPLEFT")
    row.edge:SetPoint("BOTTOMLEFT")
    row.edge:SetWidth(2)
    row.edge:SetColorTexture(Theme.Unpack("accentHi"))
    row.name = Theme.CreateLabel(row, "normal", "text")
    row.name:SetPoint("LEFT", 8, 0)
    row.name:SetWidth(ACROSS_NAME_WIDTH)
    row.name:SetWordWrap(true)
    row.keep = Theme.CreateLabel(row, "normal", "text", "RIGHT")
    row.keep:SetPoint("RIGHT", row, "LEFT", ACROSS_KEEP_RIGHT, 0)
    row.have = Theme.CreateLabel(row, "normal", "text", "RIGHT")
    row.have:SetPoint("RIGHT", row, "LEFT", ACROSS_HAVE_RIGHT, 0)
    row.status = Theme.CreateLabel(row, "normal", "good", "RIGHT")
    row.status:SetPoint("RIGHT", -8, 0)
    row:SetScript("OnClick", function(self, button)
        if not self.itemID then return end
        if button == "RightButton" then
            if ns.KeepAcrossUI then ns.KeepAcrossUI:Open(self.itemID) end
            return
        end
        SettingsUI.acrossOpen[self.itemID] = not SettingsUI.acrossOpen[self.itemID] or nil
        SettingsUI:SyncKeepAcross()
    end)
    row:SetScript("OnEnter", function(self)
        self.fill:SetColorTexture(Theme.Unpack(self.open and "glassActive" or "glassHover"))
        if not self.tip then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(self.tip, Theme.Unpack("accentHi"))
        GameTooltip:AddLine(L["Click to see who has them. Right-click to change it."],
            Theme.Unpack("dim"))
        GameTooltip:Show()
    end)
    row:SetScript("OnLeave", function(self)
        self.fill:SetColorTexture(Theme.Unpack(self.open and "glassActive" or self.band))
        GameTooltip:Hide()
    end)
    list.rows[index] = row
    return row
end

--- A character's line under an open item: whole name, then where they are.
local function AcrossLine(list, index)
    local line = list.lines[index]
    if line then return line end
    line = CreateFrame("Frame", nil, list)
    line:SetWidth(COLUMN_WIDTH)
    line.fill = Theme.Fill(line, "glassAlt")
    line.name = Theme.CreateLabel(line, "small", "text")
    line.name:SetPoint("LEFT", 20, 0)
    line.name:SetWidth(150)
    line.name:SetWordWrap(true)
    line.where = Theme.CreateLabel(line, "small", "muted", "RIGHT")
    line.where:SetPoint("RIGHT", -8, 0)
    line.where:SetPoint("LEFT", line.name, "RIGHT", 6, 0)
    line.where:SetWordWrap(true)
    list.lines[index] = line
    return line
end

--- Where a character's copies are: "60 bags, 30 bank".
function SettingsUI.AcrossWhere(holder)
    local parts = {}
    if (holder.bags or 0) > 0 then parts[#parts + 1] = L.Format("%d bags", holder.bags) end
    if (holder.bank or 0) > 0 then parts[#parts + 1] = L.Format("%d bank", holder.bank) end
    if (holder.mail or 0) > 0 then parts[#parts + 1] = L.Format("%d mail", holder.mail) end
    if #parts == 0 then return L["None"] end
    return table.concat(parts, ", ")
end

--- Keep across characters: a row an item, the open ones' characters under
--- them, the ticks and the count. Only drawn while Settings shows.
function SettingsUI:SyncKeepAcross()
    local controls = self.controls
    local list = controls and controls.acrossList
    if not (list and ns.KeepAcross) then return end
    local across = ns.KeepAcross
    if controls.acrossBank.SetChecked then controls.acrossBank:SetChecked(across:CountsBank()) end
    if controls.acrossMail.SetChecked then controls.acrossMail:SetChecked(across:CountsMail()) end

    local items = across:Items()
    local n = #items
    controls.acrossCount:SetText(n == 1 and L.Format("%d item kept", n) or L.Format("%d items kept", n))
    if self.frame and self.frame.IsShown and not self.frame:IsShown() then
        list.stale = true
        return
    end
    list.stale = nil

    local y, rowCount, lineCount = ACROSS_HEADER, 0, 0
    for index, each in ipairs(items) do
        local status = across:Status(each.itemID)
        if status then
            rowCount = rowCount + 1
            local row = AcrossRow(list, rowCount)
            row.itemID = each.itemID
            row.open = SettingsUI.acrossOpen[each.itemID] and true or false
            row.band = (index % 2 == 0) and "glassAlt" or "glass"
            row.fill:SetColorTexture(Theme.Unpack(row.open and "glassActive" or row.band))
            row.edge:SetShown(row.open)
            local name = ns.KeepAcrossUI and ns.KeepAcrossUI.ItemName(each.itemID) or tostring(each.itemID)
            row.name:SetText(ns.Items:ColorName(name, each.itemID) or name)
            local all = ns.KeepHere.IsAll(status.count)
            row.keep:SetText(all and L["All"] or tostring(status.count))
            row.have:SetText(tostring(status.have))
            if status.short > 0 then
                row.status:SetText(L.Format("Short %d", status.short))
                row.status:SetTextColor(Theme.Unpack("warn"))
                row.tip = L.Format("Your characters need %d more.", status.short)
            else
                row.status:SetText(L["Kept"])
                row.status:SetTextColor(Theme.Unpack("good"))
                row.tip = all and L["Your characters keep every one."] or L["Your characters have enough."]
            end
            local height = TextHeight(row.name, ACROSS_ROW)
            row:SetHeight(height)
            row:ClearAllPoints()
            row:SetPoint("TOPLEFT", list, "TOPLEFT", 0, -y)
            row:Show()
            y = y + height
            if row.open then
                for _, holder in ipairs(status.holders) do
                    lineCount = lineCount + 1
                    local line = AcrossLine(list, lineCount)
                    local who = holder.name ~= "" and holder.name or (UnitName and UnitName("player") or "")
                    line.name:SetText(holder.isCurrent and L.Format("%s (you)", who) or who)
                    line.where:SetText(SettingsUI.AcrossWhere(holder))
                    local lineHeight = math.max(TextHeight(line.name, ACROSS_LINE),
                        TextHeight(line.where, ACROSS_LINE))
                    line:SetHeight(lineHeight)
                    line:ClearAllPoints()
                    line:SetPoint("TOPLEFT", list, "TOPLEFT", 0, -y)
                    line:Show()
                    y = y + lineHeight
                end
            end
        end
    end
    for i = rowCount + 1, #list.rows do list.rows[i]:Hide() end
    for i = lineCount + 1, #list.lines do list.lines[i]:Hide() end
    list.empty:SetShown(rowCount == 0)
    if rowCount == 0 then y = y + ACROSS_ROW end

    local height = math.ceil(y + 2)
    if list.fixedHeight ~= height then
        list.fixedHeight = height
        list:SetHeight(height)
        if self.pages and self.pages.fitted then self.pages:Fit() end
    end
end

--------------------------------------------------------------------------------
-- Mail rules: one list of every mail rule (a player asked for several, the
-- owner said build it from a mockup, 2026-11-12). Logic/MailRules.lua.
--------------------------------------------------------------------------------

local RULE_ROW = 22
local RULE_HEADER = 18

--- The rule list's columns for a list `width` wide: where ITEM OR KIND,
--- GOES TO and FROM start and how wide each is, so none runs into the next.
function SettingsUI.RuleColumns(width)
    width = math.max(COLUMN_WIDTH, tonumber(width) or COLUMN_WIDTH)
    local room = width - 16 - 12
    local name = math.floor(room * 0.42)
    local to = math.floor(room * 0.34)
    return { nameLeft = 8, name = name, toLeft = 8 + name + 6, to = to, from = room - name - to }
end

-- The sort a heading picked and whether kinds show, for this session only.
SettingsUI.ruleSort = nil
SettingsUI.ruleSortDown = false
SettingsUI.ruleKinds = false

--- What a rule's first column says: the item (in its colour) or the name.
function SettingsUI.RuleName(row)
    if row.kind == "item" or row.kind == "learned" then
        local name = ns.KeepAcrossUI and ns.KeepAcrossUI.ItemName(row.itemID) or tostring(row.itemID)
        return name, ns.Items:ColorName(name, row.itemID) or name
    end
    local name = row.name or ""
    return name, name
end

--- The rules in the order the headings ask: as Butler gathers them, or by
--- item, name or where it came from. A third click goes back.
function SettingsUI.SortedRules(rows)
    local by = SettingsUI.ruleSort
    if not by then return rows end
    local down = SettingsUI.ruleSortDown
    local function Key(row)
        if by == "to" then return (row.to or ""):lower() end
        if by == "from" then return (row.from or ""):lower() end
        return (SettingsUI.RuleName(row)):lower()
    end
    local keyed = {}
    for index, row in ipairs(rows) do keyed[index] = { row = row, key = Key(row), at = index } end
    table.sort(keyed, function(a, b)
        if a.key == b.key then return a.at < b.at end
        if down then return a.key > b.key end
        return a.key < b.key
    end)
    local sorted = {}
    for index, each in ipairs(keyed) do sorted[index] = each.row end
    return sorted
end

--- A click on a heading: sort by it, again to turn it round, a third time
--- back to the usual order.
function SettingsUI:SortRules(by)
    if SettingsUI.ruleSort ~= by then
        SettingsUI.ruleSort, SettingsUI.ruleSortDown = by, false
    elseif not SettingsUI.ruleSortDown then
        SettingsUI.ruleSortDown = true
    else
        SettingsUI.ruleSort, SettingsUI.ruleSortDown = nil, false
    end
    self:SyncMailRules()
end

--- Change who a rule goes to: the item menu's mail page at the mouse.
function SettingsUI.ChangeRule(row)
    if not (row and ns.UI and ns.UI.ShowMailMenuFor) then return end
    ns.UI:ShowMailMenuFor({ mailRule = row, itemID = row.itemID, name = (SettingsUI.RuleName(row)),
        fromSettings = true })
end

--- Add Rule: the item on the cursor, else ask for one, then who it goes to.
function SettingsUI.AddRule()
    if not (ns.UI and ns.UI.ShowMailMenuFor) then return end
    local itemID = ns.KeepAcrossUI and ns.KeepAcrossUI.Cursor()
    if itemID then
        if ClearCursor then pcall(ClearCursor) end
        ns.UI:ShowMailMenuFor({ itemID = itemID, name = ns.KeepAcrossUI.ItemName(itemID), fromSettings = true })
    else
        ns.UI:ShowMailMenuFor({ askItem = true, fromSettings = true })
    end
end

--- The Item or Kind, Goes To and From headings, each a sort button.
function SettingsUI.BuildRuleHeader(list)
    list.heads = {}
    local function Heading(by, text, left, width, justify)
        local head = CreateFrame("Button", nil, list)
        head:SetHeight(RULE_HEADER)
        head.label = Theme.CreateLabel(head, "tiny", "heading", justify)
        head.label:SetAllPoints()
        head.text = text
        head.label:SetText(text)
        if justify == "RIGHT" then
            head:SetPoint("TOPRIGHT", list, "TOPRIGHT", -8, 0)
        else
            head:SetPoint("TOPLEFT", list, "TOPLEFT", left, 0)
        end
        head:SetWidth(width)
        head:SetScript("OnClick", function() SettingsUI:SortRules(by) end)
        head:SetScript("OnEnter", function(self) self.label:SetTextColor(Theme.Unpack("accentHi")) end)
        head:SetScript("OnLeave", function(self) self.label:SetTextColor(Theme.Unpack("heading")) end)
        list.heads[by] = head
    end
    local columns = SettingsUI.RuleColumns(list:GetWidth())
    Heading("item", L["Item or Kind"], columns.nameLeft, columns.name)
    Heading("to", L["Goes To"], columns.toLeft, columns.to)
    Heading("from", L["From"], 0, columns.from, "RIGHT")
    list.rows = {}
    list.empty = Theme.CreateLabel(list, "small", "dim")
    list.empty:SetPoint("TOPLEFT", 8, -(RULE_HEADER + 4))
    list.empty:SetText(L["No mail rules yet"])
end

--- A rule's row: dark glass, the item or kind, who it goes to and where the
--- rule lives.
local function RuleRow(list, index)
    local row = list.rows[index]
    if row then return row end
    local columns = SettingsUI.RuleColumns(list:GetWidth())
    row = CreateFrame("Button", nil, list)
    row:SetWidth(math.max(COLUMN_WIDTH, tonumber(list:GetWidth()) or COLUMN_WIDTH))
    row:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    row.fill = Theme.Fill(row, "glass")
    row.line = row:CreateTexture(nil, "BORDER")
    row.line:SetPoint("BOTTOMLEFT")
    row.line:SetPoint("BOTTOMRIGHT")
    row.line:SetHeight(1)
    row.line:SetColorTexture(Theme.Unpack("border", 0.6))
    row.edge = row:CreateTexture(nil, "ARTWORK")
    row.edge:SetPoint("TOPLEFT")
    row.edge:SetPoint("BOTTOMLEFT")
    row.edge:SetWidth(2)
    row.edge:SetColorTexture(Theme.Unpack("accentHi"))
    row.edge:Hide()
    row.name = Theme.CreateLabel(row, "normal", "text")
    row.name:SetPoint("LEFT", columns.nameLeft, 0)
    row.name:SetWidth(columns.name)
    row.name:SetWordWrap(true)
    row.to = Theme.CreateLabel(row, "normal", "text")
    row.to:SetPoint("LEFT", columns.toLeft, 0)
    row.to:SetWidth(columns.to)
    row.to:SetWordWrap(true)
    row.from = Theme.CreateLabel(row, "small", "muted", "RIGHT")
    row.from:SetPoint("RIGHT", -8, 0)
    row.from:SetWidth(columns.from)
    row.from:SetWordWrap(true)
    row:SetScript("OnClick", function(self, button)
        local rule = self.rule
        if not rule then return end
        if button == "RightButton" and ns.RowMenu then
            ns.RowMenu:Open({
                { text = L["Change"], run = function() SettingsUI.ChangeRule(rule) end },
                { text = L["Remove"], run = function()
                    ns.MailRules:Remove(rule)
                    SettingsUI:SyncMailRules()
                end },
            }, { title = self.shown })
            return
        end
        SettingsUI.ChangeRule(rule)
    end)
    row:SetScript("OnEnter", function(self)
        self.fill:SetColorTexture(Theme.Unpack("glassHover"))
        self.edge:Show()
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(self.shown or "", Theme.Unpack("accentHi"))
        if self.notOwn then
            GameTooltip:AddLine(L["This isn't one of your characters."], Theme.Unpack("warn"))
        end
        GameTooltip:AddLine(L["Click to change who gets it. Right-click for more."], Theme.Unpack("dim"))
        GameTooltip:Show()
    end)
    row:SetScript("OnLeave", function(self)
        self.fill:SetColorTexture(Theme.Unpack(self.band))
        self.edge:Hide()
        GameTooltip:Hide()
    end)
    list.rows[index] = row
    return row
end

--- The characters that can get level up materials and recipes: the ones
--- on this realm and side, never the one playing or another account's,
--- each { key, name, professions } from Tradeskills' Holdings.
function SettingsUI.AltsToSend()
    local list = {}
    if not ns.Errands then return list end
    local holdings, me = ns.Errands:Holdings()
    if type(holdings) ~= "table" then return list end
    for _, entry in ipairs(holdings) do
        local mine = ns.Errands.Mine and ns.Errands.Mine(entry)
        local name = type(entry.short) == "string" and entry.short or entry.name
        if not mine and entry.linked == nil and type(entry.key) == "string" and type(name) == "string"
            and ns.Everyone.SameSide(entry, me) then
            local skills = {}
            for _, profession in ipairs(type(entry.professions) == "table" and entry.professions or {}) do
                if type(profession) == "table" and type(profession.name) == "string" then
                    skills[#skills + 1] = ("%s %d"):format(profession.name, tonumber(profession.skill) or 0)
                end
            end
            list[#list + 1] = { key = entry.key, name = name, professions = table.concat(skills, ", ") }
        end
    end
    table.sort(list, function(a, b) return a.name < b.name end)
    return list
end

local ALT_ROW = 22

--- One row of Characters That Get Them, made once and kept.
local function AltSendRow(list, index)
    local row = list.rows[index]
    if row then return row end
    row = CreateFrame("Frame", nil, list)
    row:SetSize(COLUMN_WIDTH, ALT_ROW)
    row.fill = Theme.Fill(row, "glass")
    row.line = row:CreateTexture(nil, "BORDER")
    row.line:SetPoint("BOTTOMLEFT")
    row.line:SetPoint("BOTTOMRIGHT")
    row.line:SetHeight(1)
    row.line:SetColorTexture(Theme.Unpack("border", 0.6))
    row.edge = row:CreateTexture(nil, "ARTWORK")
    row.edge:SetPoint("TOPLEFT")
    row.edge:SetPoint("BOTTOMLEFT")
    row.edge:SetWidth(2)
    row.edge:SetColorTexture(Theme.Unpack("accentHi"))
    row.edge:Hide()
    row.check = Widgets.CreateSwitch(row, "", function(checked)
        if row.key then ns.Verdicts:LeaveOut(row.key, not checked) end
        SettingsUI:SyncAltsOut()
    end)
    row.check:SetPoint("TOPLEFT", 8, -2)
    -- The whole row is the box, so the mouse lights the row it is on.
    row.check:HookScript("OnEnter", function()
        row.fill:SetColorTexture(Theme.Unpack("glassHover"))
        row.edge:Show()
    end)
    row.check:HookScript("OnLeave", function()
        row.fill:SetColorTexture(Theme.Unpack(row.band or "glass"))
        row.edge:Hide()
    end)
    row.skills = Theme.CreateLabel(row, "small", "muted", "RIGHT")
    list.rows[index] = row
    return row
end

--- Characters That Get Them: a ticked row for each character Butler can
--- send to, unticked when left out. Only drawn while Settings shows.
function SettingsUI:SyncAltsOut()
    local controls = self.controls
    local list = controls and controls.altsList
    if not list then return end
    local alts = SettingsUI.AltsToSend()
    local out = ns.Verdicts:AltsLeftOut()
    local y = 0
    for index, alt in ipairs(alts) do
        local row = AltSendRow(list, index)
        row.key = alt.key
        row.band = (index % 2 == 0) and "glassAlt" or "glass"
        row.fill:SetColorTexture(Theme.Unpack(row.band))
        row.check.label:SetText(alt.name)
        row.check:SetWidth(COLUMN_WIDTH - 16)
        row.check:SetChecked(not out[alt.key])
        row.check.label:SetTextColor(Theme.Unpack(out[alt.key] and "dim" or "text"))
        row.skills:SetText(alt.professions)
        local height, twoLines = SettingsUI.PlaceDetail(row, alt.name, row.skills, 8, ALT_ROW)
        row.twoLines = twoLines
        row:SetHeight(height)
        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", list, "TOPLEFT", 0, -y)
        row:Show()
        y = y + height
    end
    for i = #alts + 1, #list.rows do list.rows[i]:Hide() end
    local height = math.max(2, y)
    if list.fixedHeight ~= height then
        list.fixedHeight = height
        list:SetHeight(height)
        if self.pages and self.pages.fitted then self.pages:Fit() end
    end
end

--- Mail rules: a row a rule, the headings' sort and the count. Only drawn
--- while Settings shows.
function SettingsUI:SyncMailRules()
    local controls = self.controls
    local list = controls and controls.ruleList
    if not (list and ns.MailRules) then return end
    if controls.ruleKinds and controls.ruleKinds.SetText then
        controls.ruleKinds:SetText(SettingsUI.ruleKinds and L["Hide Kinds"] or L["Show Kinds"])
    end
    local rows = SettingsUI.SortedRules(ns.MailRules:All(SettingsUI.ruleKinds))
    local n = #rows
    controls.ruleCount:SetText(n == 1 and L.Format("%d rule", n) or L.Format("%d rules", n))
    for by, head in pairs(list.heads) do
        local arrow = ""
        if SettingsUI.ruleSort == by then arrow = SettingsUI.ruleSortDown and " v" or " ^" end
        head.label:SetText(head.text .. arrow)
    end
    if self.frame and self.frame.IsShown and not self.frame:IsShown() then
        list.stale = true
        return
    end
    list.stale = nil

    local y = RULE_HEADER
    for index, rule in ipairs(rows) do
        local row = RuleRow(list, index)
        row.rule = rule
        row.band = (index % 2 == 0) and "glassAlt" or "glass"
        row.fill:SetColorTexture(Theme.Unpack(row.band))
        local plain, colored = SettingsUI.RuleName(rule)
        row.shown = plain
        row.name:SetText(colored)
        row.to:SetText(rule.to or "")
        row.notOwn = not ns.MailRules.IsOwn(rule.to)
        row.to:SetTextColor(Theme.Unpack(row.notOwn and "warn" or "text"))
        row.from:SetText(rule.from or "")
        local height = math.max(TextHeight(row.name, RULE_ROW), TextHeight(row.to, RULE_ROW),
            TextHeight(row.from, RULE_ROW))
        row:SetHeight(height)
        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", list, "TOPLEFT", 0, -y)
        row:Show()
        y = y + height
    end
    for i = n + 1, #list.rows do list.rows[i]:Hide() end
    list.empty:SetShown(n == 0)
    if n == 0 then y = y + RULE_ROW end

    local height = math.ceil(y + 2)
    if list.fixedHeight ~= height then
        list.fixedHeight = height
        list:SetHeight(height)
        if self.pages and self.pages.fitted then self.pages:Fit() end
    end
end

--- The bank alt page: who, when, which list and the kinds, as saved.
function SettingsUI:SyncBankAlt()
    local controls = self.controls
    if not (controls and controls.bankAltPick) then return end
    local BankAlt = ns.BankAlt
    local picked = BankAlt:Name()
    local names, seen = { L["Nobody"] }, {}
    local playing = ns.Errands:PlayingName()
    for _, name in ipairs(ns.Errands:Characters()) do seen[name] = true end
    if playing then seen[playing] = true end
    if picked then seen[picked] = true end
    local sorted = {}
    for name in pairs(seen) do sorted[#sorted + 1] = name end
    table.sort(sorted)
    for _, name in ipairs(sorted) do names[#names + 1] = name end
    controls.bankAltPick:SetNames(names)
    controls.bankAltPick:Select(picked)
    controls.bankAltPick.text:SetTextColor(Theme.Unpack((picked and not BankAlt:IsKnown(picked)) and "warn" or "text"))

    local lists = { L["None"] }
    for _, name in ipairs(BankAlt:ListNames()) do lists[#lists + 1] = name end
    local list = BankAlt:ListName()
    local known = false
    for _, name in ipairs(lists) do known = known or name == list end
    if list and not known then lists[#lists + 1] = list end
    controls.bankAltList:SetNames(lists)
    controls.bankAltList:Select(list)

    for index, when in ipairs(BankAlt.WHEN) do
        if when == BankAlt:When() then controls.bankAltWhen:SetValue(index, true) end
    end
    for key, box in pairs(controls.bankAltKinds) do box:SetChecked(BankAlt:KindOn(key)) end
    for key, kindPicker in pairs(controls.bankAltKindTo or {}) do
        local to = BankAlt:KindTo(key)
        local choices = { L["Bank Alt"] }
        local listed = false
        for _, name in ipairs(ns.Errands:Characters()) do
            choices[#choices + 1] = name
            listed = listed or name == to
        end
        table.sort(choices, function(a, b)
            if a == L["Bank Alt"] then return b ~= a end
            if b == L["Bank Alt"] then return false end
            return a < b
        end)
        if to and not listed then table.insert(choices, 2, to) end
        choices[#choices + 1] = L["Type a Name..."]
        kindPicker:SetNames(choices)
        kindPicker:Select(to)
        kindPicker.text:SetTextColor(Theme.Unpack((to and not BankAlt:IsKnown(to)) and "warn" or "text"))
    end
    if controls.bankAltAuctions then controls.bankAltAuctions:SetChecked(BankAlt:AuctionsOn()) end
    if controls.bankAltFullStacks then controls.bankAltFullStacks:SetChecked(BankAlt:FullStacksOn()) end
    if controls.bankAltStore then controls.bankAltStore:SetChecked(BankAlt:StoreOn()) end
end

--- The Tradeskills list picked on the Lists page: { name, id, items }, or
--- nil when there are none.
function SettingsUI:PickedList()
    local controls = self.controls
    local lists = self.listsState or {}
    return controls and controls.listsPick and lists[controls.listsPick.index] or nil
end

--- The Lists page: the player's Tradeskills lists, and the picked one's
--- Mail To and Keep Here as saved.
function SettingsUI:SyncLists()
    local controls = self.controls
    if not (controls and controls.listsPick and ns.ListRules) then return end
    local lists = {}
    for _, list in ipairs(ns.ListRules:Lists(true)) do
        if list.id ~= nil then lists[#lists + 1] = list end
    end
    self.listsState = lists
    local names = {}
    for _, list in ipairs(lists) do names[#names + 1] = list.name end
    controls.listsPick:SetNames(names)
    if #names == 0 then controls.listsPick.text:SetText(L["None"]) end

    local list = self:PickedList()
    local rule = list and ns.ListRules:Get(list.id) or {}
    local picked = rule.mailTo
    -- Never the character playing: it can't mail itself.
    local choices, seen, sorted = { L["Nobody"] }, {}, {}
    for _, name in ipairs(ns.Errands:Characters()) do
        if not seen[name] and not ns.Verdicts:IsMe(name) then
            seen[name] = true
            sorted[#sorted + 1] = name
        end
    end
    if picked and not seen[picked] then sorted[#sorted + 1] = picked end
    table.sort(sorted)
    for _, name in ipairs(sorted) do choices[#choices + 1] = name end
    controls.listsMailTo:SetNames(choices)
    controls.listsMailTo:Select(picked)
    -- Dim with no list to set it for.
    controls.listsMailTo:SetAlpha(list and 1 or 0.45)

    if not controls.listsKeep.editBox:HasFocus() then
        controls.listsKeep:SetText(rule.keep and tostring(rule.keep) or "")
        controls.listsKeep.forList = list and list.id
    end
end

--- Open Settings on the All Addons page (the one window's gear).
function SettingsUI:ShowAllAddons()
    -- The one Settings window holds the All Addons pages (2026-12-04).
    if ns.OneSettings then
        ns.OneSettings:Open("all")
        return
    end
    self:Show("all")
end

--------------------------------------------------------------------------------
-- Visibility: the one Settings window
--------------------------------------------------------------------------------

-- The old Settings pages and where each is now: Butler's own pages kept
-- their keys; Tooltips and the shared pages went to All Addons.
SettingsUI.OLD_PAGES = {
    selling = { "butler", "errands" }, general = { "butler", "panels" },
    tooltips = { "all", "tooltips" }, all = { "all" }, about = { "all", "about" },
}

--- Read the page showing again (a slash command or a sister changed a key).
function SettingsUI:Refresh()
    if ns.OneSettings and ns.OneSettings.Refresh then ns.OneSettings:Refresh() end
end

--- Is the one Settings window up?
function SettingsUI:IsShown()
    return ns.OneSettings ~= nil and ns.OneSettings:IsShown() == true
end

--- Open the one Settings window on Butler's pages, on `page` when one is
--- named (an old page name opens the page that holds its rows now).
function SettingsUI:Show(page)
    local One = ns.OneSettings
    if not One then return end
    local where = page and SettingsUI.OLD_PAGES[page]
    if where then
        One:Open(where[1], where[2])
    else
        One:Open("butler", page)
    end
    if ns.Errands then ns.Errands:TellTradeskills() end
end

function SettingsUI:Hide()
    if ns.OneSettings then ns.OneSettings:Hide() end
end

function SettingsUI:Toggle()
    if self:IsShown() then self:Hide() else self:Show() end
end

--- Turn "All Addons in One Window:" on or off in every loaded addon. The
--- Butler window moves to or from the one window when it next opens.
function SettingsUI:SetOneWindow(on)
    local One = ns.ButlerTabs and ns.ButlerTabs.One()
    if not One then return end
    One.SetOn(on)
end

--------------------------------------------------------------------------------
-- The game's own AddOns options list
--
-- As in Farmer: a small launcher under Options > AddOns rather than this page
-- squeezed into Blizzard's frame. Every call is guarded, because a missing
-- options entry is no reason for the addon to fail to load.
--------------------------------------------------------------------------------

function SettingsUI:RegisterGameOptions()
    if self.optionsPanel then return end

    local panel = CreateFrame("Frame")
    panel.name = TITLE

    local title = Theme.CreateLabel(panel, "title", "accent")
    title:SetPoint("TOPLEFT", 16, -16)
    title:SetText(TITLE)

    local blurb = Theme.CreateLabel(panel, "normal", "text")
    blurb:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -10)
    blurb:SetText(L["Butler's settings have a window of their own."])

    local open = Widgets.CreateButton(panel, L["Open Butler settings"], function()
        -- The game's panel is left as it is: hiding a stock frame runs the
        -- game's own code as this addon and taints it (Equipment's Edit
        -- Mode error, 2026-10-10). Butler's window is top level in the dialog
        -- layer, so it comes up over the panel.
        SettingsUI:Show()
    end, { width = 190, height = 24 })
    open:SetPoint("TOPLEFT", blurb, "BOTTOMLEFT", 0, -14)

    local hint = Theme.CreateLabel(panel, "small", "muted")
    hint:SetPoint("TOPLEFT", open, "BOTTOMLEFT", 0, -10)
    hint:SetText(L["Or type /bbutler settings, or click the minimap button."])

    self.optionsPanel = panel

    local registered = false

    if Settings and Settings.RegisterCanvasLayoutCategory and Settings.RegisterAddOnCategory then
        registered = pcall(function()
            local category = Settings.RegisterCanvasLayoutCategory(panel, TITLE)
            Settings.RegisterAddOnCategory(category)
            SettingsUI.optionsCategory = category
        end)
    end

    -- The older options API, in case this client still has it instead.
    if not registered and type(InterfaceOptions_AddCategory) == "function" then
        registered = pcall(InterfaceOptions_AddCategory, panel)
    end

    if not registered then
        ns.Debug("no game options panel to register with; /bbutler settings still works")
    end

    return registered
end

function SettingsUI:OnEnable()
    self:SayRestored()
    local ok, err = pcall(self.RegisterGameOptions, self)
    if not ok then
        ns.Debug("could not add Butler to the game's options:", tostring(err))
    end
end

ns.RegisterCommand("settings", L["open the settings window"], function()
    SettingsUI:Toggle()
end)

-- Common names for the same thing, so a guess works. Kept out of the help
-- list, which would otherwise print the same line three times.
-- Mute All Sounds: kept in this addon's own save as muteSounds and
-- muteSoundsAt (never rename them) and told to every sister.
function SettingsUI:SetMuteSounds(on)
    on = on and true or false
    local at = ns.SharedChoices and ns.SharedChoices:SetMute(on) or nil
    if ns.db then
        ns.db.muteSounds = on
        ns.db.muteSoundsAt = at
    end
    pcall(self.Refresh, self)
end

ns.RegisterCommand("mute", L["turn every Blackthornes sound off or back on (on/off)"], function(arg)
    arg = ((arg or ""):match("^%s*(.-)%s*$") or ""):lower()
    local on
    if arg == "on" then on = true
    elseif arg == "off" then on = false
    else on = not (ns.Muted and ns.Muted()) end
    SettingsUI:SetMuteSounds(on)
    ns.Print(on and L["All Blackthornes sounds are off. /bbutler mute off turns them back on."]
        or L["Blackthornes sounds are back on."])
end)

ns.commands.options = ns.commands.settings
ns.commands.config = ns.commands.settings

--------------------------------------------------------------------------------
-- Choices every Blackthornes addon shares (UI/SharedChoices.lua): a change
-- made in a sister is written here the way this addon writes it itself.
--------------------------------------------------------------------------------

if ns.SharedChoices then
    local function WriteShared(choice, value)
        if not ns.db then return end
        if choice == "textSize" then
            if ns.Theme.TEXT_STEPS and ns.Theme.TEXT_STEPS[value] then ns.db.textSize = value end
        elseif choice == "windowStyle" then
            if value == "glass" or value == "titanforged" or value == "blizzard" then ns.db.windowStyle = value end
        elseif choice == "effects" then
            if value == "full" or value == "subtle" or value == "off" then ns.Motion.SetLevel(value) end
        elseif choice == "useTomTom" then
            if ns.TomTom then ns.TomTom:SetOn(value and true or false) end
        elseif choice == "arrowBy" then
            if ns.Polestar then ns.Polestar:SetBy(value) end
        elseif choice == "arrowRoute" then
            if ns.Travel then ns.Travel:SetOn(value and true or false) end
        elseif choice == "arrowTeleports" then
            if ns.Travel and ns.Travel.SetTeleports then ns.Travel:SetTeleports(value and true or false) end
        elseif choice == "arrowDanger" then
            if ns.Travel and ns.Travel.SetDanger then ns.Travel:SetDanger(value and true or false) end
        elseif choice == "arrowTrail" then
            if ns.Travel and ns.Travel.SetTrail then ns.Travel:SetTrail(value and true or false) end
        elseif choice == "arrowCorpse" then
            if ns.Travel and ns.Travel.SetCorpse then ns.Travel:SetCorpse(value and true or false) end
        elseif choice == "arrowSize" then
            if ns.WayArrowUI then ns.WayArrowUI:SetSize(value) end
        elseif choice == "muteSounds" then
            ns.db.muteSounds = value and true or false
            ns.db.muteSoundsAt = ns.SharedChoices.board.mute.at
        end
        if ns.SettingsUI and ns.SettingsUI.Refresh then pcall(ns.SettingsUI.Refresh, ns.SettingsUI) end
    end
    SettingsUI.WriteShared = WriteShared
    ns.SharedChoices:Join("Butler", WriteShared, function()
        if not ns.db then return nil end
        return ns.db.muteSounds == true, ns.db.muteSoundsAt
    end)
end

ns.RegisterCommand("windows", L["put every Blackthornes window back where it started (reset)"], function(arg)
    arg = ((arg or ""):match("^%s*(.-)%s*$") or ""):lower()
    if arg == "reset" then
        SettingsUI:ResetAllWindows()
    else
        ns.Print(L["Type /bbutler windows reset to put every window back in its first spot."])
    end
end)

-- Kept folded through a /reload, its round button opens it (UI/FoldWindow.lua).
if ns.FoldWindow and ns.FoldWindow.Opener then
    ns.FoldWindow:Opener("Settings", { open = function() SettingsUI:Show() end })
end

--------------------------------------------------------------------------------
-- The one Settings window (UI/OneSettings.lua, 2026-12-04): Butler's
-- rows on the All Addons pages, built with that window's kit. They write
-- the same saved keys as the old pages.
--------------------------------------------------------------------------------

local function TooltipLines()
    return {
        { key = "whoHas", text = L["Who Has It"],
            hover = L["Tooltips list which characters have the item. Needs Blackthornes Tradeskills."],
            isOn = function() return ns.db.whoHas ~= false end,
            setOn = function(on) if ns.WhoHas then ns.WhoHas:SetEnabled(on) end end },
        { key = "verdictTip", text = L["Butler"],
            hover = L["The last tooltip line says what Butler would do with it."],
            isOn = function() return ns.db.verdictTip ~= false end,
            setOn = function(on) if ns.VerdictTip then ns.VerdictTip:SetEnabled(on) end end },
        { key = "vendorPrice", text = L["Vendor Price"],
            isOn = function() return ns.db.vendorPrice ~= false end,
            setOn = function(on) if ns.VendorPrices then ns.VendorPrices:SetEnabled(on) end end },
    }
end

SettingsUI.OneSettingsParts = {
    tooltips = function(kit)
        local Shift = ns.TooltipShift
        local lines = TooltipLines()
        local function Mode()
            local mode = Shift.OFF
            for _, line in ipairs(lines) do mode = math.max(mode, Shift:Mode(line.isOn(), line.key)) end
            return mode
        end
        -- One Off, Shift or Always for every line; Shift or Always brings
        -- back every line when none is on.
        kit:Pick(L["Tooltip Lines:"], nil, {
            { text = Shift.NAMES[0], value = 0 }, { text = Shift.NAMES[1], value = 1 }, { text = Shift.NAMES[2], value = 2 },
        }, Mode, function(mode)
            local any = false
            for _, line in ipairs(lines) do any = any or line.isOn() end
            for _, line in ipairs(lines) do
                if mode == Shift.OFF or line.isOn() or not any then
                    Shift:Apply(mode, line.key, line.isOn(), line.setOn)
                end
            end
            kit:Sync()
        end)

        -- A chip for each line, and Craft Details, under that row.
        local holder = CreateFrame("Frame", nil, kit.content)
        holder:SetSize(kit.width, 28)
        local chips = {}
        for _, line in ipairs(lines) do
            local chip = Widgets.CreateToggleChip(holder, line.text, function(checked)
                local mode = Mode()
                if checked then
                    Shift:Apply(mode == Shift.SHIFT and Shift.SHIFT or Shift.ALWAYS, line.key, line.isOn(), line.setOn)
                else
                    Shift:Apply(Shift.OFF, line.key, line.isOn(), line.setOn)
                end
                kit:Sync()
            end, line.isOn())
            if line.hover then SettingsUI.Hover(chip, line.hover) end
            kit:OnSync(function() chip:SetChecked(line.isOn()) end)
            chips[#chips + 1] = chip
        end
        local details = Widgets.CreateToggleChip(holder, L["Craft Details"], function(checked)
            if ns.VerdictTip then ns.VerdictTip:SetDetails(checked) end
        end, false)
        kit:OnSync(function() details:SetChecked(ns.VerdictTip ~= nil and ns.VerdictTip:DetailsOn()) end)
        chips[#chips + 1] = details
        Widgets.PlaceChips(holder, chips, 12, -4, 8)
        holder.chips = chips
        kit:Custom(holder, 28)

        kit:Switch(L["Butler Beside Item Name:"], nil,
            function() return ns.VerdictTip ~= nil and ns.VerdictTip:TopOn() end,
            function(on)
                if ns.VerdictTip then ns.VerdictTip:SetTop(on) else ns.db.verdictTop = on end
            end)
    end,
}

if ns.OneSettings and SettingsUI.WriteShared then
    ns.OneSettings:Join("butler", {
        name = "Butler",
        order = 5,
        icon = [[Interface\Icons\INV_Misc_Bag_08]],
        db = function() return ns.db end,
        -- Butler keeps its window size and arrow size its own way.
        get = function(choice)
            if not ns.db then return nil end
            if choice == "windowScale" then return math.floor((ns.db.windowScale or 1) * 100 + 0.5) end
            if choice == "arrowSize" then return ns.db.wayArrowSize or 100 end
            return ns.db[choice]
        end,
        write = SettingsUI.WriteShared,
        set = function(choice, value)
            if not ns.db then return end
            if choice == "windowScale" then
                ns.UI:SetWindowScale(value / 100)
            elseif choice == "oneWindow" then
                SettingsUI:SetOneWindow(value == true)
            elseif choice == "resetWindows" then
                SettingsUI:ResetAllWindows()
            end
        end,
        restore = function() SettingsUI:RestoreDefaults() end,
        restoreReloads = true,
        restoreLabel = L["Butler Settings:"],
        restoreHover = L["Puts Butler's settings back to how they started. Your keep and sell lists and your characters stay."],
        parts = SettingsUI.OneSettingsParts,
        pages = ns.OnePages and ns.OnePages.PAGES,
        page = function(pageKey, kit) if ns.OnePages then ns.OnePages.Build(pageKey, kit) end end,
    })
end
