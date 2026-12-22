-- The restock list, part 2 (the owner said "build 1-10", 2026-11-26): where
-- else a low line can come from, in order of cost.
--
-- What must hold:
--   1. Your own bank first: "Your bank has 3."
--   2. Another character who can spare some (past what it keeps): "Ana
--      Stone has 40 in the bank." and Add a Job, which saves an ask.
--      Never the character playing.
--   3. On that character the ask is a RESTOCK row with Fill Mail at a
--      mailbox, a mail recipient and a take from the bank; it goes once
--      mailed, and the one who asked drops it once it has enough.
--   4. A craft one of your characters can make: "NAME can make them." and
--      Queue, which queues enough crafts in Tradeskills.
--   5. The auction house: the price, and Search only at the auction house.
--      Nothing is bought.

local env = dofile(lfs_cwd .. "/tools/testenv.lua")
local suite = env.NewSuite("restocksources")

local ns = env.Load()
local POTION, BANDAGE, SILK = 929, 1251, 4306
local fake = env.FakeBags({
    { bag = 0, slot = 1, id = POTION, name = "Healing Potion", count = 1, price = 100, stack = 5, class = 0, subclass = 1 },
    { bag = 0, slot = 2, id = SILK, name = "Silk Bandage", count = 2, price = 10, stack = 20, class = 0, subclass = 7 },
})
fake.info[BANDAGE] = { id = BANDAGE, name = "Linen Bandage", price = 5, stack = 20 }

local MIRA, ANA = "Player-1-0000AAAA", "Player-1-0000BBBB"
local playing = MIRA
_G.UnitGUID = function(unit) if unit == "player" then return playing end end
_G.UnitName = function() return playing == MIRA and "Mira" or "Ana" end
_G.UnitLevel = function() return 20 end

local holdings
local function Holdings()
    return {
        { key = MIRA, name = "Mira Vale", short = "Mira Vale", isCurrent = playing == MIRA, playing = playing == MIRA,
          bags = playing == MIRA and { [POTION] = 1, [SILK] = 2 } or {}, bank = { [POTION] = 3 }, mail = {} },
        { key = ANA, name = "Ana Stone", short = "Ana Stone", isCurrent = playing == ANA, playing = playing == ANA,
          bags = playing == ANA and { [BANDAGE] = 40 } or {}, bank = playing == ANA and {} or { [BANDAGE] = 40 }, mail = {} },
    }
end
local queued, searched, makers = {}, nil, nil
_G.BlackthornesTS = { Butler = {
    Advise = function() return nil end,
    Holdings = function() return holdings and holdings() end,
    MakersOf = function(_, itemID) return makers and makers[itemID] end,
    QueueCraft = function(_, recipeID, crafts) queued[recipeID] = crafts return true end,
    SearchAuctions = function(_, items) searched = items return true, "all" end,
} }
holdings = Holdings
_G.BlackthornesTS_API = { GetPrice = function(itemID) return itemID == SILK and 210 or nil end }

env.Enable(ns)
local Restock, UI = ns.Restock, ns.UI

local function Fresh()
    ns.Bags:Scan()
    ns.KeepAcross.read = nil
    Restock.lowKey, Restock.offerKey, Restock.sourcesKey = nil, nil, nil
    ns.Verdicts:Changed(true)
end
Fresh()

local function RowFor(item)
    for _, row in ipairs(Restock:Rows()) do
        if (row.low and row.low.item == item) or (row.ask and row.ask.itemID == item) then return row end
    end
    return nil
end

Restock:Set(POTION, 5)
Restock:Set(BANDAGE, 20)
Restock:Set(SILK, 10)
Fresh()

-- 1. Your own bank first.
local potion = RowFor(POTION)
suite.check("the potion is low", potion ~= nil and potion.low.need == 4)
suite.check("your bank comes first", env.Plain(Restock.RowReason(potion)):find("^Your bank has 3%.") ~= nil,
    env.Plain(Restock.RowReason(potion)))

