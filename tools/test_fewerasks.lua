-- One look at the bags asks Tradeskills about each item once: the verdict,
-- the rules after it and the bag window's marks share the answer. It is
-- asked again when the verdicts are forgotten, when the count carried moves
-- and, for a verdict, once the answer is a second old. Before 2026-12-25 a
-- mailbox visit with the bag window open asked twice for every item.

local env = dofile(lfs_cwd .. "/tools/testenv.lua")
local suite = env.NewSuite("fewerasks")

local ns = env.Load()
env.FakeBags({
    { bag = 0, slot = 1, id = 501, name = "Light Leather", quality = 1, price = 10, count = 5 },
    { bag = 0, slot = 2, id = 502, name = "Silk Cloth", quality = 1, price = 40, count = 20 },
    { bag = 0, slot = 4, id = 502, name = "Silk Cloth", quality = 1, price = 40, count = 7 },
    { bag = 0, slot = 3, id = 503, name = "Mithril Bar", quality = 1, price = 80, count = 3, bound = true },
})
env.Enable(ns)
ns.Bags:Scan()

local now = 100
local savedTime = rawget(_G, "GetTime")
_G.GetTime = function() return now end

local asked, need = {}, 4
local savedTS = rawget(_G, "BlackthornesTS")
_G.BlackthornesTS = { Butler = { Advise = function(_, id)
    asked[id] = (asked[id] or 0) + 1
    if id == 501 then return { need = need } end
    return { auction = 100 }
end } }

local Verdicts, BagView, Sisters, Bags = ns.Verdicts, ns.BagView, ns.Sisters, ns.Bags
local leather, silk, silk2 = Bags.slots["0:1"], Bags.slots["0:2"], Bags.slots["0:4"]

Verdicts:Forget()
Verdicts:Groups()
suite.check("an item is asked for once however many rules want it", asked[501] == 1 and asked[502] == 1,
    tostring(asked[501]) .. " " .. tostring(asked[502]))

now = now + 5
suite.check("the bag window's mark knows a craft wants it", BagView:Marks(leather).craft == true)
suite.check("and that none wants the other", BagView:Marks(silk).craft == false and BagView:Marks(silk2).craft == false)
suite.check("without asking again", asked[501] == 1 and asked[502] == 1,
    tostring(asked[501]) .. " " .. tostring(asked[502]))

need = 0
Verdicts:Forget()
Verdicts:Groups()
suite.check("the window opening asks afresh", asked[501] == 2 and BagView:Marks(leather).craft == false, asked[501])

-- A verdict's own ask is used again for a moment only.
Sisters:Ask("ts", leather)
suite.check("asked again at once, the same answer", asked[501] == 2, asked[501])
now = now + Sisters.SOON + 0.1
Sisters:Ask("ts", leather)
suite.check("a second later it is asked again", asked[501] == 3, asked[501])

-- More of it came in: the old answer was for the old count.
need = 9
leather.count = 6
Bags.version = Bags.version + 1
suite.check("a new count is a new question", Sisters:CraftWants(leather) == true and asked[501] == 4, asked[501])

-- An item nobody judged is asked for plainly.
local loose = { itemID = 501, bag = 3, slot = 1, count = 1 }
Sisters:Ask("ts", loose)
Sisters:Ask("ts", loose)
suite.check("nothing is kept for an item not judged", asked[501] == 6, asked[501])

-- The groups: soulbound first when copies are shared out, rows in bag order.
local rows = {}
for _, group in ipairs(Verdicts:Groups()) do
    for _, row in ipairs(group.rows) do rows[row.name] = row end
end
suite.check("two stacks are one row, in bag order", rows["Silk Cloth"].count == 27
    and rows["Silk Cloth"].slots[1] == silk and rows["Silk Cloth"].slots[2] == silk2)
suite.check("a slot's verdict is its row's", Verdicts:KeptRow(silk2) == rows["Silk Cloth"]
    and Verdicts:VerdictOf(silk2) == rows["Silk Cloth"].verdict)

-- A starting price can be asked for before its class's list, and is the same after.
local data = {}
assert(loadfile("Data/ClassSpells.lua"))("fewerasks", data)
local before = data.CLASS_SPELL_PRICES[8921]
suite.check("a price before its class is read", (before or 0) > 0 and data.CLASS_SPELL_PRICES[1] == nil)
suite.check("and the same after", #data.CLASS_SPELLS.DRUID > 100 and data.CLASS_SPELL_PRICES[8921] == before)
local moonfire = data.CLASS_SPELLS.DRUID[1]
suite.check("a spell reads as it was written", moonfire[1] == 8921 and moonfire[2] == 4 and moonfire[3] == 1
    and moonfire[4] == "Moonfire" and moonfire[5] == nil and moonfire[6] == nil)

_G.GetTime, _G.BlackthornesTS = savedTime, savedTS
suite.done()
