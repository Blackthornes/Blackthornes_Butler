-- The settings window.
--
-- What matters is that every way in opens it, that each control changes the
-- same saved value its chat command does, and that the page shows what is
-- saved rather than what it last drew.

local env = dofile(lfs_cwd .. "/tools/testenv.lua")
local suite = env.NewSuite("settings")

local ns = env.Load()

local SettingsUI = ns.SettingsUI

-- A client with retail's Settings API, recording what is registered.
local registered = {}
_G.Settings = {
    RegisterCanvasLayoutCategory = function(panel, name) return { panel = panel, name = name } end,
    RegisterAddOnCategory = function(category) registered[#registered + 1] = category end,
}

for _, module in ipairs(ns.moduleOrder) do
    if module.OnEnable then module:OnEnable() end
end

suite.check("it is listed under the game's AddOns options",
    registered[1] and registered[1].name == "Blackthornes Butler")

-- Ways in: all open the one Settings window (UI/OneSettings.lua) on
-- Butler's pages.
ns.HandleSlash("settings")
suite.check("/bbutler settings opens it", SettingsUI:IsShown() and ns.OneSettings.Window.addon == "butler")
ns.HandleSlash("settings")
suite.check("and closes it", not SettingsUI:IsShown())
ns.HandleSlash("options")
suite.check("/bbutler options works too", SettingsUI:IsShown())
suite.check("options is not listed twice in help",
    not (function()
        for _, name in ipairs(ns.commandOrder) do
            if name == "options" or name == "config" then return true end
        end
    end)())
SettingsUI:Hide()
SettingsUI:ShowAllAddons()
suite.check("the gear opens the one Settings window on All Addons", ns.OneSettings:IsShown()
    and ns.OneSettings.Window.addon == "all")
SettingsUI:Hide()

local function Control(addon, page, label) return env.SettingsControl(ns, addon, page, label) end
local function Chip(page, text) return env.SettingsFind(ns, "butler", page, text) end
-- A money row's boxes (gold, silver, copper).
local function MoneyBox(page, label)
    local row = env.SettingsRows(ns, "butler", page)[label]
    for _, frame in ipairs(env.Descendants(row)) do
        if type(rawget(frame, "boxes")) == "table" then return frame end
    end
end

-- Debug, probe and the sell test are typed only: no row for them, and help
-- leaves them out.
local everyLabel = {}
for _, page in ipairs(ns.OneSettings.hub.entries.butler.pages) do
    for label in pairs(env.SettingsRows(ns, "butler", page.key)) do everyLabel[label] = true end
end
suite.check("there is no debug or minimap row", not everyLabel["Debug:"] and not everyLabel["Probe:"]
    and not everyLabel["Minimap Button:"])
ns.HandleSlash("debug")
suite.check("/bbutler debug turns debug on", ns.db.debug == true)
ns.HandleSlash("debug off")
suite.check("/bbutler debug off turns it off", ns.db.debug == false)
local listed = {}
for _, name in ipairs(ns.commandOrder) do listed[name] = true end
suite.check("help leaves out debug, probe and selltest", not listed.debug and not listed.probe
    and not listed.selltest)

-- The sister note (Core/SisterNote.lua), now on All Addons.
local sisters = Control("all", "whatsnew", "Sister Addons:")
suite.check("Sister Addons starts on", sisters and sisters:GetChecked())
env.Click(sisters)
suite.check("a click turns the note off", ns.db.sisterNote == false)
ns.HandleSlash("sisters")
ns.OneSettings:Refresh()
suite.check("/bbutler sisters turns it back on", ns.db.sisterNote == true and sisters:GetChecked())

-- After Updates: one pick for What's New's two saved keys.
local after = Control("all", "whatsnew", "After Updates:")
ns.WhatsNew:SetOn(true)
ns.WhatsNew:SetMotionOn(true)
ns.OneSettings:Refresh()
suite.check("After Updates reads what is saved", after:GetValue() == "motion", after:GetValue())
ns.WhatsNew:SetMotionOn(false)
ns.OneSettings:Refresh()
suite.check("motion off reads Show", after:GetValue() == "show", after:GetValue())
ns.WhatsNew:SetOn(false)
ns.OneSettings:Refresh()
suite.check("off reads Off", after:GetValue() == "off", after:GetValue())
ns.WhatsNew:SetOn(true)

-- Open at a vendor: on unless turned off, saved as the chip says.
local vendor = Chip("errands", "Vendors")
suite.check("Open at a vendor starts on", vendor and vendor:GetChecked())
env.Click(vendor)
suite.check("a click saves it off", ns.db.openAtVendor == false)
ns.HandleSlash("vendor")
ns.OneSettings:Refresh()
suite.check("/bbutler vendor turns it back on, and the chip follows",
    ns.db.openAtVendor == true and vendor:GetChecked())

-- Text Size: a pick of three words.
local size = Control("all", "visual", "Text Size:")
suite.check("Text Size picks from three words", size and size.options and #size.options == 3)
size.choose("large")
suite.check("picking Large saves it", ns.db.textSize == "large")
size.choose("normal")
suite.check("back to Normal saves it", ns.db.textSize == "normal")

do
    local picked = 0
    local picker = SettingsUI.CharacterPicker(CreateFrame("Frame"), 0, function() picked = picked + 1 end)
    suite.check("an empty picker says so", picker.text:GetText() == "No characters yet" and picker:GetName() == nil)
    picker:SetNames({ "Ana Stormwind", "Bob Wither" })
    suite.check("then shows the first whole name", picker:GetName() == "Ana Stormwind"
        and picker.text:GetText() == "Ana Stormwind")
    picker:GetScript("OnMouseDown")(picker)
    picker.entries[2]:GetScript("OnClick")()
    suite.check("a line of its menu picks that one", picker:GetName() == "Bob Wither" and picker.index == 2
        and picked == 1)
    picker:SetNames({ "Cid Hale", "Bob Wither" })
    suite.check("and the pick stays through a new list", picker:GetName() == "Bob Wither" and picked == 1)
end

-- Sell below: gold, silver and copper boxes, saved when the player leaves
-- a box or presses Enter, not on every key.
local money = MoneyBox("errands", "Sell Below:")
suite.check("Sell below starts empty (off)", money and money:GetValue() == 0 and ns.db.sellBelow == nil)
money.boxes.silver.editBox:SetText("50")
suite.check("typing alone saves nothing", ns.db.sellBelow == nil)
money.boxes.silver.editBox:GetScript("OnEnterPressed")(money.boxes.silver.editBox)
suite.check("Enter saves it in copper", ns.db.sellBelow == 5000, tostring(ns.db.sellBelow))
money.boxes.gold.editBox:SetText("1")
money.boxes.gold.editBox:GetScript("OnEditFocusLost")(money.boxes.gold.editBox)
suite.check("leaving a box saves it too", ns.db.sellBelow == 15000)
ns.HandleSlash("sellbelow 2s 5c")
ns.OneSettings:Refresh()
suite.check("/bbutler sellbelow fills the boxes", money.boxes.gold:GetText() == ""
    and money.boxes.silver:GetText() == "2" and money.boxes.copper:GetText() == "5")
ns.HandleSlash("sellbelow off")
ns.OneSettings:Refresh()
suite.check("and off empties them", money:GetValue() == 0 and ns.db.sellBelow == nil)

-- The gold fund's usual amount: the money box and /bbutler goldmin agree.
local goldBox = MoneyBox("gold", "Keep at Least:")
goldBox.boxes.gold.editBox:SetText("50")
goldBox.boxes.gold.editBox:GetScript("OnEditFocusLost")(goldBox.boxes.gold.editBox)
suite.check("Keep at least saves in copper", ns.db.goldMinimum == 500000, tostring(ns.db.goldMinimum))
ns.HandleSlash("goldmin 20g")
ns.OneSettings:Refresh()
suite.check("/bbutler goldmin fills the box", goldBox.boxes.gold:GetText() == "20")
ns.HandleSlash("goldmin off")
ns.OneSettings:Refresh()
suite.check("and off turns it off", ns.db.goldMinimum == nil and goldBox:GetValue() == 0)

-- Level-up materials and recipes for alts: off at first, the switches and
-- /bbutler levelup agree.
suite.check("Keep Level-Up Materials starts off", ns.db.keepLevelUp == false and not ns.Verdicts:KeepLevelUpOn())
env.Click(Control("butler", "keep", "Keep Level-Up Materials:"))
suite.check("a click saves it on", ns.db.keepLevelUp == true)
suite.check("Send Level-Up Materials to Alts starts off", ns.db.altLevelUp == false and not ns.Verdicts:AltLevelUpOn())
env.Click(Control("butler", "keep", "Send Level-Up Materials to Alts:"))
suite.check("a click on Send Level-Up Materials to Alts saves it", ns.db.altLevelUp == true)
suite.check("Mail Recipes to Alts starts off", ns.db.altRecipes == false and not ns.Verdicts:AltRecipesOn())
env.Click(Control("butler", "errands", "Mail Recipes to Alts:"))
suite.check("a click on Mail Recipes to Alts saves it", ns.db.altRecipes == true)
ns.HandleSlash("levelup off")
suite.check("/bbutler levelup off turns it off", ns.db.keepLevelUp == false)
ns.HandleSlash("levelup on")
suite.check("/bbutler levelup on turns it on", ns.db.keepLevelUp == true)
ns.HandleSlash("levelup off")

-- The command buttons run their commands.
local ran = {}
local realSlash = ns.HandleSlash
ns.HandleSlash = function(text) ran[#ran + 1] = text end
for _, label in ipairs({ "Butler:", "All Characters:" }) do env.Click(Control("butler", "panels", label)) end
ns.HandleSlash = realSlash
suite.check("the command buttons run their commands",
    table.concat(ran, ",") == "window,all", table.concat(ran, ","))

-- Every command has a button or a control here, apart from the one that
-- deletes the player's lists, which stays typed (a house rule).
local covered = { tooltip = true, sisters = true, whatsnew = true, window = true, all = true,
    vendor = true, mailbox = true, bank = true, settings = true, reset = true,
    sellbelow = true, freespace = true, whohas = true, goldmin = true, fillnext = true, altupgrades = true, levelup = true,
    joblogin = true, trash = true, quests = true, bankalt = true, greens = true, buy = true, order = true, skillup = true, bags = true, mute = true, windows = true, bar = true }
-- Chat-only commands are typed only (the owner, 2026-10-15): they print a
-- list in chat, so they have no button here. Their settings parts (training
-- on|off, goals on|off, upgrademail undo) still have controls.
local CHAT_ONLY = { help = true, jobs = true, lists = true, upgrademail = true, gold = true, training = true, goals = true }
for name in pairs(CHAT_ONLY) do covered[name] = true end
for _, name in ipairs(ns.commandOrder) do
    suite.check("/bbutler " .. name .. " has a place in Settings", covered[name] == true)
end

-- Mute All Sounds: the switch and /bbutler mute, off unless turned on.
local mute = Control("all", "sounds", "Mute All Sounds:")
suite.check("Mute All Sounds starts off", mute and not mute:GetChecked())
env.Click(mute)
suite.check("a click mutes every sound", ns.Muted() == true and ns.db.muteSounds == true)
suite.check("and keeps when it was turned on", ns.db.muteSoundsAt ~= nil)
ns.HandleSlash("mute off")
suite.check("/bbutler mute off brings them back", ns.Muted() == false and ns.db.muteSounds == false)
ns.HandleSlash("mute")
suite.check("/bbutler mute alone flips it", ns.Muted() == true)
ns.HandleSlash("mute off")

-- Position.
ns.db.x = 200
SettingsUI:ResetPositions()
suite.check("putting it back forgets where the Butler window was", ns.db.x == nil)
ns.db.x = 200
ns.commands.windows.fn("reset")
suite.check("/bbutler windows reset puts it back too", ns.db.x == nil)

-- A client with neither options API still loads.
local ns2 = env.Load()
suite.check("no options API is not an error", ns2.SettingsUI:RegisterGameOptions() == false)

suite.done()
