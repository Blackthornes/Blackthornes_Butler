-- Set Default and the All Addons Arrows page. The arrow rows there are
-- Butler settings too (UI/Settings.lua SETTING_KEYS), but the "Arrow:" pick
-- shows only with TomTom or Polestar installed, so tools/test_restoredefaults.lua
-- never clicked it and arrowBy was left out: after Set Default a saved
-- "ours" still won over TomTom (found in the Pets bug pass, 2026-12-14).
--
-- What must hold: with TomTom and Polestar installed, every key a control
-- on the Arrows page writes is put back by Set Default, and the arrow in
-- use is TomTom again.

local env = dofile(lfs_cwd .. "/tools/testenv.lua")
local suite = env.NewSuite("restorearrows")

local ns = env.Load()
for _, module in ipairs(ns.moduleOrder) do
    if module.OnEnable then module:OnEnable() end
end

_G.TomTom = { AddWaypoint = function() return {} end, RemoveWaypoint = function() end }
_G.Polestar = {
    API = { version = 1, ReplaceSteps = function() return true end },
    Lookup = { RegisterPlanner = function() end, Guide = function() return nil, "none" end },
    Engine = { GetTabs = function() return {} end, CloseTab = function() end },
}
suite.check("TomTom is in use at first", ns.Polestar.ArrowBy() == "tomtom", ns.Polestar.ArrowBy())

local SettingsUI = ns.SettingsUI
local listed = {}
for _, key in ipairs(SettingsUI.SETTING_KEYS) do listed[key] = true end

-- Every control on the Arrows page: picks get each choice, switches a click.
local Window = ns.OneSettings.Window
for id in pairs(Window.contents or {}) do
    if tostring(id):find("arrows", 1, true) then Window.contents[id] = nil end
end
local _, rows = env.SettingsRows(ns, "all", "arrows")
local labels = {}
for _, row in ipairs(rows) do labels[#labels + 1] = tostring(row.label) end
suite.check("the Arrow pick shows", table.concat(labels, ","):find("Arrow:", 1, true) ~= nil, table.concat(labels, ","))

local written = {}
local function Watch(poke)
    local before = {}
    for key, value in pairs(ns.db) do before[key] = tostring(value) end
    poke()
    for key, value in pairs(ns.db) do
        if before[key] ~= tostring(value) then written[key] = true end
    end
end
for _, row in ipairs(rows) do
    local control = row.frame and row.frame.control
    if control and type(control.choose) == "function" then
        for _, value in ipairs({ "polestar", "tomtom", "ours", 50, 75, 100 }) do
            Watch(function() pcall(control.choose, value) end)
        end
    elseif control then
        Watch(function() env.Click(control) end)
    end
end
suite.check("the Arrow pick wrote arrowBy", written.arrowBy == true)
local missing = {}
for key in pairs(written) do
    if not listed[key] then missing[#missing + 1] = key end
end
table.sort(missing)
suite.check("every key the Arrows page writes is put back", #missing == 0, table.concat(missing, ", "))

-- The player picks our own arrow, then Set Default.
local arrow
for _, row in ipairs(rows) do
    if row.label == "Arrow:" then arrow = row.frame.control end
end
arrow.choose("ours")
suite.check("Blackthornes picked", ns.db.arrowBy == "ours" and ns.Polestar.ArrowBy() == "ours", tostring(ns.db.arrowBy))
local reloads = 0
_G.ReloadUI = function() reloads = reloads + 1 end
SettingsUI:RestoreDefaults()
suite.check("ReloadUI is never called: the game blocks it", reloads == 0, reloads)
suite.check("the line after the reload is kept", ns.db.settingsRestored == true)
suite.check("the pick is cleared", ns.db.arrowBy == nil, tostring(ns.db.arrowBy))
suite.check("TomTom is in use again", ns.Polestar.ArrowBy() == "tomtom", ns.Polestar.ArrowBy())

_G.TomTom, _G.Polestar, _G.ReloadUI = nil, nil, nil
ns.db.settingsRestored = nil
suite.done()
