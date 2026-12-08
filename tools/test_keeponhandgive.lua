-- Tradeskills' Keep on Hand holds the bank's copies from restock jobs too
-- (a bug pass, 2026-12-08). KeepOnHand:Here names only the bag copies the
-- keep still needs, after the character's own bank. Restock.Giveable and
-- Errands:PastKeep count the bags and the bank against the keep, so with
-- 10 carried, 10 banked and a Keep on Hand of 20, a restock job mailed
-- 10 away, and with all 20 in the bank it took them all out to mail.
-- Both now hold what KeepOnHand:KeptHere names: the keep less what the
-- other characters hold, wherever on this character the copies are.

local env = dofile(lfs_cwd .. "/tools/testenv.lua")
local suite = env.NewSuite("keeponhandgive")

local ns = env.Load()
local BANDAGE = 1251
local fake = env.FakeBags({})
fake.bags[-1] = {}
_G.C_Container.GetContainerNumSlots = function(bag)
    if bag == 0 or bag == -1 then return fake.numSlots end
    return 0
end
fake.info[BANDAGE] = { id = BANDAGE, name = "Linen Bandage", price = 5, stack = 20 }

local MIRA, ANA = "Player-1-0000AAAA", "Player-1-0000BBBB"
local playing = MIRA
_G.UnitGUID = function(unit) if unit == "player" then return playing end end
_G.UnitName = function() return ({ [MIRA] = "Mira", [ANA] = "Ana" })[playing] end
_G.UnitLevel = function() return 20 end

local anaBags, anaBank = 10, 10
local keep = nil
-- Keep on Hand as Tradeskills counts it: nobody but Ana holds any.
local function Carried() return ns.Bags:Carried(BANDAGE) end
_G.BlackthornesTS = {
    Butler = {
        Advise = function() return nil end,
        Holdings = function()
            return {
                { key = MIRA, name = "Mira Vale", short = "Mira Vale", isCurrent = playing == MIRA,
                  playing = playing == MIRA, bags = {}, bank = {}, mail = {} },
                { key = ANA, name = "Ana Stone", short = "Ana Stone", isCurrent = playing == ANA,
                  playing = playing == ANA, bags = { [BANDAGE] = anaBags }, bank = { [BANDAGE] = anaBank }, mail = {} },
            }
        end,
    },
    KeepOnHand = {
        Here = function(_, id)
            if id ~= BANDAGE or not keep then return nil end
            local have = Carried() + anaBank
            return math.max(0, keep - (have - Carried())), keep
        end,
        KeptHere = function(_, id)
            if id ~= BANDAGE or not keep then return 0 end
            return keep
        end,
    },
}

env.Enable(ns)
local Restock = ns.Restock

local function Fresh()
    ns.Bags:Scan()
    ns.KeepAcross.read = nil
    Restock.lowKey, Restock.offerKey, Restock.sourcesKey = nil, nil, nil
    ns.Verdicts:Changed(true)
end

local function Planned()
    local total = 0
    for _, plan in ipairs(Restock:MailPlan()) do
        for _, item in ipairs(plan.items) do
            if item.itemID == BANDAGE then total = total + item.count end
        end
    end
    return total
end

-- Mira asks Ana for 10 bandages.
Restock:Set(BANDAGE, 10)
Fresh()
suite.check("Mira asks Ana", Restock:Ask(BANDAGE, { key = ANA, name = "Ana Stone" }, 10) == true)

-- On Ana: 10 in her bags, 10 in the bank.
playing = ANA
fake.Put({ bag = 0, slot = 1, id = BANDAGE, name = "Linen Bandage", count = 10, price = 5, stack = 20 })
Fresh()
suite.check("no keep: the 10 go", Planned() == 10, Planned())

-- Keep on Hand 20: every copy she holds stays.
keep = 20
Fresh()
suite.check("Keep on Hand 20 holds the bags and the bank", Restock.Giveable(BANDAGE) == 0,
    Restock.Giveable(BANDAGE))
suite.check("so nothing is mailed", Planned() == 0, Planned())

-- Keep on Hand 15: 5 can go.
keep = 15
Fresh()
suite.check("Keep on Hand 15: 5 can go", Planned() == 5, Planned())

-- All 20 in the bank, the bank open: none come out to be mailed.
keep = 20
fake.bags[0][1] = nil
anaBank = 20
for slot = 1, 2 do
    fake.Put({ bag = -1, slot = slot, id = BANDAGE, name = "Linen Bandage", count = 10, price = 5, stack = 20 })
end
Fresh()
env.Fire("BANKFRAME_OPENED")
local wants = ns.Errands:PastKeep({ [BANDAGE] = 10 })
suite.check("all 20 banked: none come out for the job", wants[BANDAGE] == nil, tostring(wants[BANDAGE]))
suite.check("nor in what Take from bank moves", ns.Errands:BankWants()[BANDAGE] == nil,
    tostring(ns.Errands:BankWants()[BANDAGE]))
keep = 15
wants = ns.Errands:PastKeep({ [BANDAGE] = 10 })
suite.check("Keep on Hand 15: 5 come out", wants[BANDAGE] == 5, tostring(wants[BANDAGE]))

-- An older Tradeskills without KeptHere still keeps what Here names.
keep = 20
_G.BlackthornesTS.KeepOnHand.KeptHere = nil
wants = ns.Errands:PastKeep({ [BANDAGE] = 10 })
suite.check("an older Tradeskills: as before", wants[BANDAGE] == 10, tostring(wants[BANDAGE]))
env.Fire("BANKFRAME_CLOSED")

_G.BlackthornesTS = nil
suite.done()
