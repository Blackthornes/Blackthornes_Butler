-- Butler's verdict marks and item rings (the owner said build it,
-- 2026-10-31, from the design review's mockups).
--
-- What must hold:
--   1. Each group heading wears its verdict's mark, its words in that colour.
--   2. An item row rings its icon in its quality and puts the count in the
--      corner, with no "x20" after the name.
--   3. A row drawn again as something else loses the mark, ring and count.
--   4. Every verdict Butler groups by has a mark.
--   5. The sheet keeps its size and its cells (2026-12-21): a filled mark in
--      each of the 15 in Marks.CELLS, none so light it reads as an outline
--      beside the others, and nothing drawn over a cell's edge.

local env = dofile(lfs_cwd .. "/tools/testenv.lua")
local suite = env.NewSuite("marks")

local ns = env.Load()
env.Enable(ns)
local UI, Marks, ItemLook = ns.UI, ns.Marks, ns.ItemLook

suite.check("both files load", Marks and ItemLook and true or false)

local row = CreateFrame("Frame", nil, UIParent)
UI.CreateRow(row)

-- 1.
UI.DrawRow(row, { type = "header", group = { verdict = "sell", label = "Sell", count = 3, worth = 120 } })
suite.check("a Sell heading wears the coin", Marks.KindOf(row.mark) == "sell" and row.mark:IsShown())
local color = row.name._color or {}
local r, g, b = color[1], color[2], color[3]
local mr, mg, mb = Marks.Color("sell")
suite.check("its words are the mark's colour", r == mr and g == mg and b == mb)
UI.DrawRow(row, { type = "header", group = { verdict = "wait", label = "Wait", count = 1, worth = 0 } })
suite.check("Wait wears the hourglass", Marks.KindOf(row.mark) == "waiting")

-- 2.
UI.DrawRow(row, { type = "item", name = "Linen Cloth", count = 20, quality = 2, worth = 260 })
suite.check("no mark on an item", not Marks.KindOf(row.mark) and not row.mark:IsShown())
suite.check("the name has no count", row.name:GetText() == "Linen Cloth", row.name:GetText())
suite.check("the count sits in the corner", ItemLook.CountShown(row.icon) == 20)
suite.check("the icon is ringed green", ItemLook.QualityShown(row.icon) == 2)

-- 3.
UI.DrawRow(row, { type = "header", group = { verdict = "keep", label = "Keep", count = 1, worth = 0 } })
suite.check("a heading drops the ring and count",
    ItemLook.QualityShown(row.icon) == nil and ItemLook.CountShown(row.icon) == nil)

-- 4.
for _, verdict in ipairs(ns.Verdicts.ORDER) do
    local kind = UI.MARK_FOR[verdict]
    suite.check("a mark for " .. verdict, kind and Marks.KINDS[kind] and true or false)
end

-- 5.
do
    local file = io.open(lfs_cwd .. "/Media/Marks/Marks.tga", "rb")
    local data = file and file:read("*a") or ""
    if file then file:close() end
    local width = #data > 18 and data:byte(13) + data:byte(14) * 256 or 0
    local height = #data > 18 and data:byte(15) + data:byte(16) * 256 or 0
    suite.check("the sheet is 128 by 128", width == 128 and height == 128 and #data >= 18 + 128 * 128 * 4)
    -- Solid pixels are white, the dark edge is not: count the white ones.
    local function At(x, y)
        local at = 18 + ((height - 1 - y) * width + x) * 4
        return data:byte(at + 1), data:byte(at + 4)
    end
    local light, spill, empty = {}, {}, 0
    for index = 0, 15 do
        local left, top = index % 4 * 32, math.floor(index / 4) * 32
        local white, rim = 0, 0
        for y = 0, 31 do
            for x = 0, 31 do
                local blue, alpha = At(left + x, top + y)
                if alpha > 127 and blue > 127 then
                    white = white + 1
                    if x == 0 or y == 0 or x == 31 or y == 31 then rim = rim + 1 end
                end
            end
        end
        if white == 0 then empty = empty + 1 end
        for name, cell in pairs(Marks.CELLS) do
            if cell == index then
                -- "!" and the check are thin by shape.
                if white < ((name == "quest" or name == "check") and 120 or 180) then light[#light + 1] = name .. " " .. white end
                if rim > 0 then spill[#spill + 1] = name end
            end
        end
    end
    suite.check("every mark is a filled shape", #light == 0, table.concat(light, ", "))
    suite.check("none reaches its cell's edge", #spill == 0, table.concat(spill, ", "))
    suite.check("one cell stays empty", empty == 1, empty)
end

suite.done()
