-- Blackthornes Butler -- UI/QuickSetup.lua
-- Set Up Butler: three choices on first open (the owner said build it,
-- 2026-11-26, from a mockup).
--
-- A card shown once, the first time Butler's window opens on an account
-- where none of these is set yet:
--
--   1. Bank Alt          `bankAlt` (Logic/BankAlt.lua)
--   2. Disenchanter      Tradeskills' Mail page box, through its
--                        Butler:Disenchanter() and SetDisenchanter(name)
--   3. Where Butler      `openAtVendor`, `openAtMailbox`, `openAtBank` and
--      Shows Up          `placeBar` (the Butler bar)
--
-- It writes only those existing settings, and only on Confirm. Later or
-- the close gem shuts it for good. `quickSetupShown` (account wide, never
-- rename it) is set the moment it shows, so it never comes back, not even
-- after a reload. A player who set any of the choices before never sees
-- it. The name lists hold only the player's characters on this realm and
-- side (`Errands:Characters`), never the one playing, and every name is
-- asked `Errands:IsMe` again right before it is written.

local _, ns = ...
local L = ns.L

local QuickSetup = ns.NewModule("QuickSetup")

local Theme = ns.Theme
local Widgets = ns.Widgets

QuickSetup.WIDTH = 700
local PAD = 18
local GAP = 10
local TOP = 34          -- under the title plate
local INTRO = 26
-- In glass the window's name, "Set Up Butler", says what the line under it
-- said, so the line goes and a gold line sits under the top row, as in the
-- other windows, with RULE_ROOM of space before the columns.
local RULE_ROOM = 12
local function IntroRoom()
    if ns.ButlerGlass and ns.ButlerGlass.On() then return RULE_ROOM end
    return INTRO
end
local LINE = 22         -- one line of ticks
local CONTROL_Y = -28   -- where a column's drop-down or switches start

local function Field(object, key)
    if type(object) ~= "table" then return nil end
    local ok, value = pcall(function() return object[key] end)
    if ok then return value end
    return nil
end

local function Text(value)
    if type(value) ~= "string" then return nil end
    value = value:match("^%s*(.-)%s*$")
    return value ~= "" and value or nil
end

local function InCombat()
    local fn = rawget(_G, "InCombatLockdown")
    if type(fn) ~= "function" then return false end
    local ok, fighting = pcall(fn)
    return ok and fighting and true or false
end

--------------------------------------------------------------------------------
-- What is set already
--------------------------------------------------------------------------------

--- Tradeskills' Butler table when it can read and type the disenchanter.
function QuickSetup.Tradeskills()
    local ts = ns.Sisters and ns.Sisters.Butler("ts")
    if not ts then return nil end
    if type(Field(ts, "Disenchanter")) ~= "function" or type(Field(ts, "SetDisenchanter")) ~= "function" then
        return nil
    end
    return ts
end

--- The disenchanter typed on Tradeskills' Mail page, or nil.
function QuickSetup.Disenchanter()
    local ts = QuickSetup.Tradeskills()
    if not ts then return nil end
    local ok, name = pcall(ts.Disenchanter, ts)
    return ok and Text(name) or nil
end

--- Has the player set any of the three choices already? Then the card
--- never shows. Open Butler At is set once any place is unticked (all
--- three are on until then), the Butler bar once it is ticked.
function QuickSetup:AnySet()
    local db = ns.db
    if type(db) ~= "table" then return true end
    if Text(db.bankAlt) then return true end
    if type(db.bankAltHere) == "table" and next(db.bankAltHere) ~= nil then return true end
    if type(db.bankAltKindTo) == "table" and next(db.bankAltKindTo) ~= nil then return true end
    if db.openAtVendor == false or db.openAtMailbox == false or db.openAtBank == false then return true end
    if db.placeBar == true then return true end
    if QuickSetup.Disenchanter() then return true end
    return false
end

--- Should the card come up now? Once only, and never over a fight.
function QuickSetup:Wanted()
    local db = ns.db
    if type(db) ~= "table" or db.quickSetupShown then return false end
    if InCombat() then return false end
    return not self:AnySet()
end

--- Asked each time Butler's window opens (UI:Show).
function QuickSetup:Offer()
    if self:Wanted() then self:Show() end
end

--------------------------------------------------------------------------------
-- The card
--------------------------------------------------------------------------------

