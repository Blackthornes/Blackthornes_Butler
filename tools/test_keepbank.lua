-- Keep on This Character counts the bank (a player asked; the owner,
-- 2026-12-22, on by default): with 10 in the bank a Keep of 10 kept 10 more
-- in the bags, batch after batch. What the bank holds comes off the number
-- first; a bank never seen counts as empty; and copies that would only go
-- to the bank stay in the bags, as before.

local env = dofile(lfs_cwd .. "/tools/testenv.lua")
local suite = env.NewSuite("keepbank")

local ns = env.Load()
local ELIXIR, BANK = 901, 6
local fake = env.FakeBags({
    { bag = 0, slot = 1, id = ELIXIR, name = "Elixir of Agility", count = 10, price = 30, stack = 10 },
    { bag = 0, slot = 2, id = ELIXIR, name = "Elixir of Agility", count = 10, price = 30, stack = 10 },
})
_G.UnitGUID = function(unit) if unit == "player" then return "Player-1-0000AAAA" end end
_G.UnitName = function() return "Ana Thornfield" end
env.Enable(ns)
local KeepHere, Verdicts, UI = ns.KeepHere, ns.Verdicts, ns.UI

-- The bank as Butler last saw it.
local function Bank(count)
    local items = count > 0 and { { itemID = ELIXIR, count = count } } or {}
    ns.BagView:KeepBank(items, true)
end

local function Count(verdict)
    local count, reason = 0, nil
    for _, group in ipairs(Verdicts:Groups()) do
        for _, row in ipairs(group.rows) do
            if row.itemID == ELIXIR and row.verdict == verdict then
                count, reason = count + row.count, row.reason
            end
        end
    end
    return count, reason
end

suite.check("on by default", KeepHere:CountsBank() == true)
suite.check("nothing saved before it is set", ns.db.keepCountsBank == nil)

UI:Show()
Verdicts:SetChoice(ELIXIR, "sell")
KeepHere:Set(ELIXIR, 10)
suite.check("a bank never seen counts as empty", Count("keep") == 10 and Count("sell") == 10)

-- The bank's count moving is enough: no bag moved, nothing else was set.
Bank(10)
suite.check("ten in the bank: none kept in the bags", Count("keep") == 0 and Count("sell") == 20, Count("sell"))
suite.check("the number itself is untouched", KeepHere:Count(ELIXIR) == 10)
suite.check("what the character keeps in all is still ten", KeepHere:OnCharacter(ELIXIR) == 10)
suite.check("only the spare can be given away", ns.Restock.Giveable(ELIXIR) == 20, ns.Restock.Giveable(ELIXIR))

fake.bags[0][1].count, fake.bags[0][2].count = 6, 4
ns.Bags:Scan()
Bank(4)
local kept, reason = Count("keep")
suite.check("four in the bank: six kept here", kept == 6 and Count("sell") == 4, kept)
suite.check("the row says the player's number", reason == "Keeping 10 on this character", reason)
Bank(0)
suite.check("the bank emptied: all ten kept again", Count("keep") == 10 and Count("sell") == 0)

-- Tradeskills' own number counts the bank too; Keep All never does.
KeepHere:Set(ELIXIR, 0)
_G.BlackthornesTS = { KeepHere = { Count = function(_, id) return id == ELIXIR and 10 or nil end } }
Bank(4)
Verdicts:Changed(true)
suite.check("Tradeskills' number too", Count("keep") == 6, Count("keep"))
_G.BlackthornesTS = nil
KeepHere:Set(ELIXIR, KeepHere.MOST)
suite.check("Keep All keeps every one", Count("keep") == 10)
KeepHere:Set(ELIXIR, 10)

