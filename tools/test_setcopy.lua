-- A player's report (2026-11-27): a new crafted pair of Toughened Leather
-- Gloves was kept as "In your equipment set" while the set's own pair was
-- worn. Butler read sets by item, so every copy counted.
--
-- What must hold:
--   1. With the set's copy worn, a bag copy is judged like any other item.
--   2. With none worn, every bag copy is kept (we can't tell which is the
--      set's without asking where it is, which crashed the game on a Mac).
--   3. A set that holds two of the item keeps a bag copy while only one
--      is worn.

local env = dofile(lfs_cwd .. "/tools/testenv.lua")
local suite = env.NewSuite("setcopy")

local ns = env.Load()
env.FakeBags({
    { bag = 0, slot = 1, id = 4253, name = "Toughened Leather Gloves", quality = 2, price = 400 },
    { bag = 0, slot = 2, id = 4253, name = "Toughened Leather Gloves", quality = 2, price = 400 },
})
local worn = { [10] = 4253 }
GetInventoryItemID = function(unit, slot) return unit == "player" and worn[slot] or nil end
local setItems = { [10] = 4253 }
C_EquipmentSet = {
    GetEquipmentSetIDs = function() return { 3 } end,
    GetEquipmentSetInfo = function(id) return id == 3 and "Tank" or nil end,
    GetItemIDs = function(id) return id == 3 and setItems or {} end,
}
env.Enable(ns)
local Verdicts = ns.Verdicts
local SET_WORDS = "In your Tank equipment set"

local function Why(slot) return select(2, Verdicts:Judge(ns.Bags.ReadSlot(0, slot))) end
local function Again()
    Verdicts:SetsChanged()
    Verdicts:Changed(true)
end

-- 1.
Again()
suite.check("with the set's pair worn, a bag pair is not held for the set",
    Why(1) ~= SET_WORDS, tostring(Why(1)))
suite.check("nor the other bag pair", Why(2) ~= SET_WORDS, tostring(Why(2)))

-- 2.
worn = {}
Again()
suite.check("with none worn, the first bag pair is kept", Why(1) == SET_WORDS, tostring(Why(1)))
suite.check("and the second", Why(2) == SET_WORDS, tostring(Why(2)))

-- 3.
worn = { [11] = 4253 }
setItems = { [11] = 4253, [12] = 4253 }
Again()
suite.check("a set needing two keeps a bag copy while one is worn", Why(1) == SET_WORDS, tostring(Why(1)))
worn = { [11] = 4253, [12] = 4253 }
Again()
suite.check("with both worn, a bag copy is free", Why(1) ~= SET_WORDS, tostring(Why(1)))

C_EquipmentSet, GetInventoryItemID = nil, nil
suite.done()