--- A column: a gold heading with its hover, the control below. The line
--- under the heading is empty unless the column has to say why it can't
--- be set (no Tradeskills).
local function Column(parent, index, heading, hover)
    local width = (QuickSetup.WIDTH - PAD * 2 - GAP * 2) / 3
    local column = CreateFrame("Frame", nil, parent)
    column:SetWidth(width)
    column:SetPoint("TOPLEFT", PAD + (index - 1) * (width + GAP), -(TOP + IntroRoom()))

    column.heading = Theme.CreateLabel(column, "normal", "heading")
    column.heading:SetPoint("TOPLEFT", 0, 0)
    column.heading:SetPoint("RIGHT", column, "RIGHT", 0, 0)
    column.heading:SetWordWrap(true)
    column.heading:SetText(heading)

    -- The heading takes the mouse for its hover.
    local hit = CreateFrame("Frame", nil, column)
    hit:SetPoint("TOPLEFT", 0, 2)
    hit:SetSize(math.min(width, Theme.TextWidth("normal", heading) + 4), 18)
    hit:EnableMouse(true)
    if ns.SettingsUI and ns.SettingsUI.Hover then ns.SettingsUI.Hover(hit, hover) end
    column.headingHit = hit
    column.hover = hover

    column.line = Theme.CreateLabel(column, "small", "muted")
    column.line:SetPoint("TOPLEFT", 0, CONTROL_Y)
    column.line:SetPoint("RIGHT", column, "RIGHT", 0, 0)
    column.line:SetWordWrap(true)
    column.line:SetJustifyV("TOP")
    column.line:SetText("")

    column.inner = width
    return column
end

--- A row in a column: "Label:" on the left, its switch at the right.
local function SwitchRow(column, line, label, initial, hover)
    local row = CreateFrame("Frame", nil, column)
    row:SetHeight(LINE)
    row:SetPoint("TOPLEFT", 0, CONTROL_Y - (line - 1) * LINE)
    row:SetPoint("RIGHT", column, "RIGHT", 0, 0)
    local text = Theme.CreateLabel(row, "small", "text")
    text:SetPoint("LEFT", 0, 0)
    text:SetText(label)
    local switch = Widgets.CreateSwitch(row, nil, nil, initial)
    switch:SetPoint("LEFT", row, "LEFT", math.max(110, Theme.TextWidth("small", label) + 12), 0)
    switch.rowLabel = text
    if hover then
        row:EnableMouse(true)
        if ns.SettingsUI and ns.SettingsUI.Hover then
            ns.SettingsUI.Hover(row, hover)
            ns.SettingsUI.Hover(switch, hover)
        end
    end
    switch.hover = hover
    return switch
end

