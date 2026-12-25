-- The Bank Alt page in the one Settings window (Discord, 2026-12-06: the
-- Mail Rules list sat low under a gap and ran over the kinds under it).

local env = dofile(lfs_cwd .. "/tools/testenv.lua")
local suite = env.NewSuite("bankaltpage")

local ns = env.Load()

-- The game hands offsets back a hair off what was set, as at some UI
-- scales: -298 comes back as -298.0001.
local Create = _G.CreateFrame
_G.CreateFrame = function(...)
    local frame = Create(...)
    local GetPoint = frame.GetPoint
    frame.GetPoint = function(self, ...)
        local a, b, c, x, y = GetPoint(self, ...)
        if type(y) == "number" and y < 0 then y = y - 0.0001 end
        return a, b, c, x, y
    end
    return frame
end

_G.BlackthornesTS = { Butler = {
    Advise = function() return {} end,
    Lists = function() return {}, 1 end,
    Holdings = function()
        return {
            { key = "me", short = "Me Here", realm = "R", faction = "Horde", isCurrent = true },
            { key = "bob", short = "Bob Wither", realm = "R", faction = "Horde" },
        }
    end,
    FillMail = function() return true end,
    Mailbox = function() end,
} }
env.Enable(ns)
for _, id in ipairs({ 4306, 2589, 2592, 4338 }) do ns.Verdicts:SetChoice(id, "mail", "Bob Wither") end

local One = ns.OneSettings
local Window = One.Window
One:Open()
Window:ShowPage("butler", "bankalt")
ns.SettingsUI:SyncMailRules()
local kit = Window.shown.kit
local list = ns.OnePages.copy.controls.ruleList

local function Top(frame)
    local _, _, _, _, y = frame:GetPoint(1)
    return -(y or 0)
end
local function RowTop(label)
    for _, row in ipairs(kit.rows) do
        if row.label == label then return Top(row.frame) end
    end
end
local shownRows = 0
for _, row in ipairs(list.rows) do if row:IsShown() ~= false then shownRows = shownRows + 1 end end
local mailTo = RowTop("Keep Here:")
local cloth = RowTop("Cloth:")
suite.check("the rules show", shownRows == 4, tostring(shownRows))
suite.check("the list starts right under its heading", Top(list) <= mailTo + 30 + 40,
    tostring(mailTo) .. " " .. tostring(Top(list)))
suite.check("the kinds start under the list", cloth >= Top(list) + list.fixedHeight,
    tostring(Top(list) + list.fixedHeight) .. " " .. tostring(cloth))

-- The list is the page wide and its columns never run into each other.
suite.check("the list is the page wide", list:GetWidth() == kit.width, tostring(list:GetWidth()) .. " " .. tostring(kit.width))
local c = ns.SettingsUI.RuleColumns(list:GetWidth())
suite.check("GOES TO starts past ITEM OR KIND", c.toLeft >= c.nameLeft + c.name)
suite.check("FROM starts past GOES TO", list:GetWidth() - 8 - c.from >= c.toLeft + c.to)
suite.check("FROM has room for Always Mail", c.from >= 90, tostring(c.from))
suite.done()