-- 1b. At the bank the row takes them out: exactly what is short, a whole
--     stack first and the rest split off a bigger one.
do
    suite.check("no Take away from the bank", Restock.RowAction(potion) == nil)
    ns.Errands.bankOpen = true
    local take = Restock.RowAction(potion)
    suite.check("at the bank: Take, as many as it has", take and take.label == "Take 3", take and take.label)
    potion.sources[1].bank = 90
    take = Restock.RowAction(potion)
    suite.check("never more than is short", take and take.label == "Take 4", take and take.label)

    local E, bankBag, held = ns.Errands, 6, { [1] = 1, [2] = 1, [3] = 80 }
    local saveIDs, saveRead, saveShown, saveSlots = E.BankBagIDs, ns.Bags.ReadSlot, E.BankShown, _G.C_Container.GetContainerNumSlots
    E.BankBagIDs = function() return { bankBag } end
    E.BankShown = function() return true end
    _G.C_Container.GetContainerNumSlots = function(bag) return bag == bankBag and 4 or saveSlots(bag) end
    ns.Bags.ReadSlot = function(bag, slot)
        if bag ~= bankBag then return saveRead(bag, slot) end
        return held[slot] and { bag = bag, slot = slot, itemID = POTION, count = held[slot] } or nil
    end
    local slots = E:CountSlots(POTION, 4)
    suite.check("two small stacks go whole", #slots == 3 and not slots[1].take and not slots[2].take, #slots)
    suite.check("and the last 2 are split off", slots[3].slot == 3 and slots[3].take == 2 and slots[3].count == 80)
    suite.check("one that fits exactly goes whole", #E:CountSlots(POTION, 1) == 1 and not E:CountSlots(POTION, 1)[1].take)

    -- The click, acted out.
    local moves, holds, use, split = {}, ns.Bags.Holds, _G.C_Container.UseContainerItem, ns.KeepHere.Split
    ns.Bags.Holds = function(bag, slot, itemID) return held[slot] ~= nil and itemID == POTION end
    _G.C_Container.UseContainerItem = function(_, slot) moves[#moves + 1] = "use " .. slot held[slot] = nil end
    ns.KeepHere.Split = function(_, job)
        moves[#moves + 1] = "split " .. job.extra .. " of " .. job.count
        held[job.slot] = held[job.slot] - job.extra
        return true
    end
    suite.check("the click starts it", take.run() == true)
    suite.check("two whole stacks, then 2 more", table.concat(moves, ", ") == "use 1, use 2, split 2 of 80",
        table.concat(moves, ", "))
    suite.check("the rest stays in the bank", held[3] == 78, held[3])
    suite.check("and it is done", not E.moving)
    suite.check("the open bank is counted as it is now", E:BankTotals()[POTION] == 78, E:BankTotals()[POTION])
    ns.Bags:Scan()
    Restock.sourcesKey = nil
    suite.check("so the row knows", RowFor(POTION).sources[1].bank == 78, RowFor(POTION).sources[1].bank)
    held[3] = nil
    local reads, totals = 0, E.BankTotals
    E.BankTotals = function(self) reads = reads + 1 return totals(self) end
    Restock.sourcesKey = nil
    Restock:Rows()
    suite.check("every row shares one read of the bank", reads == 1, reads)
    E.BankTotals = totals
    Restock.sourcesKey = nil
    local left = RowFor(POTION).sources[1]
    suite.check("and an empty bank offers no Take", not (left and left.bank))
    held[3] = 78

    -- No empty slot, but a stack in the bags with room.
    local free = ns.KeepHere.FreeSlot
    ns.KeepHere.FreeSlot = function() return nil end
    local bag, slot = E.RoomFor(POTION, 4)
    suite.check("a part stack in the bags takes it", bag == 0 and slot == 1, tostring(bag) .. ":" .. tostring(slot))
    suite.check("never past a full stack", E.RoomFor(POTION, 5) == nil)
    ns.KeepHere.FreeSlot = free

    -- Full bags: the split has nowhere to go.
    ns.KeepHere.Split = function() return false end
    E:TakeCount(POTION, 4)
    suite.check("with no free slot it stops", not E.moving and held[3] == 78)
    ns.Bags.Holds, _G.C_Container.UseContainerItem, ns.KeepHere.Split = holds, use, split
    E.BankBagIDs, ns.Bags.ReadSlot, E.BankShown, _G.C_Container.GetContainerNumSlots = saveIDs, saveRead, saveShown, saveSlots
    E.bankOpen = false
    Fresh()
end

-- 2. Another character who can spare some.
local bandage = RowFor(BANDAGE)
suite.check("Ana can spare bandages", env.Plain(Restock.RowReason(bandage)) == "Ana Stone has 40 in the bank.",
    env.Plain(Restock.RowReason(bandage)))
local action = Restock.RowAction(bandage)
suite.check("with Add a Job", action and action.label == "Add a Job", action and action.label)
ns.KeepHere:Set(BANDAGE, 30, ANA)
Fresh()
suite.check("what Ana keeps herself isn't spare",
    env.Plain(Restock.RowReason(RowFor(BANDAGE))) == "Ana Stone has 10 in the bank.",
    env.Plain(Restock.RowReason(RowFor(BANDAGE))))
ns.KeepHere:Set(BANDAGE, 0, ANA)
Fresh()
bandage = RowFor(BANDAGE)
action = Restock.RowAction(bandage)
suite.check("the click saves an ask", action.run() == true and #ns.db.restockAsks == 1
    and ns.db.restockAsks[1].from == ANA and ns.db.restockAsks[1].count == 20
    and ns.db.restockAsks[1].toGUID == MIRA)
Fresh()
bandage = RowFor(BANDAGE)
suite.check("then says so", env.Plain(Restock.RowReason(bandage)):find("Asked Ana Stone to mail 20.", 1, true) ~= nil,
    env.Plain(Restock.RowReason(bandage)))
suite.check("and no second Add a Job", Restock.RowAction(bandage) == nil)
suite.check("never the character playing", Restock:Ask(BANDAGE, { key = MIRA, name = "Mira Vale", isCurrent = true }, 5) == false)
suite.check("the one playing doesn't do its own ask", #Restock:AsksHere() == 0)

-- 4. A craft one of yours can make.
makers = { [SILK] = { recipeID = 7929, per = 1, makers = { { short = "Ana Stone", playing = false } } } }
Fresh()
local silk = RowFor(SILK)
local reason = env.Plain(Restock.RowReason(silk))
suite.check("Ana can make silk bandages", reason:find("Ana Stone can make them.", 1, true) ~= nil, reason)
-- 5. The auction house: its price too.
suite.check("and the auction house price", reason:find("On the auction house, about 2s 10c each.", 1, true) ~= nil, reason)
action = Restock.RowAction(silk)
suite.check("away from the auction house: Queue", action and action.label == "Queue", action and action.label)
action.run()
suite.check("which queues enough crafts", queued[7929] == 8, queued[7929])
ns.Quests.auctionOpen = true
action = Restock.RowAction(silk)
suite.check("at the auction house: Search", action and action.label == "Search", action and action.label)
action.run()
suite.check("which searches for what's short", searched and searched[1].itemID == SILK and searched[1].count == 8)
suite.check("and buys nothing", fake.money == 0)
ns.Quests.auctionOpen = false

-- 3. On Ana: the ask is a mail.
playing = ANA
fake.bags[0][1], fake.bags[0][2] = nil, nil
fake.Put({ bag = 0, slot = 3, id = BANDAGE, name = "Linen Bandage", count = 20, price = 5, stack = 20 })
Fresh()
local asks = Restock:AsksHere()
suite.check("Ana sees Mira's ask", #asks == 1 and asks[1].to == "Mira Vale")
local ask = RowFor(BANDAGE)
suite.check("as a RESTOCK row", ask and ask.ask and env.Plain(Restock.RowName(ask)) == "Mail 20 Linen Bandage to Mira Vale",
    ask and env.Plain(Restock.RowName(ask)))
suite.check("saying why", Restock.RowReason(ask) == "Mira Vale runs low on these.")
local found
for _, recipient in ipairs(ns.Errands:Recipients()) do
    if recipient.to == "Mira Vale" then found = recipient end
end
suite.check("Mira is a mail recipient", found and found.byID[BANDAGE] and found.byID[BANDAGE].count == 20)
ns.Errands.mailOpen = true
local lines = UI:Lines()
local filled
for _, line in ipairs(lines) do
    if line.type == "restock" and UI.fillRows[line] == "Mira Vale" then filled = true end
end
suite.check("Fill Mail sits on the row at a mailbox", filled)
ns.Errands.mailOpen = false
fake.bags[0][3] = { bag = 0, slot = 3, id = BANDAGE, name = "Linen Bandage", count = 5, price = 5, stack = 20 }
Fresh()
suite.check("with too few in the bags, the bank gives the rest", ns.Errands:BankWants()[BANDAGE] == 15,
    ns.Errands:BankWants()[BANDAGE])
-- This character's own queued craft wants the same item (a bug pass,
-- 2026-12-01): the craft uses the 5 in the bags and wants 10 more, and
-- Mira still wants her 20. Take from bank took the bigger number, not both.
_G.BlackthornesTS.Butler.FromBank = function() return { [BANDAGE] = 10 } end
suite.check("an own craft and a job for the same item: the bank gives both", ns.Errands:BankWants()[BANDAGE] == 30,
    ns.Errands:BankWants()[BANDAGE])
_G.BlackthornesTS.Butler.FromBank = function() return { [SILK] = 4 } end
suite.check("a craft that wants something else changes nothing for the job",
    ns.Errands:BankWants()[BANDAGE] == 15 and ns.Errands:BankWants()[SILK] == 4, ns.Errands:BankWants()[BANDAGE])
_G.BlackthornesTS.Butler.FromBank = nil
-- A mail that carried fewer than asked (a bug pass, 2026-12-07): Ana had
-- 5 in her bags and the rest in the bank. The 5 went and the whole ask
-- was dropped, so Mira stayed 15 short with no job left.
Restock:Mailed("Mira Vale", { [BANDAGE] = 5 })
suite.check("a mail of 5 of the 20 keeps the ask", #ns.db.restockAsks == 1, #ns.db.restockAsks)
suite.check("for the 15 still owed", ns.db.restockAsks[1] and ns.db.restockAsks[1].count == 15,
    ns.db.restockAsks[1] and ns.db.restockAsks[1].count)
Restock:Mailed("Mira Vale", { [SILK] = 3 })
suite.check("a mail without the item changes nothing", #ns.db.restockAsks == 1 and ns.db.restockAsks[1].count == 15)
Restock:Mailed("Mira Vale", { [BANDAGE] = 15 })
suite.check("once the rest is mailed, the ask goes", #ns.db.restockAsks == 0, #ns.db.restockAsks)
Restock:Ask(BANDAGE, { key = MIRA, name = "Mira Vale" }, 20)
ns.db.restockAsks[1].from, ns.db.restockAsks[1].fromName = ANA, "Ana Stone"
ns.db.restockAsks[1].to, ns.db.restockAsks[1].toGUID = "Mira Vale", MIRA
Restock:Mailed("Mira Vale", nil)
suite.check("a mail that can't be read is trusted", #ns.db.restockAsks == 0, #ns.db.restockAsks)
ns.db.restockAsks = {}

-- 3. Back on Mira: an ask she no longer needs goes.
playing = MIRA
Restock:Ask(BANDAGE, { key = ANA, name = "Ana Stone" }, 20)
fake.Put({ bag = 0, slot = 4, id = BANDAGE, name = "Linen Bandage", count = 20, price = 5, stack = 20 })
Fresh()
Restock:Rows()
suite.check("with enough now, Mira's ask goes", #ns.db.restockAsks == 0, #ns.db.restockAsks)

-- What Ana keeps as "Food for my level" isn't spare either (a bug pass,
-- 2026-12-07): Mira asked for the jerky by name and Ana's own food was
-- counted as spare.
local JERKY = 117
fake.info[JERKY] = { id = JERKY, name = "Tough Jerky", price = 1, stack = 20, class = 0, subclass = 5 }
_G.C_Spell = { GetSpellName = function(id) return id == 433 and "Food" or id == 430 and "Drink" or nil end }
C_Item.GetItemSpell = function(id) if id == JERKY then return "Food", 433 end end
Restock.Forget()
local base = Holdings
holdings = function()
    local list = base()
    list[2].bags, list[2].bank = { [JERKY] = 20 }, {}
    return list
end
Restock:Set(JERKY, 20)
Fresh()
local jerky = RowFor(JERKY)
suite.check("Ana can spare jerky with no food line",
    jerky and env.Plain(Restock.RowReason(jerky)) == "Ana Stone has 20 in their bags.",
    jerky and env.Plain(Restock.RowReason(jerky)))
ns.db.restock[ANA] = { name = "Ana Stone", lines = { { item = "food", keep = 20 } } }
Fresh()
jerky = RowFor(JERKY)
suite.check("food Ana keeps for her level isn't spare",
    jerky and env.Plain(Restock.RowReason(jerky)):find("Ana Stone", 1, true) == nil,
    jerky and env.Plain(Restock.RowReason(jerky)))
suite.check("so no Add a Job", jerky and Restock.RowAction(jerky) == nil)
ns.db.restock[ANA].lines[1].keep = 15
Fresh()
jerky = RowFor(JERKY)
suite.check("past her food number, the rest is spare",
    jerky and env.Plain(Restock.RowReason(jerky)) == "Ana Stone has 5 in their bags.",
    jerky and env.Plain(Restock.RowReason(jerky)))
holdings = base
_G.C_Spell, C_Item.GetItemSpell = nil, nil
Restock.Forget()

-- The next suite starts with no Tradeskills.
_G.BlackthornesTS, _G.BlackthornesTS_API = nil, nil

suite.done()
