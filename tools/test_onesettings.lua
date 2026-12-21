-- The one Settings window (UI/OneSettings.lua, 2026-12-04): three columns,
-- the emblem, the All Addons pages, and Butler's rows there. Every row
-- writes the saved key it always has.

local env = dofile(lfs_cwd .. "/tools/testenv.lua")
local suite = env.NewSuite("onesettings")

local ns = env.Load()
for _, module in ipairs(ns.moduleOrder) do
    if module.OnEnable then module:OnEnable() end
end

local One = ns.OneSettings
suite.check("the shared file loaded", One ~= nil and One.FILE_VERSION == 9)
suite.check("Butler joined", One.hub.entries["butler"] ~= nil and One.hub.entries["butler"].name == "Butler")
suite.check("this copy draws the window", One.Drawer().api == One)

local Window = One.Window
One:Open()
suite.check("it opens on All Addons", Window.addon == "all")
suite.check("at the mockup's size", Window.frame:GetWidth() == 940 and Window.frame:GetHeight() == 580,
    tostring(Window.frame:GetWidth()) .. "x" .. tostring(Window.frame:GetHeight()))

local addonWords = {}
for _, item in ipairs(Window.addonItems) do
    if item:IsShown() ~= false then addonWords[#addonWords + 1] = item.text:GetText() end
end
suite.check("the left column lists All Addons and Butler",
    table.concat(addonWords, ",") == "All Addons,Butler", table.concat(addonWords, ","))

local pageKeys = {}
for _, item in ipairs(Window.pageItems) do pageKeys[#pageKeys + 1] = item.key end
suite.check("the All Addons pages, in order", table.concat(pageKeys, " ") == "visual panels arrows tooltips sounds whatsnew about", table.concat(pageKeys, " "))

local function Labels(addon, page)
    local content = Window:Content(addon, page)
    local list = {}
    for _, row in ipairs(content.kit.rows) do list[#list + 1] = row.label end
    return list, content
end

local function Has(list, label)
    for _, each in ipairs(list) do if each == label then return true end end
    return false
end

local function Control(addon, page, label)
    local content = Window:Content(addon, page)
    for _, row in ipairs(content.kit.rows) do
        if row.label == label then return row.frame.control end
    end
end

local panels = Labels("all", "panels")
for _, label in ipairs({ "All Addons in One Window:", "One Minimap Button:", "Window Size:", "Folded Windows:",
        "Motion:", "Window Locations:", "Butler Settings:" }) do
    suite.check("Panels has " .. label, Has(panels, label), table.concat(panels, ","))
end
local arrows = Labels("all", "arrows")
for _, label in ipairs({ "Lead Me There:", "Use Teleports:", "Walk Around Danger:",
        "Trail on Minimap:", "Lead Me to My Body:", "Arrow Size:" }) do
    suite.check("Arrows has " .. label, Has(arrows, label), table.concat(arrows, ","))
end

-- Visual Styles: Glass, Gold Frame and Game; Colors only with Gold Frame
-- (2026-12-17). A pick there answers the one-time card about glass.
do
    Window:ShowPage("all", "visual")
    local function Row(label)
        local content = Window:Content("all", "visual")
        for _, row in ipairs(content.kit.rows) do
            if row.label == label then return row.frame end
        end
    end
    local style = Row("Window Style:")
    suite.check("Window Style is on Visual Styles", style ~= nil)
    suite.check("Colors is there", Row("Colors:") ~= nil)
    local pick = style.control
    pick.choose("glass")
    suite.check("Glass writes windowStyle", ns.db.windowStyle == "glass", tostring(ns.db.windowStyle))
    suite.check("and answers the card", ns.SharedChoices:Look("glass") == "tried")
    suite.check("Colors hides with Glass", Row("Colors:"):IsShown() == false)
    pick.choose("titanforged")
    suite.check("Gold Frame writes windowStyle", ns.db.windowStyle == "titanforged")
    suite.check("and keeps the look", ns.SharedChoices:Look("glass") == "kept")
    suite.check("Colors shows with Gold Frame", Row("Colors:"):IsShown() ~= false)
    pick.choose("blizzard")
    suite.check("Game writes windowStyle", ns.db.windowStyle == "blizzard")
    suite.check("Colors hides with Game", Row("Colors:"):IsShown() == false)
    pick.choose("titanforged")
end

-- The shared rows write this addon's own saved keys.
Window:ShowPage("all", "arrows")
suite.check("without TomTom or Polestar there is no Arrow pick", not Has(Labels("all", "arrows"), "Arrow:"))
_G.TomTom = { AddWaypoint = function() return {} end, RemoveWaypoint = function() end }
for id in pairs(Window.contents) do if tostring(id):find("arrows", 1, true) then Window.contents[id] = nil end end
Window:ShowPage("all", "arrows")
local arrowBy = Control("all", "arrows", "Arrow:")
suite.check("with TomTom the Arrow pick shows", arrowBy ~= nil)
arrowBy.choose("ours")
suite.check("Arrow: Blackthornes writes arrowBy and unticks useTomTom", ns.db.arrowBy == "ours" and ns.db.useTomTom == false)
arrowBy.choose("tomtom")
suite.check("Arrow: TomTom ticks useTomTom", ns.db.arrowBy == "tomtom" and ns.db.useTomTom == true)
_G.TomTom = nil
local size = Control("all", "arrows", "Arrow Size:")
size.choose(75)
suite.check("Arrow Size writes wayArrowSize", ns.db.wayArrowSize == 75, tostring(ns.db.wayArrowSize))

Window:ShowPage("all", "sounds")
local mute = Control("all", "sounds", "Mute All Sounds:")
local wasMuted = ns.Muted and ns.Muted() == true
mute:GetScript("OnClick")(mute)
suite.check("Mute All Sounds flips the mute", (ns.Muted() == true) == not wasMuted)
mute:GetScript("OnClick")(mute)

-- Butler's tooltip lines: one Off, Shift or Always, a chip per line.
local tips = Labels("all", "tooltips")
for _, label in ipairs({ "Tooltip Lines:", "Butler Beside Item Name:" }) do
    suite.check("Tooltips has Butler's " .. label, Has(tips, label), table.concat(tips, ","))
end
Window:ShowPage("all", "tooltips")
local lines = Control("all", "tooltips", "Tooltip Lines:")
lines.choose(ns.TooltipShift.OFF)
suite.check("Tooltip Lines Off turns every line off", ns.db.whoHas == false and ns.db.verdictTip == false
    and ns.db.vendorPrice == false)
lines.choose(ns.TooltipShift.ALWAYS)
suite.check("Tooltip Lines Always brings them back", ns.db.whoHas ~= false and ns.db.verdictTip ~= false
    and ns.db.vendorPrice ~= false)
local top = Control("all", "tooltips", "Butler Beside Item Name:")
local wasTop = ns.db.verdictTop == true
top:GetScript("OnClick")(top)
suite.check("Butler Beside Item Name writes verdictTop", (ns.db.verdictTop == true) == not wasTop)

-- Window Size writes Butler's own size, kept as a fraction.
Window:ShowPage("all", "panels")
Control("all", "panels", "Window Size:"):SetValue(120)
suite.check("Window Size writes windowScale", math.abs((ns.db.windowScale or 0) - 1.2) < 0.001, tostring(ns.db.windowScale))

-- The emblem turns only while Motion is Full.
suite.check("the emblem is built", Window.emblem ~= nil and Window.emblem.ring ~= nil)
ns.Motion.SetLevel("off")
suite.check("Motion Off: the ring sits still", One.MayTurn() == false)
ns.Motion.SetLevel("full")
suite.check("Motion Full: the ring turns", One.MayTurn() == true)

-- The one window's gear opens the All Addons pages here.
Window:Hide()
ns.SettingsUI:ShowAllAddons()
suite.check("the gear opens the one Settings window", Window.frame:IsShown() ~= false and Window.addon == "all")

-- Step 4: Butler's own pages. A page is built inside a pcall, so one that
-- stops part way shows only as missing rows.
local entry = One.hub.entries["butler"]
local keys = {}
for _, page in ipairs(entry.pages or {}) do keys[#keys + 1] = page.key end
suite.check("Butler lists its six pages", table.concat(keys, " ") == "errands keep order bankalt gold panels",
    table.concat(keys, " "))
Window:PickAddon("butler")
local last = { errands = "Craft When It Pays More:", keep = "Count the Mail:", bankalt = "Store in Bank:",
    gold = "Back to Usual:", panels = "New Item Glow:" }
local onPage = {}
for _, key in ipairs(keys) do
    Window:ShowPage("butler", key)
    local rows = Labels("butler", key)
    if last[key] then
        suite.check("the " .. key .. " page builds to its last row", rows[#rows] == last[key], tostring(rows[#rows]))
    end
    for _, label in ipairs(rows) do onPage[key .. ":" .. label] = true end
end

-- Step 5: the old pages are gone. The old ways in open the one window on
-- the right page.
suite.check("the old page builder is gone", ns.SettingsUI.pages == nil and ns.SettingsPages == nil)
Window:Hide()
ns.SettingsUI:Show()
suite.check("Settings opens Butler's pages", ns.SettingsUI:IsShown() and Window.addon == "butler", tostring(Window.addon))
ns.SettingsUI:Show("general")
suite.check("the old Windows page opens Panels", Window.addon == "butler" and Window.page == "panels", tostring(Window.page))
ns.SettingsUI:Show("selling")
suite.check("the old Errands page opens Errands", Window.addon == "butler" and Window.page == "errands", tostring(Window.page))
ns.SettingsUI:Show("order")
suite.check("a page of its own opens by its key", Window.addon == "butler" and Window.page == "order", tostring(Window.page))
ns.SettingsUI:Show("tooltips")
suite.check("the old Tooltips page opens All Addons", Window.addon == "all" and Window.page == "tooltips", tostring(Window.page))
ns.SettingsUI:Hide()
suite.check("Hide closes it", not ns.SettingsUI:IsShown())
ns.HandleSlash("settings")
suite.check("/bbutler settings opens it", ns.SettingsUI:IsShown())
ns.SettingsUI:Toggle()
suite.check("Toggle closes it", not ns.SettingsUI:IsShown())
-- The Butler tab strip's Settings tab opens it too.
ns.ButlerTabs:Open("settings")
suite.check("the Settings tab opens it", ns.SettingsUI:IsShown() and Window.addon == "butler")
ns.SettingsUI:Hide()

-- The Order page draws its own board, which answers its own clicks.
local board = ns.OnePages.board
suite.check("the Order page has its own board", board ~= nil and board.board ~= nil
    and board.board ~= rawget(ns.RuleOrderUI, "board") and board.board.owner == board)

-- Greens on Your Disenchanter folds two switches into one choice.
Window:ShowPage("butler", "errands")
local greens = Control("butler", "errands", "Greens on Your Disenchanter:")
ns.db.disenchantGreens, ns.db.disenchantAnyPrice = nil, nil
greens.choose("pays")
suite.check("When It Pays writes disenchantGreens", ns.db.disenchantGreens == true and ns.db.disenchantAnyPrice == nil)
greens.choose("always")
suite.check("Always writes disenchantAnyPrice too", ns.db.disenchantGreens == true and ns.db.disenchantAnyPrice == true)
greens.choose("off")
suite.check("Off turns both off", ns.db.disenchantGreens == false and ns.db.disenchantAnyPrice == false)
Control("butler", "errands", "Auction Only Above:").choose(20)
suite.check("Auction Only Above writes the margin", ns.Verdicts:AuctionMargin() == 20, tostring(ns.Verdicts:AuctionMargin()))

-- Rows write the keys they always have.
Window:ShowPage("butler", "keep")
Control("butler", "keep", "Crates and Lockboxes:").choose("sell")
suite.check("a kind's choice writes its rule", ns.Kinds:Rule("crates") == "sell", tostring(ns.Kinds:Rule("crates")))
local crafts = Control("butler", "keep", "Don't Craft With Kept Items:")
local wasOut = ns.KeepHere:OutOfCrafts() == true
crafts:GetScript("OnClick")(crafts)
suite.check("Don't Craft With Kept Items writes its switch", (ns.KeepHere:OutOfCrafts() == true) == not wasOut)

-- A list that grows moves the rows under it down.
local copy = ns.OnePages.copy
local content = Window:Content("butler", "keep")
local function TopOf(label)
    for _, row in ipairs(content.kit.rows) do
        if row.label == label then
            local _, _, _, _, y = row.frame:GetPoint(1)
            return -(y or 0)
        end
    end
end
local before, tall = TopOf("Mail Upgrades to Alts:"), content.kit.y
local alts = copy.controls.altsList
alts.fixedHeight = alts.fixedHeight + 100
alts:SetHeight(alts.fixedHeight)
copy.pages:Fit()
suite.check("a longer list moves the rows under it", TopOf("Mail Upgrades to Alts:") == before + 100,
    tostring(before) .. " -> " .. tostring(TopOf("Mail Upgrades to Alts:")))
suite.check("and the page grows with it", content.kit.y == tall + 100, tostring(tall) .. " -> " .. tostring(content.kit.y))
suite.check("rows above it stay put", TopOf("Learn From My Picks:") ~= nil and TopOf("Learn From My Picks:") < before)

-- When says what the picked choice does.
Window:ShowPage("butler", "bankalt")
local whenRow
for _, row in ipairs(Window:Content("butler", "bankalt").kit.rows) do
    if row.label == "When:" then whenRow = row.frame end
end
whenRow.control.choose("vendor")
suite.check("When writes the bank alt's when", ns.BankAlt:When() == "vendor", tostring(ns.BankAlt:When()))
suite.check("its hover says what that choice does", whenRow.hover == "The auction house and disenchanting go first.",
    tostring(whenRow.hover))

-- Drawn by another addon's copy of the window, a list that grows on the
-- Keep page grows the scroll too, and the scroll stays where it was
-- (Discord, 2026-12-05: rows past the bottom could not be reached).
do
    table.insert(One.hub.copies, 1, { version = 999, api = { Window = Window } })
    One.Window = {}
    Window:ShowPage("butler", "keep")
    local kit = Window.shown.kit
    local list
    for _, child in ipairs({ kit.content:GetChildren() }) do
        if tonumber(rawget(child, "fixedHeight")) then list = child break end
    end
    suite.check("the Keep page has a list", list ~= nil)
    if list then
        local before = kit.y
        Window.scroll:To(30)
        list.fixedHeight = list.fixedHeight + 300
        local fit = ns.OnePages and ns.OnePages.Copy and ns.OnePages.Copy().pages.Fit
        if fit then fit() end
        suite.check("the page grows with the list", kit.y == before + 300, tostring(before) .. " " .. tostring(kit.y))
        suite.check("the scroll grows with it", Window.scroll.height == kit.y,
            tostring(Window.scroll.height) .. " " .. tostring(kit.y))
        suite.check("the scroll stays where it was", Window.scroll.offset == 30, tostring(Window.scroll.offset))
        list.fixedHeight = list.fixedHeight - 300
    end
    table.remove(One.hub.copies, 1)
    One.Window = Window
end

-- What's New: Open only opens; a second click leaves the window up.
Window:ShowPage("all", "whatsnew")
local newsButton
for _, row in ipairs(Window:Content("all", "whatsnew").kit.rows) do
    if row.label == "What's New:" then newsButton = row.frame.control end
end
local newsOwner = ns.WhatsNew.Owner()
if newsOwner.frame then newsOwner.frame:Hide() end
newsOwner.closing = nil
if newsButton then
    newsButton:GetScript("OnClick")(newsButton)
    suite.check("What's New: Open opens the window", newsOwner.frame and newsOwner.frame:IsShown())
    newsButton:GetScript("OnClick")(newsButton)
    suite.check("a second click leaves it open", newsOwner.frame:IsShown() == true and not newsOwner.closing)
else
    suite.check("the What's New Open button was found", false)
end

suite.done()
