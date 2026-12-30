-- How Verdicts:Groups shares one item's stacks between an alt, a number
-- kept here and the rest. Its counting went wrong three times (spare
-- recipes all kept 2026-12-06 and 2026-12-12, and these on 2026-12-14), so
-- the keep number is walked through every place in the rule order.
--
-- What must hold:
--   1. A number kept here is kept wherever its rule sits: a stack already
--      going to an alt is never the one counted as kept (keep below the alt
--      rule sold all the rest, 2026-12-14).
--   2. Pets' food to keep still stays when an alt's Cooking takes a stack.
--   3. Stacks of one item going to two characters are two Mail rows, and
--      Fill Mail sends each its own (the first name got every stack's row,
--      capped at its share, and the second got nothing).
--   4. Six of one piece of gear: one kept here, one for an alt, two looted
--      ("Sell Common Gear Drops:", 2026-12-23) and two with the best price,
--      wherever the loot rule sits.
--   5. A seventh and eighth, crafted and marked Disenchant for the same alt
--      (2026-12-30), go to them too, wherever the disenchanter rule sits.

local env = dofile(lfs_cwd .. "/tools/testenv.lua")
local suite = env.NewSuite("groupshares")

local SILK, MEAT = 4306, 2287

local function Load(items, ts, pets)
    local ns = env.Load()
    env.FakeBags(items)
    _G.UnitGUID = function(unit) if unit == "player" then return "Player-1-0000AAAA" end end
    _G.UnitName = function() return "Me Here" end
    _G.BlackthornesTS = { Butler = ts }
    _G.BlackthornesPets = pets
    env.Enable(ns)
    ns.UI:Show("bags")
    return ns
end

