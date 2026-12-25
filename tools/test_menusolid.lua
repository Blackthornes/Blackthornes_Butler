-- The right-click menus are solid: the bag item menu and the Skip a Spell
-- menu paint their back with a fill the bag window cannot show through,
-- in the glass look and in the house look. In glass the item menu once
-- sat on "well", black at a third, so the bag slots showed through it.

local env = dofile(lfs_cwd .. "/tools/testenv.lua")
local suite = env.NewSuite("menusolid")
local check = suite.check

local restore, savedWindow = env.FakeUI(), rawget(_G, "BlackthornesWindow")

local function Load(bui)
    env.FakeUI(bui and "loaded")
    _G.BlackthornesWindow = nil
    local ns = env.Load()
    if bui then
        ns.db.windowStyle = "glass"
        ns.GlassLook.Reset()
    end
    return ns
end

-- The most solid fill painted on `frame` itself while `build` runs.
local function SolidestFill(ns, frame, build)
    local Theme = ns.Theme
    local house = Theme.Fill
    local best = 0
    Theme.Fill = function(on, key, alpha, layer)
        local texture = house(on, key, alpha, layer)
        local target = type(frame) == "function" and frame() or frame
        if on == target or target == nil then
            local _, _, _, a = Theme.Unpack(key, alpha)
            if a and a > best then best = a end
        end
        return texture
    end
    local ok, result = pcall(build)
    Theme.Fill = house
    return best, ok, result
end

local function MenuOf(ns, name)
    local seen
    local real = _G.CreateFrame
    _G.CreateFrame = function(kind, frameName, ...)
        local frame = real(kind, frameName, ...)
        if frameName == name then seen = frame end
        return frame
    end
    return function() return seen end, function() _G.CreateFrame = real end
end

local ok, err = pcall(function()
    for _, bui in ipairs({ true, false }) do
        local look = bui and "glass" or "house look"
        local ns = Load(bui)
        check(look .. ": the look is as asked", ns.GlassLook.On() == bui)

        local menu, done = MenuOf(ns, "BlackthornesButlerMenu")
        local alpha, built = SolidestFill(ns, menu, function() return ns.UI:BuildMenu() end)
        done()
        check(look .. ": the item menu was built", built and menu() ~= nil)
        check(look .. ": the item menu is solid", alpha >= 0.95, alpha)

        menu, done = MenuOf(ns, "BlackthornesButlerSpellMenu")
        alpha, built = SolidestFill(ns, menu, function() return ns.UI:BuildSpellMenu() end)
        done()
        check(look .. ": the spell menu was built", built and menu() ~= nil)
        check(look .. ": the spell menu is solid", alpha >= 0.95, alpha)
    end
end)
check("the suite ran to its end", ok, err)

restore()
_G.BlackthornesWindow = savedWindow
suite.done()
