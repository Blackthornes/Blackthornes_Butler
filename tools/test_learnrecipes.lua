-- Recipes You Can Learn (Discord, 2026-12-05: a tailor at 225 held a
-- Tailoring recipe that needs 250, and Butler said to sell it).
--
-- What must hold:
--   1. A recipe the one playing has the profession for and doesn't know
--      stays, with the skill it needs while it is too low.
--   2. The same for an alt on this realm and side, unless bound.
--   3. Always on, with Mail Recipes to Who Can Learn Them off.
--   4. Mail Recipes to Who Can Learn Them, when ticked, still mails it.
--   5. The player's Always sell list still wins.
--   6. Nobody can learn it, or an older Tradeskills: judged as before.

local env = dofile(lfs_cwd .. "/tools/testenv.lua")
local suite = env.NewSuite("learnrecipes")

local ns = env.Load()
local PATTERN, BOUND = 10316, 10317
env.FakeBags({
    { bag = 0, slot = 1, id = PATTERN, name = "Pattern: Colorful Kilt", quality = 2, price = 500, count = 1 },
    { bag = 0, slot = 2, id = BOUND, name = "Pattern: Bound Robe", quality = 2, price = 500, count = 1, bound = true },
})

local learner = { me = true, profession = "Tailoring", skill = 250, has = 225, now = false }
local tsButler = {
    Advise = function() return { auction = 0 } end,
    Holdings = function()
        return {
            { key = "me", short = "Me Here", realm = "R", faction = "Horde", isCurrent = true },
            { key = "bob", short = "Bob Stone", realm = "R", faction = "Horde" },
        }
    end,
    Mailbox = function() end,
    LearnerFor = function(_, id) if id == PATTERN or id == BOUND then return learner end end,
    RecipeFor = function(_, id) if id == PATTERN then return { to = "Bob Stone", profession = "Tailoring", skill = 250 } end end,
}
_G.BlackthornesTS = { Butler = tsButler }
env.Enable(ns)
local Verdicts = ns.Verdicts
ns.UI:Show("bags")

local function Row(id)
    for _, group in ipairs(Verdicts:Groups()) do
        for _, row in ipairs(group.rows or {}) do
            if row.itemID == id then return row end
        end
    end
end

-- 1. and 3.
Verdicts:Changed(true)
suite.check("Mail Recipes is off", not Verdicts:AltRecipesOn())
local row = Row(PATTERN)
suite.check("a 225 tailor keeps a 250 recipe", row and row.verdict == "keep", row and row.verdict)
suite.check("with the skill it needs", row and row.reason == "You can learn this at Tailoring 250",
    row and tostring(row.reason))
learner.now = true
Verdicts:Changed(true)
row = Row(PATTERN)
suite.check("one it can learn now says so", row and row.reason == "You can learn this", row and tostring(row.reason))
row = Row(BOUND)
suite.check("a bound one the one playing can learn stays", row and row.verdict == "keep", row and row.verdict)

-- 2.
learner = { to = "Bob Stone", profession = "Tailoring", skill = 250, has = 200, now = false }
Verdicts:Changed(true)
row = Row(PATTERN)
suite.check("an alt who can learn it later: kept", row and row.verdict == "keep", row and row.verdict)
suite.check("named with the skill", row and row.reason == "Bob Stone can learn this at Tailoring 250",
    row and tostring(row.reason))
row = Row(BOUND)
suite.check("a bound one can't reach the alt: not kept for it",
    row and row.reason ~= "Bob Stone can learn this at Tailoring 250", row and tostring(row.reason))

-- 4.
Verdicts:SetAltRecipes(true)
row = Row(PATTERN)
suite.check("Mail Recipes ticked still mails it", row and row.verdict == "mail", row and row.verdict)
Verdicts:SetAltRecipes(false)

-- 5.
learner = { me = true, profession = "Tailoring", skill = 250, now = false }
ns.Verdicts:MarkList("alwaysSell")[PATTERN] = true
Verdicts:Changed(true)
row = Row(PATTERN)
suite.check("the Always sell list still wins", row and row.verdict == "sell", row and row.verdict)
ns.Verdicts:MarkList("alwaysSell")[PATTERN] = nil

