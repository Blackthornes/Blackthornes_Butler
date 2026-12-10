-- The Bags button in the glass look (UI/GlassLook.lua, 2026-12-10).
--
-- In the glass look the gems (close, fold, swap) sit inside the window's top
-- right corner, where the house frame has them on its rim. They sat over the
-- Bags button at the header row's right end.
--
-- What must hold:
--   1. In glass, on a window of its own, Bags sits left of all three gems,
--      in line with them, and inside the window.
--   2. Inside the one window the gems are put away: Bags goes back to the
--      header row's right end. Out again, back beside the gems.
--   3. Without Blackthornes UI, Bags is where it always was.

local env = dofile(lfs_cwd .. "/tools/testenv.lua")
local suite = env.NewSuite("glassbags")
local check = suite.check

local NAMES = { "C_AddOns", "IsAddOnLoaded", "GetAddOnEnableState", "UnitName", "CreateColor", "BlackthornesWindow" }
local saved = {}
for _, name in ipairs(NAMES) do saved[name] = rawget(_G, name) end

--- Load Butler with Blackthornes UI loaded or missing.
local function Load(bui)
    _G.UnitName = function() return "Tester" end
    _G.CreateColor = function(r, g, b, a) return { r = r, g = g, b = b, a = a } end
    _G.IsAddOnLoaded = nil
    _G.GetAddOnEnableState = nil
    _G.BlackthornesWindow = nil
    _G.C_AddOns = {
        IsAddOnLoaded = function(name) return bui and name == "Blackthornes_UI" end,
        GetAddOnEnableState = function(name) return bui and name == "Blackthornes_UI" and 2 or 0 end,
        IsAddOnLoadable = function(name) return bui and name == "Blackthornes_UI" end,
    }
    local ns = env.Load()
    ns.db.oneWindow = false
    return ns
end

--- Where the Bags button is anchored: its RIGHT point's frame, point, x, y.
local function Spot(UI)
    local anchor = rawget(UI.bagsButton, "_anchors") and UI.bagsButton._anchors.RIGHT
    if not anchor then return nil end
    return anchor[2], anchor[3], anchor[4], anchor[5]
end

-- 1. Glass, a window of its own.
local ns = Load(true)
local UI, Glass, SW = ns.UI, ns.GlassLook, ns.SharedWindow
check("glass is on", Glass.On() == true)
UI:Show("bags")
local frame = UI.frame
check("the window wears the glass frame", frame.titan and rawget(frame.titan, "glass") == true)
check("with a fold gem and a swap gem", rawget(frame, "blackthornesFold") ~= nil
    and rawget(frame, "blackthornesSwap") ~= nil)

local gems = Glass.GEM_X + Glass.GEM / 2 + 2 * (Glass.GEM_GAP + Glass.GEM)
local relative, point, x, y = Spot(UI)
check("Bags is placed from the window's top right", relative == frame and point == "TOPRIGHT", point)
check("Bags sits left of all three gems", type(x) == "number" and -x >= gems + 4, x)
check("in line with them", y == Glass.GEM_Y, y)
local height = UI.bagsButton:GetHeight()
check("and inside the window's top edge", type(y) == "number" and y + height / 2 < 0, y)

-- 2. Inside the one window, and out again.
ns.MinimapButton.button = env.Stub()
ns.MinimapButton:JoinShared()
UI:Hide()
SW.SetOn(true)
UI:Show("bags")
check("laid into the one window", ns.ButlerTabs:Hosted() and not UI.trim:IsShown())
relative, point, x, y = Spot(UI)
check("Bags goes back to the header row's end", relative == UI.header and point == "RIGHT" and x == -8 and y == -2,
    tostring(point) .. " " .. tostring(x))

-- The one window closed lets Butler go home (the game runs OnHide).
local hub = _G.BlackthornesWindow
hub.frame:Hide()
local onHide = hub.frame:GetScript("OnHide")
if onHide then onHide(hub.frame) end
check("a window of its own again", not ns.ButlerTabs:Hosted() and UI.frame:GetParent() == UIParent
    and UI.trim:IsShown())
relative, point, x, y = Spot(UI)
check("Bags is back beside the gems", relative == UI.frame and point == "TOPRIGHT" and -x >= gems + 4
    and y == Glass.GEM_Y, x)
UI:Hide()

-- 3. Without Blackthornes UI.
ns = Load(false)
UI = ns.UI
check("no glass", ns.GlassLook.On() == false)
UI:Show("bags")
relative, point, x, y = Spot(UI)
check("Bags is at the header row's end, as always", relative == UI.header and point == "RIGHT"
    and x == -8 and y == -2, tostring(point) .. " " .. tostring(x))
UI:Hide()

for _, name in ipairs(NAMES) do _G[name] = saved[name] end
suite.done()
