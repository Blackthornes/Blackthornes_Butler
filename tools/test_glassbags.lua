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
--   4. The Bags window's Sort button (the owner, 2026-12-16): in glass its
--      right end ran over the fold gem. It sits left of the gems, in line
--      with them, in all six languages. (The fake game counts bytes for
--      a word's width, so the gap to the search box is checked in the
--      drawn pictures, not here.)
--   5. Without Blackthornes UI, Sort is where it always was.

local env = dofile(lfs_cwd .. "/tools/testenv.lua")
local suite = env.NewSuite("glassbags")
local check = suite.check

local NAMES = { "C_AddOns", "IsAddOnLoaded", "GetAddOnEnableState", "UnitName", "CreateColor", "BlackthornesWindow" }
local saved = {}
for _, name in ipairs(NAMES) do saved[name] = rawget(_G, name) end

--- Load Butler with Blackthornes UI loaded or missing.
local function Load(bui, locale)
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
    local ns = env.Load(locale)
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

-- 4. The Bags window's Sort, in glass, in every language.
for _, locale in ipairs({ "enUS", "deDE", "frFR", "esES", "ruRU", "zhCN" }) do
    ns = Load(true, locale)
    _G.C_Container = _G.C_Container or {}
    local BagWindow, G = ns.BagWindow, ns.GlassLook
    BagWindow:Show()
    local bags = BagWindow.frame
    local sort = BagWindow.sortButton
    check(locale .. ": the Bags window wears glass with a fold gem", bags.titan and rawget(bags.titan, "glass") == true
        and rawget(bags, "blackthornesFold") ~= nil)
    -- The fold gem's left edge, in from the window's right edge.
    local gemsLeft = G.GEM_X + G.GEM / 2 + G.GEM_GAP + G.GEM
    -- Either anchor point is the button's right end.
    local anchor = sort._anchors and (sort._anchors.RIGHT or sort._anchors.TOPRIGHT)
    local sx = anchor and anchor[2] == bags and anchor[4]
    check(locale .. ": Sort's right end is clear of the fold gem", type(sx) == "number" and -sx >= gemsLeft + 4, sx)
    local mid = sort._anchors.RIGHT
    local sy = mid and mid[5]
    check(locale .. ": in line with the gems", mid and mid[3] == "TOPRIGHT" and sy == G.GEM_Y, sy)
    check(locale .. ": inside the window's top edge", type(sy) == "number" and sy + sort:GetHeight() / 2 < 0, sy)
    BagWindow:Hide()
end

-- 5. Without Blackthornes UI, Sort keeps its spot under the rim's gems.
ns = Load(false)
ns.BagWindow:Show()
local plain = ns.BagWindow.sortButton._anchors.TOPRIGHT
check("no glass: Sort is where it always was", plain and plain[2] == ns.BagWindow.frame
    and plain[4] == -32 and plain[5] == -17 and ns.BagWindow.sortButton._anchors.RIGHT == nil,
    plain and plain[4])
ns.BagWindow:Hide()

for _, name in ipairs(NAMES) do _G[name] = saved[name] end
suite.done()
