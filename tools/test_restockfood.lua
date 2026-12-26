-- Food and water for my level are one number for everything together
-- (2026-12-26). With 10 set, 10 bread and 1 jerky were all kept, since each
-- food got the whole number, while Have beside it added them up.
--
-- What must hold:
--   1. 10 is 10 in all, the food that needs the highest level first, then
--      the one the bags hold most of. The rest go by the other rules.
--   2. Water is counted the same way, apart from food.
--   3. Short of the number, all of it is kept.
--   4. When the best food goes, the next is kept again, though its own
--      count never moved.
--   5. A food on its own line keeps its own number.
--   6. Nothing is let go while a food's level, or the character's, can't be read.
--   7. A level-up brings in better food; when that goes, the old is kept again.

local env = dofile(lfs_cwd .. "/tools/testenv.lua")
local suite = env.NewSuite("restockfood")

local BREAD, JERKY, HAUNCH, SPRING, MILK, CHOP = 4540, 117, 2287, 159, 1179, 3770
local NAMES = { [BREAD] = "Tough Hunk of Bread", [JERKY] = "Tough Jerky", [HAUNCH] = "Haunch of Meat",
    [SPRING] = "Refreshing Spring Water", [MILK] = "Ice Cold Milk", [CHOP] = "Mutton Chop" }
local NEEDS = { [BREAD] = 1, [JERKY] = 1, [HAUNCH] = 5, [SPRING] = 1, [MILK] = 5, [CHOP] = 11 }
local CASTS = { [BREAD] = 433, [JERKY] = 433, [HAUNCH] = 433, [SPRING] = 430, [MILK] = 430, [CHOP] = 433 }

local ns = env.Load()
local fake = env.FakeBags({})
_G.UnitGUID = function(unit) if unit == "player" then return "Player-1-0000AAAA" end end
_G.UnitName = function() return "Ana Thornfield" end
local level = 10
_G.UnitLevel = function() return level end
local SPELL = { [433] = "Food", [430] = "Drink" }
_G.C_Spell = { GetSpellName = function(id) return SPELL[id] end }
C_Item.GetItemSpell = function(id) return SPELL[CASTS[id]], CASTS[id] end
local loading = {}
local itemInfo, instant = C_Item.GetItemInfo, C_Item.GetItemInfoInstant
C_Item.GetItemInfo = function(id)
    if loading[id] then return nil end
    if NEEDS[id] then
        return NAMES[id], "link", 1, NEEDS[id] + 5, NEEDS[id], "Consumable", "Food & Drink", 20, "", 134400, 1
    end
    return itemInfo(id)
end
C_Item.GetItemInfoInstant = function(id)
    if NEEDS[id] then return id, "Consumable", "Food & Drink", "", 134400, 0, 5 end
    return instant(id)
end

env.Enable(ns)
local Restock = ns.Restock

--- Put these in the bags, { { id, count } }, and read them.
local function Carry(items)
    fake.bags[0] = {}
    for slot, item in ipairs(items) do
        fake.Put({ bag = 0, slot = slot, id = item[1], name = NAMES[item[1]], quality = 1, price = 1,
            count = item[2], stack = 20, class = 0, subclass = 5 })
    end
    ns.Bags:Scan()
end

--- How many of an item the window says to keep.
local function Kept(itemID)
    local kept = 0
    for _, row in ipairs(ns.Verdicts:Group("keep").rows) do
        if row.itemID == itemID then kept = kept + row.count end
    end
    return kept
end

local function Check(what, wanted)
    for itemID, count in pairs(wanted) do
        suite.check(("%s: %s"):format(what, NAMES[itemID]), Kept(itemID) == count, Kept(itemID))
    end
end

-- 1. In all, best first.
Restock:Set("food", 10)
Carry({ { JERKY, 1 }, { BREAD, 10 } })
suite.check("Have adds them up", Restock:Have("food") == 11, Restock:Have("food"))
Check("10 bread and 1 jerky", { [BREAD] = 10, [JERKY] = 0 })
Carry({ { BREAD, 10 }, { HAUNCH, 10 } })
Check("the higher level food first", { [HAUNCH] = 10, [BREAD] = 0 })
Carry({ { BREAD, 4 }, { BREAD, 5 }, { HAUNCH, 6 } })
Check("then enough of the next", { [HAUNCH] = 6, [BREAD] = 4 })

-- 4. The best is eaten or sold; bread's own count never moved.
Carry({ { BREAD, 10 }, { HAUNCH, 10 } })
Check("before", { [BREAD] = 0 })
Carry({ { BREAD, 10 } })
Check("the next best is kept again", { [BREAD] = 10 })

-- 3. Short of it.
Carry({ { BREAD, 3 }, { JERKY, 2 }, { HAUNCH, 4 } })
Check("short: all of it", { [BREAD] = 3, [JERKY] = 2, [HAUNCH] = 4 })
suite.check("and one short", Restock:Low()[1].need == 1, Restock:Low()[1].need)

-- 2. Water, apart from food.
Restock:Set("water", 5)
Carry({ { SPRING, 5 }, { MILK, 5 }, { BREAD, 10 } })
Check("water in all", { [MILK] = 5, [SPRING] = 0, [BREAD] = 10 })

-- 5. A food with a line of its own.
Restock:Set(JERKY, 2)
Carry({ { JERKY, 2 }, { HAUNCH, 10 } })
Check("its own line keeps it", { [JERKY] = 2, [HAUNCH] = 10 })
Restock:Set(JERKY, 0)
Check("off the list again", { [JERKY] = 0, [HAUNCH] = 10 })

-- 6. A level still loading.
Carry({})
loading[HAUNCH] = true
Carry({ { BREAD, 10 }, { HAUNCH, 10 } })
Check("still loading: nothing let go", { [BREAD] = 10, [HAUNCH] = 10 })
loading[HAUNCH] = nil
env.Fire("GET_ITEM_INFO_RECEIVED", HAUNCH, true)
Check("loaded: in all again", { [HAUNCH] = 10, [BREAD] = 0 })

level = nil
Carry({ { BREAD, 10 }, { CHOP, 10 } })
Check("the character's level can't be read", { [BREAD] = 10, [CHOP] = 10 })
level = 10

-- 7. A level-up with food for the next level in the bags.
Carry({ { BREAD, 10 }, { CHOP, 10 }, { SPRING, 1 } })
Check("before the level-up", { [BREAD] = 10 })
level = 11
env.Fire("PLAYER_LEVEL_UP", 11)
Check("after it", { [CHOP] = 10, [BREAD] = 0 })
Carry({ { BREAD, 10 }, { SPRING, 1 } })
Check("the better food gone", { [BREAD] = 10 })

suite.done()