-- 6.
tsButler.LearnerFor = function() return nil end
Verdicts:Changed(true)
row = Row(PATTERN)
suite.check("nobody can learn it: not kept for that", row and row.reason ~= "You can learn this at Tailoring 250",
    row and tostring(row.reason))
tsButler.LearnerFor = function() error("boom") end
Verdicts:Changed(true)
suite.check("a Tradeskills that raises: still judged", Row(PATTERN) ~= nil)
tsButler.LearnerFor = nil
Verdicts:Changed(true)
row = Row(PATTERN)
suite.check("an older Tradeskills: still judged", row ~= nil and row.verdict ~= nil)

-- 7. Only one copy is kept; the spares are judged as before (found
-- 2026-12-06: four copies of a pattern were all kept, where before
-- 1.36.1 they went to the auction house).
local function Rows(id)
    local found = {}
    for _, group in ipairs(Verdicts:Groups()) do
        for _, row in ipairs(group.rows or {}) do
            if row.itemID == id then found[row.verdict] = (found[row.verdict] or 0) + row.count end
        end
    end
    return found
end
local function Said(found)
    local parts = {}
    for verdict, count in pairs(found) do parts[#parts + 1] = verdict .. " " .. count end
    table.sort(parts)
    return table.concat(parts, ", ")
end
env.FakeBags({
    { bag = 0, slot = 1, id = PATTERN, name = "Pattern: Colorful Kilt", quality = 2, price = 500, count = 1 },
    { bag = 0, slot = 2, id = PATTERN, name = "Pattern: Colorful Kilt", quality = 2, price = 500, count = 1 },
    { bag = 0, slot = 3, id = PATTERN, name = "Pattern: Colorful Kilt", quality = 2, price = 500, count = 1 },
    { bag = 0, slot = 4, id = PATTERN, name = "Pattern: Colorful Kilt", quality = 2, price = 500, count = 1 },
})
ns.Bags:Scan()
tsButler.Advise = function() return { auction = 50000 } end
tsButler.RecipeFor = function() return nil end
learner = { me = true, profession = "Tailoring", skill = 250, has = 225, now = false }
tsButler.LearnerFor = function(_, id) if id == PATTERN then return learner end end
Verdicts:Changed(true)
local found = Rows(PATTERN)
suite.check("four copies you can learn later: one kept, three to sell", found.keep == 1 and found.auction == 3, Said(found))
learner = { to = "Bob Stone", profession = "Tailoring", skill = 250, has = 200, now = false }
Verdicts:Changed(true)
found = Rows(PATTERN)
suite.check("four copies an alt can learn: one kept, three to sell", found.keep == 1 and found.auction == 3, Said(found))
-- Mail Recipes ticked while another character already knows it
-- (Tradeskills' RecipeFor answers nil): the copy kept for Bob is mailed
-- to Bob. Before, all four were kept for him and none was mailed.
Verdicts:SetAltRecipes(true)
found = Rows(PATTERN)
suite.check("Mail Recipes ticked: the copy for the alt is mailed, the rest sell", found.mail == 1 and found.auction == 3
    and not found.keep, Said(found))
-- An alt can learn it now and the one playing later (found 2026-12-12):
-- the alt's copy is mailed, one is kept to learn here, and the rest sell.
-- Before, every copy past the alt's was kept: the copy judged again after
-- the alt's share was never counted against the one to keep.
tsButler.RecipeFor = function(_, id)
    if id == PATTERN then return { to = "Bob Stone", profession = "Tailoring", skill = 250, now = true } end
end
learner = { me = true, profession = "Tailoring", skill = 250, has = 225, now = false }
Verdicts:Changed(true)
found = Rows(PATTERN)
suite.check("an alt now and you later: one mailed, one kept, two to sell",
    found.mail == 1 and found.keep == 1 and found.auction == 2, Said(found))
Verdicts:SetAltRecipes(false)

_G.BlackthornesTS = nil
suite.done()
