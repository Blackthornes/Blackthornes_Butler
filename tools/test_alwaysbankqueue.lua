-- Always bank gives way to this character's own craft queue, as the Always
-- sell, mail and auction lists do (an audit, 2026-12-07). Take From Bank
-- pulled the leather out for a queued craft and Move to Bank offered to
-- put it straight back.
--
-- What must hold:
--   1. With the queue needing some, an Always bank item is kept, saying why.
--   2. It is not one of the stacks Move to Bank would take.
--   3. Once the queue needs none, it goes under Bank again.

local env = dofile(lfs_cwd .. "/tools/testenv.lua")
local suite = env.NewSuite("alwaysbankqueue")

local ns = env.Load()
env.FakeBags({
    { bag = 0, slot = 1, id = 2319, name = "Medium Leather", quality = 1, price = 15, count = 10 },
})

local need = 10
_G.BlackthornesTS = { Butler = {
    Advise = function(_, id) if id == 2319 and need then return { need = need } end end,
    FromBank = function() return need and { [2319] = need } or {} end,
    Holdings = function()
        return { { key = "me", short = "Me Here", realm = "R", faction = "Horde", isCurrent = true } }
    end,
} }
env.Enable(ns)
local Verdicts, UI = ns.Verdicts, ns.UI

local function Row()
    for _, group in ipairs(Verdicts:Groups()) do
        for _, row in ipairs(group.rows) do
            if row.itemID == 2319 then return row end
        end
    end
end

Verdicts:SetChoice(2319, "bank")
UI:Show("bags")

-- 1. The queue needs all ten: kept.
Verdicts:Changed(true)
local row = Row()
suite.check("queue needs it: kept", row and row.verdict == "keep", row and row.verdict)
suite.check("saying why", row and row.reason == "On your Always bank list, but your craft queue needs 10",
    row and row.reason)

-- 2. Move to Bank leaves it alone.
ns.Errands.bankOpen = true
suite.check("not offered for the bank", #ns.Errands:ToBank() == 0, #ns.Errands:ToBank())
ns.Errands.bankOpen = false

-- 3. Nothing queued: Bank again.
need = nil
Verdicts:Changed(true)
row = Row()
suite.check("nothing queued: Bank", row and row.verdict == "bank", row and row.verdict)
suite.check("as the list says", row and row.reason == "On your Always bank list", row and row.reason)

_G.BlackthornesTS = nil
suite.done()
