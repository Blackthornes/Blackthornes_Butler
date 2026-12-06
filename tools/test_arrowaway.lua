-- The arrow with TomTom showing the way (found 2026-12-06).
--
-- What must hold:
--   1. Standing at the place with TomTom's arrow up, the arrow still puts
--      itself away a moment after arriving. Our pill is hidden then, so
--      only the once-a-second driver draws; the count started over on
--      every draw and the arrow stayed for good at most frame rates.
--   2. Polestar picked under "Arrow:" and then not loaded: Settings shows
--      TomTom (the old rule), so TomTom gets the waypoint. Before, our
--      pill showed instead.

local env = dofile(lfs_cwd .. "/tools/testenv.lua")
local suite = env.NewSuite("arrowaway")

local ns = env.Load()
env.Enable(ns)
local Arrow, ArrowUI = ns.WayArrow, ns.WayArrowUI

local clock = 100
_G.GetTime = function() return clock end
_G.IsInInstance = function() return false, "none" end
_G.GetPlayerFacing = function() return 0 end
local MAPS = {
    [37] = { name = "Elwynn Forest", mapType = 3, parentMapID = 13, continent = 0,
        top = 0, left = 0, width = 3000, height = 2000 },
    [13] = { name = "Eastern Kingdoms", mapType = 2, parentMapID = 947 },
    [947] = { name = "Azeroth", mapType = 1 },
}
_G.CreateVector2D = function(x, y) return { x = x, y = y, GetXY = function(self) return self.x, self.y end } end
local where = { map = 37, x = 0.55, y = 0.50 }
_G.C_Map = {
    GetBestMapForUnit = function() return where.map end,
    GetPlayerMapPosition = function() return _G.CreateVector2D(where.x, where.y) end,
    GetMapInfo = function(mapID)
        local map = MAPS[mapID]
        if not map then return nil end
        return { name = map.name, mapType = map.mapType, parentMapID = map.parentMapID, mapID = mapID }
    end,
    GetMapChildrenInfo = function() return {} end,
    GetWorldPosFromMapPos = function(mapID, vector)
        local map = MAPS[mapID]
        if not (map and map.width) then return nil end
        return map.continent, { GetXY = function()
            return map.top - vector.y * map.height, map.left - vector.x * map.width end }
    end,
    GetMapWorldSize = function(mapID)
        local map = MAPS[mapID]
        if map and map.width then return map.width, map.height end
    end,
}

local points = {}
_G.TomTom = {
    AddWaypoint = function(self, map, x, y)
        local uid = { map, x, y }
        points[uid] = true
        return uid
    end,
    RemoveWaypoint = function(self, uid) points[uid] = nil end,
    IsValidWaypoint = function() return true end,
}
local function Count()
    local count = 0
    for _ in pairs(points) do count = count + 1 end
    return count
end
local TRAINER = { name = "Mage trainer", zone = "Elwynn Forest", map = 37, x = 0.55, y = 0.50 }

-- 1. At several frame rates: the driver's draws land a little over a
-- second apart at most of them.
ns.TomTom:SetOn(true)
local driver
for _, fps in ipairs({ 30, 60, 75, 90, 120, 144 }) do
    Arrow:Aim({ name = TRAINER.name, zone = TRAINER.zone, map = TRAINER.map, x = TRAINER.x, y = TRAINER.y })
    ArrowUI:Refresh()
    driver = driver or ArrowUI.driver:GetScript("OnUpdate")
    ArrowUI.driver.since = 0
    suite.check(fps .. " fps: TomTom has the waypoint and our pill hides", Count() == 1 and not ArrowUI.frame:IsShown())
    for _ = 1, 10 * fps do
        clock = clock + 1 / fps
        driver(ArrowUI.driver, 1 / fps)
    end
    suite.check(fps .. " fps: there for ten seconds, the arrow put itself away", not Arrow.IsOn(), Arrow.IsOn())
    suite.check(fps .. " fps: and took its waypoint off TomTom", Count() == 0, Count())
    Arrow:Clear()
    ArrowUI:Refresh()
    points = {}
end

-- A long gap between draws (the arrow was out of sight a while) still
-- starts the moment again.
Arrow:Aim({ name = TRAINER.name, zone = TRAINER.zone, map = TRAINER.map, x = TRAINER.x, y = TRAINER.y })
ArrowUI:Refresh()
clock = clock + 30
ArrowUI:Draw(true)
suite.check("a draw after a long gap does not put it away at once", Arrow.IsOn())
Arrow:Clear()
ArrowUI:Refresh()
points = {}

-- 2. Polestar picked, Polestar not loaded, TomTom installed.
where.x = 0.45
ns.db.useTomTom = true
ns.db.arrowBy = "polestar"
suite.check("Polestar is not loaded", not ns.Polestar.Installed())
suite.check("the arrow in use is TomTom", ns.Polestar.ArrowBy() == "tomtom", ns.Polestar.ArrowBy())
suite.check("and TomTom's link agrees", ns.TomTom.IsOn() == true)
Arrow:Aim({ name = TRAINER.name, zone = TRAINER.zone, map = TRAINER.map, x = TRAINER.x, y = TRAINER.y })
ArrowUI:Refresh()
suite.check("TomTom gets the waypoint and our pill hides", Count() == 1 and not ArrowUI.frame:IsShown(), Count())
-- Use TomTom unticked before Polestar was picked: ours.
Arrow:Clear()
ArrowUI:Refresh()
ns.db.useTomTom = false
suite.check("with Use TomTom off the fallback is ours", ns.Polestar.ArrowBy() == "ours" and ns.TomTom.IsOn() == false)
-- The other picks answer as before.
ns.db.arrowBy = "ours"
ns.db.useTomTom = true
suite.check("ours picked: TomTom off", ns.TomTom.IsOn() == false)
ns.db.arrowBy = "tomtom"
suite.check("TomTom picked: on", ns.TomTom.IsOn() == true)
-- Polestar picked and loaded: TomTom stays out of it.
ns.db.arrowBy = "polestar"
_G.Polestar = { Lookup = { RegisterPlanner = function() end, Guide = function() return true end },
    API = { version = 1, ReplaceSteps = function() return true end }, Engine = { TabIds = function() return {} end } }
suite.check("Polestar picked and loaded: TomTom off", ns.Polestar.Installed() and ns.TomTom.IsOn() == false)
_G.Polestar = nil
ns.db.arrowBy = nil

_G.TomTom = nil
suite.done()
