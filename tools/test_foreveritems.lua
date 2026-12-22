-- The Forever client's own game tables standing in where the client has not
-- loaded an item yet (Data/ForeverItems.lua, tools/make_forever_items.py).
--
-- What must hold:
--   1. The live game wins: item info, and the tooltip over item info.
--   2. An item the client has not loaded gets the table's sell price, is
--      still asked for, and the live price replaces it once it loads.
--   3. An item the tables don't know stays "still loading" (nil).
--   4. A bag's family comes from the client; only when it gives none does
--      the table say, by the bag's own item.
--   5. A quiver the client gives no family for is still found for ammo.

local env = dofile(lfs_cwd .. "/tools/testenv.lua")
local suite = env.NewSuite("foreveritems")

local ns = env.Load()
local fake = env.FakeBags({
    { bag = 0, slot = 1, id = 2589, name = "Linen Cloth", quality = 1, price = 20, count = 5 },
})
local Items = ns.Items

-- 1. The data loads and holds what the generator wrote.
suite.check("the table is loaded", type(ns.ForeverItems) == "table" and type(ns.ForeverItems.SELL) == "table")
suite.check("Linen Cloth has a price there", ns.ForeverItems.SELL[2589] == 13, ns.ForeverItems.SELL[2589])
suite.check("Light Quiver holds arrows", ns.ForeverItems.BAGS[2101] == 1)
suite.check("Small Ammo Pouch holds bullets", ns.ForeverItems.BAGS[2102] == 2)

-- Live item info beats the table.
Items:Forget()
suite.check("item info wins over the table", Items:SellPrice(2589) == 20, Items:SellPrice(2589))

-- The tooltip wins over both.
_G.C_TooltipInfo = { GetItemByID = function(id)
    if id == 2589 then return { lines = { { type = 11, price = 7 } } } end
end }
Items:Forget()
suite.check("the tooltip wins over everything", Items:SellPrice(2589) == 7, Items:SellPrice(2589))
_G.C_TooltipInfo = nil

-- 2. Not loaded yet: Silk Cloth (4306) has no item info.
Items:Forget()
fake.requested = nil
Items.waiting = {}
suite.check("an unloaded item gets the table's price", Items:SellPrice(4306) == 150, Items:SellPrice(4306))
suite.check("and is still asked for", fake.requested == 4306, fake.requested)

-- It loads with a different price: the live one replaces the table's.
fake.info[4306] = { id = 4306, name = "Silk Cloth", quality = 1, price = 120 }
suite.check("the live price replaces it once loaded", Items:SellPrice(4306) == 120, Items:SellPrice(4306))

-- 3. Unknown to the tables and not loaded: still loading.
Items:Forget()
suite.check("an item nobody knows stays unjudged", Items:SellPrice(999999) == nil)

-- Item info without a sell price falls back to the table, then 0.
fake.info[2592] = { id = 2592, name = "Wool Cloth", quality = 1, price = false }
local itemInfo = C_Item.GetItemInfo
C_Item.GetItemInfo = function(id)
    if id == 2592 then return "Wool Cloth", "link", 1, 1, 1, "Misc", "Misc", 20, "", 134400, nil end
    return itemInfo(id)
end
Items:Forget()
suite.check("no price in item info: the table's", Items:SellPrice(2592) == 33, Items:SellPrice(2592))

-- 4. Bag family.
local bagItem = { [1] = 2101 }
_G.C_Container.ContainerIDToInventoryID = function(bag) return 30 + bag end
_G.GetInventoryItemID = function(_, slot) return bagItem[slot - 30] end
suite.check("the table names the quiver in bag 1", Items.TableBagFamily(1) == 1, Items.TableBagFamily(1))
suite.check("a bag it doesn't know is nil", Items.TableBagFamily(2) == nil)
suite.check("the backpack is never asked", Items.TableBagFamily(0) == nil)

-- 5. A hunter with a bow and a quiver whose family the client won't say.
_G.UnitClass = function() return "Hunter", "HUNTER" end
C_Item.GetItemInfoInstant = function(id)
    if id == 2504 then return id, "Weapon", "Bow", "", 134400, 2, 2 end
    return id, "Misc", "Misc", "", 134400, 15, 0
end
_G.GetInventoryItemID = function(_, slot)
    if slot == 18 then return 2504 end
    return bagItem[slot - 30]
end
_G.C_Container.GetContainerNumFreeSlots = function(bag)
    if bag == 1 then return 3, nil end
    return 0, 0
end
local bag = ns.Ammo:Bag()
suite.check("the quiver is found from the table", bag ~= nil and bag.bag == 1 and bag.holds == "arrow")

-- The client's own family wins over the table: it says bullets.
_G.C_Container.GetContainerNumFreeSlots = function(b)
    if b == 1 then return 3, 2 end
    return 0, 0
end
bag = ns.Ammo:Bag()
suite.check("the client's family wins", bag ~= nil and bag.holds == "bullet")

-- 6. A table left behind by a game build. Forever lowered Golem Heart and
-- Maker's Spark from 2g 50c to 50s in build 71346, and the shipped table
-- still said 2g 50c a week later: before the item loaded, Butler called it
-- worth five times what a vendor pays. The table names the build it was read
-- from, and these prices fail the run if an older table comes back.
suite.check("the table names its build", type(ns.ForeverItems.BUILD) == "number", ns.ForeverItems.BUILD)
suite.check("read from build 71346 or newer", (tonumber(ns.ForeverItems.BUILD) or 0) >= 71346, ns.ForeverItems.BUILD)
-- The prices are kept as text and read a line at a time as items are asked
-- for, so a count can't be taken with pairs() (the probe's report).
suite.check("the table says how many prices it holds", (tonumber(ns.ForeverItems.SELL_COUNT) or 0) > 10000,
    ns.ForeverItems.SELL_COUNT)
suite.check("an item with no price has none", ns.ForeverItems.SELL[1] == nil and ns.ForeverItems.SELL[99999999] == nil)
suite.check("nor has a thing that is no item", ns.ForeverItems.SELL["2589"] == nil and ns.ForeverItems.SELL[2589.5] == nil)
suite.check("asked again, the same price", ns.ForeverItems.SELL[2589] == 13, ns.ForeverItems.SELL[2589])

-- The class spells are made for the class asked for only.
local held = 0
for _ in pairs(ns.CLASS_SPELLS) do held = held + 1 end
suite.check("no class spells are made before they are asked for", held == 0, held)
local mage = ns.CLASS_SPELLS.MAGE
suite.check("a mage's list is there when asked", type(mage) == "table" and #mage > 100, mage and #mage)
suite.check("and made once", ns.CLASS_SPELLS.MAGE == mage)
suite.check("a class nobody has gives nothing", ns.CLASS_SPELLS.TINKER == nil)
suite.check("Golem Heart pays 50s", ns.ForeverItems.SELL[273127] == 5000, ns.ForeverItems.SELL[273127])
suite.check("Maker's Spark pays 50s", ns.ForeverItems.SELL[273128] == 5000, ns.ForeverItems.SELL[273128])
Items:Forget()
suite.check("an unloaded Golem Heart stands in at 50s", Items:SellPrice(273127) == 5000, Items:SellPrice(273127))

suite.done()