--- A drop-down of None and the player's characters on this realm and side.
local function NamePicker(column)
    local picker = Widgets.CreateDropdown(column, {}, nil, { width = 150 })
    picker:SetPoint("TOPLEFT", 0, CONTROL_Y)
    function picker:Fill(names)
        local options = { { text = L["None"], value = "" } }
        for _, name in ipairs(names or {}) do options[#options + 1] = { text = name, value = name } end
        self.options = options
        -- As wide as the longest name, so none is cut short.
        self:SetWidth(Widgets.DropdownWidth(options, 150))
        self:SetValue("")
    end
    return picker
end

function QuickSetup:Build()
    if self.frame then return self.frame end

    local frame = CreateFrame("Frame", "BlackthornesButlerQuickSetup", UIParent)
    frame:SetWidth(QuickSetup.WIDTH)
    -- Over Butler's window (DIALOG); its drop-down menus sit higher still.
    frame:SetFrameStrata("FULLSCREEN")
    frame:SetToplevel(true)
    frame:SetClampedToScreen(true)
    frame:EnableMouse(true)
    frame:Hide()
    Theme.Fill(frame, "window")
    if ns.Titanforged then
        local opts = {
            title = L["Set Up Butler"],
            portrait = true,
            close = function() QuickSetup:Later() end,
        }
        if ns.ButlerTabs then ns.ButlerTabs.DressOptions(opts) end
        self.trim = ns.Titanforged:Dress(frame, opts)
    else
        Theme.Border(frame, "borderLit")
    end
    -- Escape closes it as the game's own windows close.
    local special = rawget(_G, "UISpecialFrames")
    if type(special) == "table" then special[#special + 1] = "BlackthornesButlerQuickSetup" end

    local intro = Theme.CreateLabel(frame, "normal", "muted")
    intro:SetPoint("TOPLEFT", PAD, -TOP)
    intro:SetPoint("RIGHT", frame, "RIGHT", -PAD, 0)
    intro:SetJustifyH("LEFT")
    intro:SetWordWrap(true)
    intro:SetText(L["Three quick choices and Butler is ready."])
    if ns.ButlerGlass and ns.ButlerGlass.On() then
        intro:Hide()
        local rule = frame:CreateTexture(nil, "ARTWORK")
        rule:SetPoint("TOPLEFT", PAD, -(TOP + 1))
        rule:SetPoint("TOPRIGHT", -PAD, -(TOP + 1))
        rule:SetHeight(1)
        Theme.SetGradientAlpha(rule, "HORIZONTAL", "accent", 0.6, 0.05)
        self.rule = rule
    end
    self.intro = intro

    local bank = Column(frame, 1, L["Bank Alt"],
        L["The character who stores your spare cloth, herbs and ore."])
    self.bankAlt = NamePicker(bank)
    self.bankColumn = bank

    local enchanter = Column(frame, 2, L["Disenchanter"],
        L["The character who breaks greens into dust."])
    self.disenchanter = NamePicker(enchanter)
    self.enchanterColumn = enchanter

    local places = Column(frame, 3, L["Where Butler Shows Up"],
        L["Pick the full window or the slim bar."])
    self.placesColumn = places
    -- The words the Settings row "Open Butler At:" uses.
    self.atVendor = SwitchRow(places, 1, L["Vendors:"], true)
    self.atMailbox = SwitchRow(places, 2, L["Mailboxes:"], true)
    self.atBank = SwitchRow(places, 3, L["The Bank:"], true)
    self.bar = SwitchRow(places, 4, L["Slim Bar:"], false, L["Slim bar under the game's window"])
    local lines = 4

    local columnHeight = -CONTROL_Y + lines * LINE + 6
    for _, column in ipairs({ bank, enchanter, places }) do column:SetHeight(columnHeight) end

    -- Two buttons the same width, as wide as the longer label.
    local width = math.max(90, Theme.TextWidth("normal", L["Confirm"]) + 32,
        Theme.TextWidth("normal", L["Later"]) + 32)
    local confirm = Widgets.CreateButton(frame, L["Confirm"], function() QuickSetup:Confirm() end,
        { width = width, height = 24, primary = true })
    confirm:SetPoint("BOTTOMRIGHT", -PAD, PAD - 4)
    self.confirmButton = confirm
    local later = Widgets.CreateButton(frame, L["Later"], function() QuickSetup:Later() end,
        { width = width, height = 24 })
    later:SetPoint("RIGHT", confirm, "LEFT", -8, 0)
    if ns.SettingsUI and ns.SettingsUI.Hover then ns.SettingsUI.Hover(later, L["Change them any time in Settings."]) end
    self.laterHover = L["Change them any time in Settings."]
    self.laterButton = later

    frame:SetHeight(TOP + IntroRoom() + columnHeight + 24 + PAD + 14)
    frame:SetPoint("CENTER", UIParent, "CENTER", 0, 80)

    self.frame = frame
    return frame
end

--- Fill the card from what is saved now, so Confirm with nothing touched
--- writes nothing new.
function QuickSetup:Fill()
    local names = ns.Errands and ns.Errands.Characters and ns.Errands:Characters() or {}
    self.bankAlt:Fill(names)
    self.disenchanter:Fill(names)

    -- Without a Tradeskills that takes the name, the column says so and
    -- has nothing to pick.
    local ts = QuickSetup.Tradeskills()
    self.disenchanter:SetShown(ts ~= nil)
    self.enchanterColumn.line:SetText(ts and "" or L["Blackthornes Tradeskills isn't loaded."])

    local db = ns.db or {}
    self.atVendor:SetChecked(db.openAtVendor ~= false)
    self.atMailbox:SetChecked(db.openAtMailbox ~= false)
    self.atBank:SetChecked(db.openAtBank ~= false)
    self.bar:SetChecked(db.placeBar == true)
end

function QuickSetup:Show()
    if not ns.db then return end
    self:Build()
    self:Fill()
    -- Once only: marked as it shows, so a reload with it up never brings
    -- it back.
    ns.db.quickSetupShown = true
    self.frame:Show()
    self.frame:Raise()
    if ns.Motion and ns.Motion.Open then ns.Motion:Open(self.frame) end
end

function QuickSetup:IsShown()
    return self.frame ~= nil and self.frame:IsShown() == true
end

function QuickSetup:Hide()
    if self.frame then self.frame:Hide() end
end

--- Later: shut for good, nothing written.
function QuickSetup:Later()
    if ns.db then ns.db.quickSetupShown = true end
    self:Hide()
end

--- A picked name, or nil for None or the character playing.
local function Picked(picker)
    local name = Text(picker and picker:GetValue())
    if not name then return nil end
    if ns.Errands and ns.Errands.IsMe and ns.Errands:IsMe(name) then return nil end
    return name
end

--- Confirm: write the choices into the settings they already have, then
--- shut for good.
function QuickSetup:Confirm()
    local db = ns.db
    if not (db and self.frame) then return self:Hide() end
    db.quickSetupShown = true

    local bankAlt = Picked(self.bankAlt)
    if bankAlt and ns.BankAlt then ns.BankAlt:SetName(bankAlt) end

    local disenchanter = self.disenchanter:IsShown() and Picked(self.disenchanter)
    local ts = disenchanter and QuickSetup.Tradeskills()
    if ts then pcall(ts.SetDisenchanter, ts, disenchanter) end

    db.openAtVendor = self.atVendor:GetChecked()
    db.openAtMailbox = self.atMailbox:GetChecked()
    db.openAtBank = self.atBank:GetChecked()
    local bar = self.bar:GetChecked()
    if bar ~= (db.placeBar == true) then
        if ns.PlaceBar then ns.PlaceBar:SetOn(bar) else db.placeBar = bar end
    end

    -- Something to mail may have changed: judge the bags again.
    if (bankAlt or ts) and ns.Verdicts and ns.Verdicts.Changed then ns.Verdicts:Changed(true) end
    if ns.SettingsUI and ns.SettingsUI.Refresh then ns.SettingsUI:Refresh() end
    self:Hide()
end
