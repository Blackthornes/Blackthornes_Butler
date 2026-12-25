-- Tradeskills' Keep on Hand holds copies from Butler too (a player set
-- Keep on Hand on a recipe and Butler still mailed the items off,
-- 2026-12-08). Butler reads _G.BlackthornesTS.KeepOnHand:Here(itemID)
-- inside a pcall, through KeepHere:Effective, so the copies it
-- names stay on this character and only the rest get Butler's verdict.

local env = dofile(lfs_cwd .. "/tools/testenv.lua")
local suite = env.NewSuite("keeponhand")

local ns = env.Load()
local fake = env.FakeBags({
    { bag = 0, slot = 1, id = 4776, name = "Light Feather", quality = 1, price = 4, count = 1 },
    { bag = 0, slot = 2, id = 4776, name = "Light Feather", quality = 1, price = 4, count = 2 },
})
_G.UnitGUID = function(unit) if unit == "player" then return "Player-1-0000AAAA" end end
_G.UnitName = function() return "Me Here" end

local onHand = {}
_G.BlackthornesTS = {
    Butler = {
        Advise = function() return {} end,
        Lists = function() return {}, 0 end,
        Holdings = function()
            return {
                { key = "me", short = "Me Here", realm = "R", faction = "Horde", isCurrent = true },
                { key = "bob", short = "Bob Wither", realm = "R", faction = "Horde" },
            }
        end,
        FillMail = function() return true end,
        Mailbox = function() end,
    },
    KeepOnHand = { Here = function(_, id) return onHand[id] end },
}
env.Enable(ns)
local Verdicts = ns.Verdicts

local function Count(verdict)
    ns.UI:Show("bags")
    Verdicts:Changed(true)
    local total, reason = 0, nil
    for _, group in ipairs(Verdicts:Groups()) do
        for _, row in ipairs(group.rows) do
            if row.itemID == 4776 and row.verdict == verdict then
                total, reason = total + (row.count or 0), row.reason
            end
        end
    end
    return total, reason
end

ns.Verdicts:SetChoice(4776, "mail", "Bob Wither")
suite.check("without a keep, the feathers mail", Count("mail") == 3, Count("mail"))

-- Keep on Hand 3, all 3 carried here: every copy stays.
onHand[4776] = 3
local kept, why = Count("keep")
suite.check("Keep on Hand keeps every copy it needs", kept == 3 and Count("mail") == 0, kept)
suite.check("and says so", why == "Keeping 3 on this character", why)

-- Only 1 still needed here: 1 stays, 2 mail.
onHand[4776] = 1
suite.check("only what the keep needs here stays", Count("keep") == 1 and Count("mail") == 2,
    Count("keep") .. " " .. Count("mail"))

-- Enough held elsewhere: Tradeskills says 0, and they mail.
onHand[4776] = 0
suite.check("nothing needed here: they mail", Count("mail") == 3)

-- A Tradeskills that raises, or an older one without it, changes nothing.
_G.BlackthornesTS.KeepOnHand = { Here = function() error("boom") end }
suite.check("a Tradeskills that raises changes nothing", Count("mail") == 3)
_G.BlackthornesTS.KeepOnHand = nil
suite.check("an older Tradeskills changes nothing", Count("mail") == 3)

suite.done()
