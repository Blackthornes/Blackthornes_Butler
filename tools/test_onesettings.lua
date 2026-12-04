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
suite.check("the shared file loaded", One ~= nil and One.FILE_VERSION == 1)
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
for _, label in ipairs({ "Use TomTom:", "Lead Me There:", "Use Teleports:", "Walk Around Danger:",
        "Trail on Minimap:", "Lead Me to My Body:", "Arrow Size:" }) do
    suite.check("Arrows has " .. label, Has(arrows, label), table.concat(arrows, ","))
end

-- The shared rows write this addon's own saved keys.
Window:ShowPage("all", "arrows")
local tomtom = Control("all", "arrows", "Use TomTom:")
ns.db.useTomTom = true
Window:ShowPage("all", "arrows")
suite.check("Use TomTom reads the save", tomtom:GetChecked() == true)
tomtom:GetScript("OnClick")(tomtom)
suite.check("Use TomTom writes useTomTom", ns.db.useTomTom == false)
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
-- Nothing lost: every row of the old Tooltips page has a place here.
local moved = { ["Show Tooltip Lines:"] = "Tooltip Lines:" }
ns.HandleSlash("settings")
for _, row in ipairs(ns.SettingsUI.pages.pages.tooltips.rows) do
    local label = row.labelText
    suite.check("the old tooltips row " .. tostring(label) .. " has a place", Has(tips, moved[label] or label))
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

-- Until its own pages move in, Butler offers its own Settings.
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

-- Nothing lost: every row of the old pages has a place (the shared rows
-- and Tooltips went to All Addons in step 1).
local moved = {
    ["Auction Only If It Pays:"] = "errands:Auction Only Above:",
    ["Mail Recipes to Who Can Learn Them:"] = "errands:Mail Recipes to Alts:",
    ["Disenchant Greens Here:"] = "errands:Greens on Your Disenchanter:",
    ["Always Disenchant:"] = "errands:Greens on Your Disenchanter:",
    ["Learn From You:"] = "keep:Learn From My Picks:",
    ["Keep Level Up Materials:"] = "keep:Keep Level-Up Materials:",
    ["Send Level Up Materials to Alts:"] = "keep:Send Level-Up Materials to Alts:",
    ["Keep Kept Items Out of Crafts:"] = "keep:Don't Craft With Kept Items:",
    ["Count Bank:"] = "keep:Count the Bank:", ["Count Mail:"] = "keep:Count the Mail:",
    ["Class Training:"] = "gold:Training in Jobs:", ["Window Size:"] = "all",
    ["Use TomTom:"] = "all", ["Guide Me:"] = "all", ["Use Teleports:"] = "all", ["Walk Around Danger:"] = "all",
    ["Trail on Minimap:"] = "all", ["Lead Me to My Body:"] = "all", ["Arrow Size:"] = "all",
}
local oldPage = { selling = "errands", keep = "keep", bankalt = "bankalt", gold = "gold", general = "panels" }
ns.SettingsUI:Show()
local seen = 0
for old, new in pairs(oldPage) do
    for _, row in ipairs(ns.SettingsUI.pages.pages[old].rows or {}) do
        local label = row.labelText
        if label then
            seen = seen + 1
            local goes = moved[label]
            local ok = goes == "all" or (goes and onPage[goes]) or onPage[new .. ":" .. label]
            suite.check("the old " .. old .. " row " .. label .. " has a place", ok == true)
        end
    end
end
suite.check("the old pages had their rows", seen > 60, seen)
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

suite.done()
