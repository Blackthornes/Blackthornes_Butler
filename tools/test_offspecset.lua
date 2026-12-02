-- Equipment's Off Spec gear is kept (a Discord report on Equipment 2.5.0:
-- boots taken as a quest reward for the Off Spec went under Look at it).
--
-- What must hold:
--   1. Without Equipment's word, the boots are not kept (what the player
--      saw).
--   2. Equipment says `offSpec`: they go under Keep, "Kept for your Off
--      Spec gear.", never Sell, Auction, Disenchant, Mail or Look at it.
--   3. An Always mark of the player's still wins.

local env = dofile(lfs_cwd .. "/tools/testenv.lua")
local suite = env.NewSuite("offspecset")

local ns = env.Load()
env.FakeBags({
    { bag = 0, slot = 1, id = 911, name = "Sample Mojo Boots", quality = 2, price = 700 },
    { bag = 0, slot = 2, id = 912, name = "Sample Ritual Dagger", quality = 2, price = 900 },
})
env.Enable(ns)

local Verdicts = ns.Verdicts
local function Find(name)
    for _, group in ipairs(Verdicts:Groups()) do
        for _, row in ipairs(group.rows) do
            if row.name == name then return row end
        end
    end
end

local offSpec = false
_G.BlackthornesEquipment = { Butler = { Advise = function(_, link)
    local id = tonumber(tostring(link):match("item:(%d+)"))
    if id == 911 and offSpec then return { offSpec = true, sell = false } end
    return { sell = false }
end } }
ns.UI:Show()

-- 1.
Verdicts:Changed(true)
local boots = Find("Sample Mojo Boots")
suite.check("without the word the boots are not kept", boots and boots.verdict ~= "keep",
    boots and boots.verdict)

-- 2.
offSpec = true
Verdicts:Changed(true)
boots = Find("Sample Mojo Boots")
suite.check("an Off Spec piece goes under Keep", boots.verdict == "keep", boots.verdict)
suite.check("saying why", boots.reason == "Kept for your Off Spec gear.", boots.reason)
suite.check("the dagger is judged as before", Find("Sample Ritual Dagger").verdict ~= "keep",
    Find("Sample Ritual Dagger").verdict)

-- 3.
Verdicts:SetChoice(911, "sell")
boots = Find("Sample Mojo Boots")
suite.check("the Always sell list still wins", boots.verdict == "sell", boots.verdict)
Verdicts:SetChoice(911, nil)

suite.done()