-- An item that goes to the bank anyway: the number stays in the bags, or
-- each visit would bank the last of them.
fake.bags[0][1].count, fake.bags[0][2].count = 10, 10
ns.Bags:Scan()
Bank(10)
Verdicts:SetChoice(ELIXIR, "bank")
suite.check("Always bank: ten stay, ten go", Count("keep") == 10 and Count("bank") == 10, Count("bank"))
if ns.Kinds then
    Verdicts:SetChoice(ELIXIR, nil)
    local was = ns.Kinds.For
    ns.Kinds.For = function() return "bank", "kind" end
    Verdicts:Changed(true)
    suite.check("a kind banked: the same", Count("keep") == 10 and Count("bank") == 10, Count("bank"))
    suite.check("the Sell list is told to hold the ten", KeepHere:InBag(ELIXIR, 0, 1) == 10)
    ns.Kinds.For = function() return "sell", "kind" end
    suite.check("a kind sold: none to hold", KeepHere:InBag(ELIXIR, 0, 1) == 0)
    Verdicts:Changed(true)
    suite.check("a kind sold: all of them", Count("sell") == 20, Count("sell"))
    -- With the number's rule last on the Order page, the same.
    local order = {}
    for _, id in ipairs(Verdicts.DEFAULT_ORDER) do if id ~= "keepHere" then order[#order + 1] = id end end
    order[#order + 1] = "keepHere"
    ns.db.ruleOrder = order
    Verdicts:Changed(true)
    suite.check("in any rule order", Count("sell") == 20, Count("sell"))
    ns.db.ruleOrder = nil
    Verdicts:Changed(true)
    -- The queue needs five from the bags; the bank's ten are no use to it.
    _G.BlackthornesTS = { Butler = { Advise = function() return { need = 5 } end } }
    Verdicts:Changed(true)
    suite.check("a kind sold, the queue needs five: one stack stays", Count("keep") == 10 and Count("sell") == 10,
        Count("sell"))
    _G.BlackthornesTS = nil
    ns.Kinds.For = was
end

-- Store in Bank on the bank alt's own page banks it too.
do
    local was = ns.BankAlt.Verdict
    ns.BankAlt.Verdict = function() return "bank", "for the bank" end
    Verdicts:Changed(true)
    suite.check("Store in Bank: ten stay, ten go", Count("keep") == 10 and Count("bank") == 10, Count("bank"))
    suite.check("and the Sell list is told to hold them", KeepHere:InBag(ELIXIR, 0, 1) == 10)
    ns.BankAlt.Verdict = was
    Verdicts:Changed(true)
end

-- Butler keeps every copy for another reason: the Sell list holds the
-- number, where it was told 0 and offered them (a review, 2026-12-22).
if ns.Kinds then
    local was, kind = ns.Kinds.For, "bank"
    ns.Kinds.For = function() return kind, "kind" end
    Verdicts:SetChoice(ELIXIR, nil)
    _G.BlackthornesTS = { Butler = { Advise = function() return { need = 3 } end } }
    Verdicts:Changed(true)
    suite.check("a kind banked, the queue needs three: all stay", Count("keep") == 20, Count("keep"))
    suite.check("and the Sell list is told to hold the ten", KeepHere:InBag(ELIXIR, 0, 1) == 10)
    kind = "sell"
    suite.check("a kind sold, the queue needs three: the queue holds its own", KeepHere:InBag(ELIXIR, 0, 1) == 0)
    _G.BlackthornesTS = nil
    kind = "keep"
    suite.check("a kind kept: the ten are held", KeepHere:InBag(ELIXIR, 0, 1) == 10)
    kind = "sell"
    Verdicts:KeepForNow(ELIXIR, true)
    suite.check("Keep For Now: the ten are held", KeepHere:InBag(ELIXIR, 0, 1) == 10)
    Verdicts:KeepForNow(ELIXIR, false)
    -- Always Bank on the item itself, and the queue needs some.
    _G.BlackthornesTS = { Butler = { Advise = function() return { need = 3 } end } }
    Verdicts:SetChoice(ELIXIR, "bank")
    suite.check("Always bank, the queue needs three: the ten are held", KeepHere:InBag(ELIXIR, 0, 1) == 10)
    Verdicts:SetChoice(ELIXIR, nil)
    _G.BlackthornesTS = nil
    -- Kept for a reason that is not the number's: the bank still covers it.
    ns.Kinds.For = function() return nil end
    local decide = Verdicts.Decide
    Verdicts.Decide = function() return "keep", "Vendors won't buy it", 0, true end
    suite.check("no vendor buys it: none to hold", KeepHere:InBag(ELIXIR, 0, 1) == 0)
    ns.Kinds.For = function() return "keep", "kind" end
    Verdicts:SetRuleOn("kinds", false)
    suite.check("the kinds rule off: none to hold", KeepHere:InBag(ELIXIR, 0, 1) == 0)
    Verdicts:SetRuleOn("kinds", true)
    suite.check("on again: the ten are held", KeepHere:InBag(ELIXIR, 0, 1) == 10)
    Verdicts.Decide = decide
    ns.Kinds.For = was
    Verdicts:Changed(true)
end

-- Pets' Food to Keep keeps its own copies when the bank covers this number.
Verdicts:SetChoice(ELIXIR, nil)
local petFood = Verdicts.KeptPetFood
Verdicts.KeptPetFood = function(_, _, _, past)
    if past then return "mail", "extra", nil, { to = "Bob Vale", bankAlt = true } end
    return "keep", "food", nil, { keepHere = 10 }
end
local pets = ns.Sisters.Ask
ns.Sisters.Ask = function(self, who, ...) if who == "pets" then return { eats = true } end return pets(self, who, ...) end
Verdicts:Changed(true)
suite.check("pet food keeps its own number", Count("keep") == 10 and Count("mail") == 10, Count("mail"))
Verdicts.KeptPetFood, ns.Sisters.Ask = petFood, pets
Verdicts:SetChoice(ELIXIR, "sell")

-- At the bank: ten taken out are in the bags once, not in both places.
fake.bags[0][2] = nil
fake.bags[BANK] = {}
fake.Put({ bag = BANK, slot = 1, id = ELIXIR, name = "Elixir of Agility", count = 10, price = 30, stack = 10 })
local ids = ns.Errands.BankBagIDs
ns.Errands.BankBagIDs = function() return { BANK } end
local slots = _G.C_Container.GetContainerNumSlots
_G.C_Container.GetContainerNumSlots = function(bag) return bag == BANK and 16 or slots(bag) end
ns.Errands.bankOpen = true
ns.Bags:Scan()
ns.BagView:NoteBank()
suite.check("ten here, ten there: the ten here are spare", Count("sell") == 10, Count("sell"))
fake.bags[BANK][1] = nil
ns.BagView:NoteBank()
suite.check("the number knows at once, before anything is judged", KeepHere:Effective(ELIXIR) == 10)
fake.Put({ bag = 0, slot = 2, id = ELIXIR, name = "Elixir of Agility", count = 10, price = 30, stack = 10 })
ns.Bags:Scan()
suite.check("taken out: ten kept, ten spare", Count("keep") == 10 and Count("sell") == 10, Count("keep"))
ns.Errands.bankOpen = false
ns.Errands.BankBagIDs, _G.C_Container.GetContainerNumSlots = ids, slots

-- The switch, shared with Tradeskills: the one set last wins.
Bank(10)
KeepHere:SetCountsBank(false)
suite.check("off: ten kept in the bags", Count("keep") == 10 and ns.db.keepCountsBank == false)
local on, at = KeepHere:CountsBankSaved()
suite.check("Tradeskills reads it", on == false and at == ns.db.keepCountsBankAt and at > 0)
_G.BlackthornesTS = { KeepHere = { CountsBankSaved = function() return true, at + 5 end } }
suite.check("Tradeskills set last: on", KeepHere:CountsBank() == true)
KeepHere:SetCountsBank(false)
suite.check("set here after that: off", KeepHere:CountsBank() == false)
_G.BlackthornesTS = { KeepHere = { CountsBankSaved = function() error("boom") end } }
suite.check("Tradeskills raising is skipped", KeepHere:CountsBank() == false)
_G.BlackthornesTS = nil

-- The Keep page has the switch, under Keep on Each Character.
ns.SettingsUI:Show("keep")
env.SettingsRows(ns, "butler", "keep")
local switch
for _, frame in ipairs(env.Descendants(ns.OneSettings.Window:Content("butler", "keep").kit.content)) do
    if frame.hover == "What this character has in the bank counts toward the number." then switch = frame.control end
end
suite.check("the Keep page has the switch, shown off", switch and not switch:GetChecked())
env.Click(switch)
suite.check("a click turns it on", KeepHere:CountsBank() == true)
ns.SettingsUI:Hide()

suite.done()