local function Holdings(extra)
    return function()
        local list = {
            { key = "me", short = "Me Here", realm = "R", faction = "Horde", isCurrent = true },
            { key = "bob", short = "Bob Stone", realm = "R", faction = "Horde",
                professions = { { name = "Tailoring", skill = 162 }, { name = "Cooking", skill = 60 } } },
        }
        if extra then list[#list + 1] = extra end
        return list
    end
end

local function Rows(ns, itemID)
    local rows = {}
    for _, group in ipairs(ns.Verdicts:Groups()) do
        for _, row in ipairs(group.rows or {}) do
            if row.itemID == itemID then rows[#rows + 1] = row end
        end
    end
    return rows
end

local function Count(ns, itemID, verdict)
    local count = 0
    for _, row in ipairs(Rows(ns, itemID)) do
        if row.verdict == verdict then count = count + row.count end
    end
    return count
end

local function Said(ns, itemID)
    local parts = {}
    for _, row in ipairs(Rows(ns, itemID)) do
        parts[#parts + 1] = ("%s=%d%s"):format(row.verdict, row.count, row.mailTo and (" to " .. row.mailTo) or "")
    end
    table.sort(parts)
    return table.concat(parts, "; ")
end

local function Sent(ns, itemID)
    local sent = {}
    for _, recipient in ipairs(ns.Errands:Recipients()) do
        for _, item in ipairs(recipient.items) do
            if item.itemID == itemID then sent[recipient.to] = (sent[recipient.to] or 0) + item.count end
        end
    end
    return sent
end

local function SilkBags()
    return {
        { bag = 0, slot = 1, id = SILK, name = "Silk Cloth", quality = 1, price = 50, count = 20, class = 7, subclass = 5 },
        { bag = 0, slot = 2, id = SILK, name = "Silk Cloth", quality = 1, price = 50, count = 20, class = 7, subclass = 5 },
        { bag = 0, slot = 3, id = SILK, name = "Silk Cloth", quality = 1, price = 50, count = 20, class = 7, subclass = 5 },
    }
end

local function SilkTS(extra)
    return {
        Advise = function() return { auction = 0 } end,
        Holdings = Holdings(extra),
        Mailbox = function() end,
        LevelUpMaterials = function() return {} end,
        AltLevelUp = function() return { [SILK] = { to = "Bob Stone", count = 20, profession = "Tailoring" } } end,
        FillMail = function() return true end,
    }
end

--- Try `rule` at every place in the order: what was said at each place where
--- `Bad()` holds, "" for none. The usual order is put back.
local function EveryPlace(ns, rule, itemID, Bad)
    local others, wrong = {}, {}
    for _, id in ipairs(ns.Verdicts:Order()) do
        if id ~= rule then others[#others + 1] = id end
    end
    for place = 1, #others + 1 do
        local order = { unpack(others) }
        table.insert(order, place, rule)
        ns.Verdicts:SetOrder(order)
        if Bad() then wrong[#wrong + 1] = ("%s at %d: %s"):format(rule, place, Said(ns, itemID)) end
    end
    ns.Verdicts:SetOrder(nil)
    return table.concat(wrong, " | ")
end

-- 1. Keep 20 here, Bob needs 20, three stacks of 20: wherever the keep
-- rule sits, 20 stay, 20 go to Bob and 20 are judged past both.
do
    local ns = Load(SilkBags(), SilkTS())
    local Verdicts = ns.Verdicts
    Verdicts:SetAltLevelUp(true)
    ns.KeepHere:Set(SILK, 20)
    suite.check("the usual order keeps 20", Count(ns, SILK, "keep") == 20, Said(ns, SILK))
    suite.check("the usual order mails Bob 20", Count(ns, SILK, "mail") == 20, Said(ns, SILK))

    local wrong = EveryPlace(ns, "keepHere", SILK, function()
        return Count(ns, SILK, "keep") ~= 20 or Count(ns, SILK, "mail") ~= 20
    end)
    suite.check("every place in the order keeps 20 and mails 20", wrong == "", wrong)
end

-- 2. Pets keeps 20 meat for the pet, and Bob's Cooking needs 20.
do
    local meat = {
        { bag = 0, slot = 1, id = MEAT, name = "Haunch of Meat", count = 20, price = 2, stack = 20 },
        { bag = 0, slot = 2, id = MEAT, name = "Haunch of Meat", count = 20, price = 2, stack = 20 },
        { bag = 0, slot = 3, id = MEAT, name = "Haunch of Meat", count = 20, price = 2, stack = 20 },
    }
    local ts = SilkTS({ key = "bank", short = "Bramble Stonehaven", realm = "R", faction = "Horde" })
    ts.AltLevelUp = function() return { [MEAT] = { to = "Bob Stone", count = 20, profession = "Cooking" } } end
    local pets = { Butler = { Advise = function(_, id)
        if id == MEAT then return { eats = true, buff = false, hours = 2, count = 60, keepAll = 20, keep = 20, extra = 40 } end
    end } }
    local ns = Load(meat, ts, pets)
    ns.BankAlt:SetName("Bramble Stonehaven")
    suite.check("meat: 20 stay for the pet before the alt rule", Count(ns, MEAT, "keep") == 20, Said(ns, MEAT))
    ns.Verdicts:SetAltLevelUp(true)
    suite.check("meat: the usual order", ns.Verdicts:IsDefaultOrder())
    suite.check("meat: 20 still stay for the pet", Count(ns, MEAT, "keep") == 20, Said(ns, MEAT))
    local sent = Sent(ns, MEAT)
    suite.check("meat: Bob gets 20", sent["Bob Stone"] == 20, Said(ns, MEAT))
    _G.BlackthornesPets = nil
end

-- 3. Two stacks of silk: Bob's share, and the rest for the bank alt.
do
    local bags = SilkBags()
    bags[3] = nil
    local ns = Load(bags, SilkTS({ key = "bank", short = "Banky Vault", realm = "R", faction = "Horde" }))
    ns.Verdicts:SetAltLevelUp(true)
    ns.BankAlt:SetName("Banky Vault")
    ns.Verdicts:Changed(true)
    local rows, names = Rows(ns, SILK), {}
    for _, row in ipairs(rows) do
        if row.verdict == "mail" then names[#names + 1] = tostring(row.mailTo) .. " " .. row.count end
    end
    table.sort(names)
    suite.check("one Mail row each", table.concat(names, ", ") == "Banky Vault 20, Bob Stone 20", Said(ns, SILK))
    local sent = Sent(ns, SILK)
    suite.check("Fill Mail sends Bob his 20", sent["Bob Stone"] == 20, tostring(sent["Bob Stone"]))
    suite.check("and the bank alt the other 20", sent["Banky Vault"] == 20, tostring(sent["Banky Vault"]))
end

-- 4. Every number at once on one piece of gear.
do
    local VEST, bags = 2121, {}
    for slot = 1, 6 do
        bags[slot] = { bag = 0, slot = slot, id = VEST, name = "Quilted Vest", quality = 1, price = 100, class = 4,
            equipLoc = "INVTYPE_CHEST", bind = 2 }
    end
    local ts = SilkTS()
    ts.Advise = function() return { auction = 600 } end
    ts.AltLevelUp = nil
    _G.BlackthornesEquipment = { Butler = { SAYS_NO_USE = true, Advise = function()
        return { sell = true, noUse = true, alt = { key = "bob", gain = 12 } }
    end } }
    local ns = Load(bags, ts)
    local Verdicts = ns.Verdicts
    Verdicts:SetAltUpgrades(true)
    Verdicts:SetCommonDrops(true)
    ns.charDB.commonDrops = { [VEST] = { n = 2, has = 0 } }
    ns.KeepHere:Set(VEST, 1)
    local wrong = EveryPlace(ns, "commonDrops", VEST, function()
        return Said(ns, VEST) ~= "auction=2; keep=1; mail=1 to Bob Stone; sell=2"
    end)
    suite.check("one kept, one mailed, two sold, two for auction", wrong == "", wrong)

    -- 5. Two more, marked Disenchant.
    for slot = 7, 8 do
        bags[slot] = { bag = 0, slot = slot, id = VEST, name = "Quilted Vest", quality = 1, price = 100, class = 4,
            equipLoc = "INVTYPE_CHEST", bind = 2 }
    end
    ts.Advise = function()
        return { auction = 600, disenchant = 900, canDisenchant = false, disenchanter = "Bob Stone", disenchanterCount = 2 }
    end
    ns = Load(bags, ts)
    Verdicts = ns.Verdicts
    Verdicts:SetAltUpgrades(true)
    Verdicts:SetCommonDrops(true)
    ns.charDB.commonDrops = { [VEST] = { n = 2, has = 0 } }
    ns.KeepHere:Set(VEST, 1)
    wrong = EveryPlace(ns, "disenchanter", VEST, function()
        return Count(ns, VEST, "mail") ~= 3 or Sent(ns, VEST)["Bob Stone"] ~= 3 or Count(ns, VEST, "keep") ~= 1
            or Count(ns, VEST, "sell") ~= 2 or Count(ns, VEST, "auction") ~= 2
    end)
    suite.check("the two marked go with the upgrade", wrong == "", wrong)
    _G.BlackthornesEquipment = nil
end

_G.BlackthornesTS = nil
suite.done()
