-- Keep on This Character splits a stack (keep 5 of 20) into the last free
-- slot. The bags are then full, and the trash can must not tell the player
-- to stack the two halves again: a click there undid the split and Butler
-- split once more, up to four times a window opening (a bug pass,
-- 2026-12-14). The can offers to stack only stacks with one verdict.
local env = dofile(lfs_cwd .. "/tools/testenv.lua")
local suite = env.NewSuite("trashsplit")

local ns = env.Load()
local LEATHER = 902
local fake = env.FakeBags({
    { bag = 0, slot = 1, id = 701, name = "Broken Fang", quality = 0, price = 12, count = 1, stack = 1 },
    { bag = 0, slot = 2, id = LEATHER, name = "Heavy Leather", count = 20, price = 15, stack = 20 },
})
fake.numSlots = 3
_G.UnitGUID = function(unit) if unit == "player" then return "Player-1-0000AAAA" end end
_G.UnitName = function() return "Ana Thornfield" end
_G.C_Container.GetContainerNumFreeSlots = function(bag)
    if bag ~= 0 then return 0, 0 end
    local free = 0
    for slot = 1, fake.numSlots do if not fake.bags[0][slot] then free = free + 1 end end
    return free, 0
end
local splits = 0
_G.C_Container.SplitContainerItem = function(bag, slot, count)
    splits = splits + 1
    fake.held = { bag = bag, slot = slot, count = count }
end
_G.C_Container.PickupContainerItem = function(bag, slot)
    local held = fake.held
    local there = fake.bags[bag][slot]
    if not held then
        if there then fake.held = { bag = bag, slot = slot, count = there.count } end
        return
    end
    local from = fake.bags[held.bag][held.slot]
    if not there then
        fake.Put({ bag = bag, slot = slot, id = from.id, name = from.name, count = held.count,
            price = from.price, stack = from.stack })
    elseif there.id == from.id then
        there.count = there.count + held.count
    else
        return
    end
    from.count = from.count - held.count
    if from.count <= 0 then fake.bags[held.bag][held.slot] = nil end
    fake.held = nil
end
_G.CursorHasItem = function() return fake.held ~= nil end
_G.GetCursorInfo = function() return fake.held and "item" or nil end

env.BagWindow(3, true)

env.Enable(ns)
local Trash, KeepHere, Verdicts = ns.Trash, ns.KeepHere, ns.Verdicts
env.Fire("PLAYER_ENTERING_WORLD")
Verdicts:SetChoice(LEATHER, "sell")
KeepHere:Set(LEATHER, 5)

local function Look()
    ns.UI:Hide()
    ns.UI:Show()
    Verdicts:Groups()
    ns.Bags:Scan()
    env.Fire("BAG_UPDATE_DELAYED")
end
Look()
suite.check("Butler split 15 off into the free slot", splits == 1 and fake.bags[0][2].count == 5
    and fake.bags[0][3] and fake.bags[0][3].count == 15, splits)

local pick = Trash.can and Trash.can:IsShown() and Trash.pick
suite.check("the can does not say to stack what Butler just split",
    not (pick and pick.merge and pick.entry.itemID == LEATHER))
suite.check("the can sits on the junk instead", pick and pick.entry and pick.entry.itemID == 701,
    pick and pick.entry and pick.entry.itemID)
suite.done()
