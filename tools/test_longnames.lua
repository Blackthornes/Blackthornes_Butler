-- Long names on the Keep page's Characters That Get Them lists (a player's
-- screenshot, 2026-12-05): "Blackthornes Grinder" was drawn on top of
-- "Skinning 113, Leatherworking 93", because the professions sat at the
-- row's right end whatever the name's length.
--
-- What must hold:
--   1. A short name and its professions share one line.
--   2. A long name pushes the professions to a second line under it,
--      wrapped, never cut, and the row grows to hold them.
--   3. Wherever they go, they never start left of the name's end on the
--      name's line.
--   4. The rows under a taller row move down, and the list grows.
--   5. The same holds for the level and class on Mail Upgrades to Alts.

local env = dofile(lfs_cwd .. "/tools/testenv.lua")
local suite = env.NewSuite("longnames")

local ns = env.Load()
for _, module in ipairs(ns.moduleOrder) do
    if module.OnEnable then module:OnEnable() end
end

local function Skills(...)
    local list = {}
    for i = 1, select("#", ...), 2 do
        list[#list + 1] = { name = select(i, ...), skill = select(i + 1, ...) }
    end
    return list
end

_G.BlackthornesTS = { Butler = {
    Holdings = function()
        return {
            { key = "me", short = "Me Here", realm = "R", faction = "Horde", isCurrent = true },
            { key = "amy", short = "Amy Fox", realm = "R", faction = "Horde",
                professions = Skills("Herbalism", 102) },
            { key = "grind", short = "Blackthornes Grinder", realm = "R", faction = "Horde",
                professions = Skills("Skinning", 113, "Leatherworking", 93) },
            { key = "wither", short = "Blackthornes Wither", realm = "R", faction = "Horde",
                professions = Skills("Tailoring", 210, "Enchanting", 206, "First Aid", 52) },
        }
    end,
} }

local One = ns.OneSettings
One:Open()
One.Window:ShowPage("butler", "keep")
local copy = ns.OnePages.copy
local list = copy.controls.altsList
copy:SyncAltsOut()

local Theme, Widgets = ns.Theme, ns.Widgets
local NAME_LEFT = 8 + Widgets.SWITCH_WIDTH + 6
local WIDTH = 330

local function RowOf(name)
    for _, row in ipairs(list.rows) do
        if row:IsShown() and row.check.label:GetText() == name then return row end
    end
end

-- On the name's line, the words' left edge; nil when they sit on a line
-- of their own under the name.
local function LeftOnNameLine(row, label, rightEnd)
    local point, _, _, x, y = label:GetPoint()
    if point == "RIGHT" then
        return WIDTH - rightEnd - Theme.TextWidth("small", label:GetText())
    end
    if point == "TOPLEFT" and -(y or 0) >= 18 then return nil end
    return x
end

local function NoOverlap(row, name, label, rightEnd)
    local left = LeftOnNameLine(row, label, rightEnd)
    return left == nil or left >= NAME_LEFT + Theme.TextWidth("small", name)
end

local amy, grind, wither = RowOf("Amy Fox"), RowOf("Blackthornes Grinder"), RowOf("Blackthornes Wither")
suite.check("each character has a row", amy and grind and wither)

for _, each in ipairs({ { grind, "Blackthornes Grinder" }, { wither, "Blackthornes Wither" } }) do
    local row, name = each[1], each[2]
    suite.check(name .. ": professions never cover the name", NoOverlap(row, name, row.skills, 8))
    suite.check(name .. ": they go under it", row.twoLines == true and LeftOnNameLine(row, row.skills, 8) == nil)
    suite.check(name .. ": the row grows to hold them", row:GetHeight() > 22, tostring(row:GetHeight()))
    suite.check(name .. ": they start under the name", select(4, row.skills:GetPoint()) == NAME_LEFT)
    local width = row.skills._width or 0
    suite.check(name .. ": they wrap inside the row", width > 0 and NAME_LEFT + width <= WIDTH - 8, tostring(width))
end

suite.check("a short name keeps one line", amy:GetHeight() == 22 and not amy.twoLines, tostring(amy:GetHeight()))
suite.check("its professions stay on that line", LeftOnNameLine(amy, amy.skills, 8) ~= nil)
suite.check("and clear of the name", NoOverlap(amy, "Amy Fox", amy.skills, 8))

-- Rows under a taller row move down, and the list holds them all.
local function Top(row) return -(select(5, row:GetPoint()) or 0) end
suite.check("the row under a tall one starts below it", Top(wither) == Top(grind) + grind:GetHeight(),
    tostring(Top(grind)) .. "+" .. tostring(grind:GetHeight()) .. " vs " .. tostring(Top(wither)))
suite.check("the list grows to hold every row",
    list.fixedHeight == amy:GetHeight() + grind:GetHeight() + wither:GetHeight(), tostring(list.fixedHeight))

-- Mail Upgrades to Alts: a name, its level and class, and maybe Undo.
local row = env.Stub()
local short = Theme.CreateLabel(row, "small", "muted", "RIGHT")
short:SetText("41 Warrior")
local height, two = ns.SettingsUI.PlaceDetail(row, "Amy Fox", short, 8, 22)
suite.check("a short name keeps its level and class on its line", height == 22 and not two)
local long = Theme.CreateLabel(row, "small", "muted", "RIGHT")
long:SetText("41 Warrior")
local undoEnd = 8 + 70 + 8
height, two = ns.SettingsUI.PlaceDetail(row, "Blackthornes Tradeskills", long, undoEnd, 22)
suite.check("beside Undo, a long name sends them under it", two and height > 22, tostring(height))
suite.check("and never covers the name", NoOverlap(row, "Blackthornes Tradeskills", long, undoEnd))

_G.BlackthornesTS = nil
suite.done()
