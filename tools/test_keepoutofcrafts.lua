-- Keep Kept Items Out of Crafts (the owner, 2026-11-30, off by default):
-- one switch in Butler and Tradeskills. Each saves its own on and when,
-- and reads the other's; the one set last wins. Tradeskills does the
-- counting; Butler shows and sets the switch.

local env = dofile(lfs_cwd .. "/tools/testenv.lua")
local suite = env.NewSuite("keepoutofcrafts")

local ns = env.Load()
env.FakeBags({})
_G.UnitGUID = function(unit) if unit == "player" then return "Player-1-0000AAAA" end end
_G.UnitName = function() return "Ana Thornfield" end
env.Enable(ns)

local KeepHere = ns.KeepHere

suite.check("off by default", KeepHere:OutOfCrafts() == false)
suite.check("nothing saved before it is set", ns.db.keepOutOfCrafts == nil)

local SettingsUI = ns.SettingsUI
SettingsUI:Show()
local switch = env.SettingsControl(ns, "butler", "keep", "Don't Craft With Kept Items:")
suite.check("the Keep page has the switch", switch ~= nil)
suite.check("shown off", switch and not switch:GetChecked())
switch:SetChecked(false)
switch:GetScript("OnClick")(switch)
suite.check("a click turns it on", KeepHere:OutOfCrafts() == true)
suite.check("saved on", ns.db.keepOutOfCrafts == true)
suite.check("with when", (ns.db.keepOutOfCraftsAt or 0) > 0)
local on, at = KeepHere:OutOfCraftsSaved()
suite.check("Tradeskills reads it", on == true and at == ns.db.keepOutOfCraftsAt)

-- Tradeskills turned it off later: off here too.
_G.BlackthornesTS = { KeepHere = { OutOfCraftsSaved = function() return false, at + 5 end } }
suite.check("Tradeskills set last: off", KeepHere:OutOfCrafts() == false)
SettingsUI:Hide()
SettingsUI:Show()
switch = env.SettingsControl(ns, "butler", "keep", "Don't Craft With Kept Items:")
suite.check("the switch shows off", not switch:GetChecked())

-- Turned on here after that wins back.
KeepHere:SetOutOfCrafts(true)
suite.check("set here after that: on", KeepHere:OutOfCrafts() == true)
_G.BlackthornesTS = { KeepHere = { OutOfCraftsSaved = function() error("boom") end } }
suite.check("Tradeskills raising is skipped", KeepHere:OutOfCrafts() == true)

-- Butler Settings: Set Default leaves the switch alone, like the other
-- choices the addons share (a bug pass, 2026-12-01). Turned on in
-- Tradeskills, then off here: Set Default wiped Butler's newer "off", and
-- Tradeskills' older "on" won again.
local _, mine = KeepHere:OutOfCraftsSaved()
_G.BlackthornesTS = { KeepHere = { OutOfCraftsSaved = function() return true, mine + 5 end } }
suite.check("turned on in Tradeskills", KeepHere:OutOfCrafts() == true)
KeepHere:SetOutOfCrafts(false)
suite.check("then off in Butler", KeepHere:OutOfCrafts() == false)
local reload = _G.ReloadUI
_G.ReloadUI = function() end
SettingsUI:RestoreDefaults()
_G.ReloadUI = reload
ns.db.settingsRestored = nil
suite.check("Set Default leaves it off", KeepHere:OutOfCrafts() == false)
KeepHere:SetOutOfCrafts(true)
_G.ReloadUI = function() end
SettingsUI:RestoreDefaults()
_G.ReloadUI = reload
ns.db.settingsRestored = nil
suite.check("and leaves it on when it was on", KeepHere:OutOfCrafts() == true)

_G.BlackthornesTS = nil
SettingsUI:Hide()

suite.done()
