-- A restock job never mails away what the giving character keeps (an
-- audit, 2026-12-07). Two characters each asked one character for the
-- same item, and each saw the whole spare amount; Fill Mail then took the
-- items from the giver's bags with no look at its own Keep number.
--
-- What must hold:
--   1. An ask already waiting on a character counts against what it can
--      spare, so a second character is not offered the same copies.
--   2. On the giver, the restock rows and the mail send no more than it
--      carries and banks past what it keeps, however many asks wait.
--   3. A giver that used some since the ask sends only what is still past
--      its keep, and nothing when none is.

local env = dofile(lfs_cwd .. "/tools/testenv.lua")
local suite = env.NewSuite("restockkeep")

local ns = env.Load()
local BANDAGE = 1251
local fake = env.FakeBags({})
fake.info[BANDAGE] = { id = BANDAGE, name = "Linen Bandage", price = 5, stack = 20 }

local MIRA, ANA, CORA = "Player-1-0000AAAA", "Player-1-0000BBBB", "Player-1-0000CCCC"
local playing = MIRA
_G.UnitGUID = function(unit) if unit == "player" then return playing end end
_G.UnitName = function() return ({ [MIRA] = "Mira", [ANA] = "Ana", [CORA] = "Cora" })[playing] end
_G.UnitLevel = function() return 20 end

local anaBags, anaBank = 30, 10
_G.BlackthornesTS = { Butler = {
    Advise = function() return nil end,
    Holdings = function()
        return {
            { key = MIRA, name = "Mira Vale", short = "Mira Vale", isCurrent = playing == MIRA,
              playing = playing == MIRA, bags = {}, bank = {}, mail = {} },
            { key = ANA, name = "Ana Stone", short = "Ana Stone", isCurrent = playing == ANA,
              playing = playing == ANA, bags = { [BANDAGE] = anaBags }, bank = { [BANDAGE] = anaBank }, mail = {} },
            { key = CORA, name = "Cora Lee", short = "Cora Lee", isCurrent = playing == CORA,
              playing = playing == CORA, bags = {}, bank = {}, mail = {} },
        }
    end,
} }

env.Enable(ns)
local Restock = ns.Restock

local function Fresh()
    ns.Bags:Scan()
    ns.KeepAcross.read = nil
    Restock.lowKey, Restock.offerKey, Restock.sourcesKey = nil, nil, nil
    ns.Verdicts:Changed(true)
end

local function AnaSource()
    for _, source in ipairs(Restock:Sources({ item = BANDAGE, need = 10 })) do
        if source.alt and source.alt.key == ANA then return source end
    end
end

-- Ana keeps 30 of her 40 bandages. Mira and Cora each keep 10.
ns.KeepHere:Set(BANDAGE, 30, ANA)
Restock:Set(BANDAGE, 10)
Fresh()

-- 1. Mira asks first: Ana can spare 10.
local source = AnaSource()
suite.check("Ana can spare 10 for Mira", source and source.count == 10, source and source.count)
suite.check("Mira asks for them", source and Restock:Ask(BANDAGE, source.alt, 10) == true)

-- Then Cora: those 10 are already promised to Mira.
playing = CORA
Fresh()
Restock:Set(BANDAGE, 10)
Fresh()
source = AnaSource()
suite.check("Cora isn't offered what Ana promised Mira", source == nil, source and source.count)

-- An ask Cora made before (an older save) still waits on Ana.
Restock:Ask(BANDAGE, { key = ANA, name = "Ana Stone" }, 10)
suite.check("two asks wait on Ana", #ns.db.restockAsks == 2, #ns.db.restockAsks)

-- 2. On Ana, at the mailbox: 30 in her bags, 10 in the bank.
playing = ANA
fake.Put({ bag = 0, slot = 1, id = BANDAGE, name = "Linen Bandage", count = 20, price = 5, stack = 20 })
fake.Put({ bag = 0, slot = 2, id = BANDAGE, name = "Linen Bandage", count = 10, price = 5, stack = 20 })
Fresh()
local function Planned()
    local total = 0
    for _, plan in ipairs(Restock:MailPlan()) do
        for _, item in ipairs(plan.items) do
            if item.itemID == BANDAGE then total = total + item.count end
        end
    end
    return total
end
local function Mailed()
    local total = 0
    for _, recipient in ipairs(ns.Errands:Recipients()) do
        local item = recipient.byID[BANDAGE]
        if item then total = total + item.count end
    end
    return total
end
local function RowsTotal()
    local total = 0
    for _, row in ipairs(Restock:Rows()) do
        if row.ask then total = total + (row.count or row.ask.count) end
    end
    return total
end
suite.check("the mail plan sends only what Ana can spare", Planned() == 10, Planned())
suite.check("so does Fill Mail", Mailed() == 10, Mailed())
suite.check("and the rows say the same", RowsTotal() == 10, RowsTotal())
local first = Restock:Rows()[1]
suite.check("the first ask gets the 10", first and first.ask and first.count == 10
    and env.Plain(Restock.RowName(first)) == "Mail 10 Linen Bandage to Mira Vale",
    first and env.Plain(Restock.RowName(first)))

-- 3. Ana used 15 since: 15 in her bags, 10 in the bank, keeps 30.
fake.bags[0][2] = nil
fake.bags[0][1] = { bag = 0, slot = 1, id = BANDAGE, name = "Linen Bandage", count = 15, price = 5, stack = 20 }
Fresh()
suite.check("nothing past her keep: nothing in the mail", Planned() == 0 and Mailed() == 0, Planned())
suite.check("and no restock row", RowsTotal() == 0, RowsTotal())
suite.check("the asks still wait", #ns.db.restockAsks == 2, #ns.db.restockAsks)

-- With no keep of her own, every ask goes as before.
ns.KeepHere:Set(BANDAGE, 0, ANA)
Fresh()
suite.check("no keep: both asks are mailed", Planned() == 20 and Mailed() == 20, Planned())

_G.BlackthornesTS = nil
suite.done()
