-- Mail Upgrades Within: (a player asked, the owner said build it
-- 2026-12-23): gear an alt can't use for many levels stays here until they
-- are close, and is never sold, auctioned or broken meanwhile.
--
-- What must hold:
--   1. Needs 30, limit 10: an alt at 5 or 19 waits, at 20, 24 and 30 it goes.
--   2. 5, 20 and Any Level move the line; Any Level is as before.
--   3. Gear with no level need goes. A level not known waits for a login.
--   4. An older Equipment (no `have`): the level Butler noted counts.
--   5. PickAlt: the best within the limit, else the closest; never one the
--      player left out; nil while Butler mails no upgrades.
--   6. A kept row: in no other group, its reason on the tooltip, both menu
--      rows, only as many copies as the alt wears, the player's own mark wins.
--   7. HeldForAlt for Tradeskills' Sell list.
--   8. The setting: starts on 10, dimmed while the switch is off.

local env = dofile(lfs_cwd .. "/tools/testenv.lua")
local suite = env.NewSuite("upgradelevels")

_G.UnitGUID = function(unit) return unit == "player" and "Player-1-ME" or nil end
local ns = env.Load()
env.FakeBags({
    { bag = 0, slot = 1, id = 405, name = "Heavy Woolen Pants", quality = 2, price = 100 },
    { bag = 0, slot = 2, id = 405, name = "Heavy Woolen Pants", quality = 2, price = 100 },
    { bag = 0, slot = 3, id = 2589, name = "Linen Cloth", quality = 1, price = 5 },
})
local instant = C_Item.GetItemInfoInstant
C_Item.GetItemInfoInstant = function(id)
    local a, b, c, _, e, f, g = instant(id)
    return a, b, c, id == 405 and "INVTYPE_LEGS" or "", e, f, g
end

_G.BlackthornesTS = { Butler = {
    Advise = function() return { auction = 5000, disenchant = 4000, canDisenchant = true } end,
    Holdings = function()
        return {
            { key = "me", short = "Me Here", realm = "R", faction = "Horde", isCurrent = true },
            { key = "bob", short = "Bob Stone", realm = "R", faction = "Horde" },
            { key = "cat", short = "Cat Hill", realm = "R", faction = "Horde" },
        }
    end,
    Mailbox = function() end,
} }
local alt = { key = "bob", level = 30, have = 5 }
_G.BlackthornesEquipment = { Butler = { Advise = function(_, link)
    if tostring(link):find("405", 1, true) then return { alt = alt } end
end } }
env.Enable(ns)
local Verdicts, UI = ns.Verdicts, ns.UI
Verdicts:SetAltUpgrades(true)

local function Judge(have, level)
    alt = { key = "bob", level = level, have = have }
    Verdicts:Changed(true)
    local verdict, reason, _, extra = Verdicts:Judge(ns.Bags.ReadSlot(0, 1))
    return verdict, reason, type(extra) == "table" and extra or {}
end

-- 1.
suite.check("the limit starts on 10", Verdicts:AltUpgradeReach() == 10, Verdicts:AltUpgradeReach())
for _, case in ipairs({ { 5, "keep" }, { 19, "keep" }, { 20, "mail" }, { 24, "mail" }, { 30, "mail" } }) do
    local verdict, reason = Judge(case[1], 30)
    suite.check(("needs 30, an alt at %d: %s"):format(case[1], case[2]), verdict == case[2], verdict)
    if case[2] == "keep" then
        suite.check("and says until when", reason == "Kept until Bob Stone is level 20", reason)
    end
end

-- 2.
Verdicts:SetAltUpgradeReach(5)
local verdict, reason = Judge(24, 30)
suite.check("5 Levels: an alt at 24 waits", verdict == "keep" and reason == "Kept until Bob Stone is level 25", reason)
suite.check("and at 25 it goes", Judge(25, 30) == "mail")
Verdicts:SetAltUpgradeReach(20)
suite.check("20 Levels: an alt at 10 gets it", Judge(10, 30) == "mail")
suite.check("one at 9 waits", Judge(9, 30) == "keep")
Verdicts:SetAltUpgradeReach("any")
verdict, reason = Judge(1, 60)
suite.check("Any Level: it goes, with the words it always had",
    verdict == "mail" and reason == "An upgrade for Bob Stone (an empty slot) at level 60", reason)
suite.check("a level not known goes too", Judge(nil, 60) == "mail")
ns.db.altUpgradeReach = "rubbish"
suite.check("a saved value it can't read counts as 10", Verdicts:AltUpgradeReach() == 10)
Verdicts:SetAltUpgradeReach(10)

-- 3.
suite.check("gear with no level need goes", Judge(5, nil) == "mail")
suite.check("its alt's level not known: it still goes", Judge(nil, nil) == "mail")
verdict, reason = Judge(nil, 30)
suite.check("needs 30, level not known: until they log in",
    verdict == "keep" and reason == "Kept until Bob Stone logs in", reason)
suite.check("needs 11: anyone is within 10 levels", Judge(nil, 11) == "mail")

-- 4.
ns.GoldGoals:Data().characters.bob = { level = 21, name = "Bob Stone" }
suite.check("an older Equipment: the level Butler noted counts", Judge(nil, 30) == "mail")
ns.GoldGoals:Data().characters.bob.level = 12
suite.check("and holds it back too", Judge(nil, 30) == "keep")
ns.GoldGoals:Data().characters.bob = nil

-- 5.
local far, near, close = { key = "bob", level = 30, have = 5 }, { key = "cat", level = 30, have = 24, gain = 9 },
    { key = "cat", level = 30, have = 15, gain = 9 }
suite.check("the closer alt is picked over the better one", Verdicts:PickAlt({ far, near }, 405) == "cat")
suite.check("with nobody within, the closest", Verdicts:PickAlt({ far, close }, 405) == "cat")
suite.check("a known level is closer than none", Verdicts:PickAlt({ { key = "cat", level = 30 }, far }, 405) == "bob")
suite.check("the first of two within", Verdicts:PickAlt({ { key = "bob", level = 30, have = 21 }, near }, 405) == "bob")
Verdicts:SetAltUpgradeReach("any")
suite.check("Any Level: the best one, as before", Verdicts:PickAlt({ far, near }, 405) == "bob")
Verdicts:SetAltUpgradeReach(10)
Verdicts:HoldUpgrade(405, "Cat Hill", true)
suite.check("never one held back from this item", Verdicts:PickAlt({ far, near }, 405) == "bob")
Verdicts:HoldUpgrade(405, "Cat Hill", false)
suite.check("nor a character nobody knows", Verdicts:PickAlt({ { key = "x", level = 30, have = 29 }, far }, 405) == "bob")
suite.check("bad answers raise nothing", pcall(Verdicts.PickAlt, Verdicts, { 1, {}, "x" }, 405)
    and Verdicts:PickAlt(nil) == nil)
Verdicts:SetAltUpgrades(false)
suite.check("nobody while no upgrades are mailed", Verdicts:PickAlt({ far, near }, 405) == nil)
suite.check("and nothing is held", Verdicts:HeldForAlt(405, 0, 1) == nil)
Verdicts:SetAltUpgrades(true)

-- 6.
alt = far
UI:Show("bags")
Verdicts:Changed(true)
local places, kept = {}, nil
for _, group in ipairs(Verdicts:Groups()) do
    for _, row in ipairs(group.rows) do
        if row.itemID == 405 then
            places[group.verdict] = row.count
            if row.heldFor then kept = row end
        end
    end
end
suite.check("one pair waits for the alt", kept and places.keep == 1 and kept.heldFor == "Bob Stone", places.keep)
suite.check("the spare pair gets its own verdict", places.auction == 1 and not places.mail, places.auction)
suite.check("the slot reads as Keep when a click checks it", Verdicts:VerdictOf(ns.Bags.ReadSlot(0, 1)) == "keep")
local entry = ns.Bags.slots["0:1"]
local find = ns.VerdictTip.Entry
ns.VerdictTip.Entry = function() return entry end
local _, _, why, answer = ns.VerdictTip:Line(405)
suite.check("the tooltip says Keep, and until when", answer == "Keep" and why == "Kept until Bob Stone is level 20", why)
Verdicts.groupCache = nil
_, _, why = ns.VerdictTip:Line(405)
suite.check("the same before the window has drawn", why == "Kept until Bob Stone is level 20", why)
ns.VerdictTip.Entry = find

-- A long name: the row says who it is for, and the whole reason opens.
local long = { reason = "Bleibt, bis Brannogarth Stormhollow Stufe 20 erreicht", heldFor = "Brannogarth Stormhollow" }
local room = ns.Theme.TextWidth("small", long.reason)
suite.check("the whole reason when it fits", UI.Tag(long, room) == long.reason)
suite.check("else who it is for", UI.Tag(long, room - 1) == "For Brannogarth Stormhollow", UI.Tag(long, room - 1))
suite.check("never a cut name", UI.Tag(long, 20) == "")
local english = rawget(ns.L, "For %s")
ns.L["For %s"] = "Для «%s»"
suite.check("a name wears no quote marks in Russian", UI.Tag(long, room - 1) == "Для Brannogarth Stormhollow",
    UI.Tag(long, room - 1))
ns.L["For %s"] = english

UI:ShowMenu(kept)
local menu = UI.menu
suite.check("the menu offers Don't mail this, by full name",
    menu.hold:IsShown() and menu.hold.label:GetText() == "Don't mail this to Bob Stone")
menu.hold:GetScript("OnClick")(menu.hold)
suite.check("a click holds it back from them", Verdicts:UpgradeHeld(405, "Bob Stone"))
suite.check("and it is kept for them no more", Judge(5, 30) == "auction")
Verdicts:HoldUpgrade(405, "Bob Stone", false)
Verdicts:Changed(true)
UI:ShowMenu(kept)
menu.holdAll:GetScript("OnClick")(menu.holdAll)
suite.check("Never mail upgrades works from it too", ns.db.noUpgradesFor["Bob Stone"] == true)
Verdicts:HoldAllUpgrades("Bob Stone", false)
Verdicts:SetChoice(405, "sell")
suite.check("Always Sell still wins", Judge(5, 30) == "sell")
suite.check("and Tradeskills is told of nothing held", Verdicts:HeldForAlt(405, 0, 1) == nil)
Verdicts:SetChoice(405, nil)

-- 7.
Judge(5, 30)
local count, reasonHeld, to = Verdicts:HeldForAlt(405, 0, 1)
suite.check("one copy held, why and for whom", count == 1 and reasonHeld == "Kept until Bob Stone is level 20"
    and to == "Bob Stone", tostring(count) .. " " .. tostring(reasonHeld))
suite.check("nothing for what is not gear", Verdicts:HeldForAlt(2589, 0, 3) == nil)
suite.check("nor a slot that holds something else", Verdicts:HeldForAlt(405, 0, 3) == nil)
suite.check("nor without a slot", Verdicts:HeldForAlt(405) == nil)
ns.KeepHere:Set(405, 1)
Verdicts:Changed(true)
suite.check("a copy kept on this character is besides", Verdicts:HeldForAlt(405, 0, 1) == 2,
    Verdicts:HeldForAlt(405, 0, 1))
ns.KeepHere:Set(405, 0)
Judge(24, 30)
suite.check("nothing is held once it can go", Verdicts:HeldForAlt(405, 0, 1) == nil)

-- One kept on this character and one held for the alt are two rows, each
-- with its own reason.
ns.KeepHere:Set(405, 1)
Judge(5, 30)
local why = {}
for _, group in ipairs(Verdicts:Groups()) do
    for _, held in ipairs(group.rows) do
        if held.itemID == 405 then why[#why + 1] = held.count .. " " .. tostring(held.heldFor) end
    end
end
table.sort(why)
suite.check("a copy kept here and one held for an alt are two rows",
    table.concat(why, ", ") == "1 Bob Stone, 1 nil", table.concat(why, ", "))
ns.KeepHere:Set(405, 0)

-- Two versions of one item, for two alts: each waits or goes on its own.
local plain = env.bags.bags[0][2]
plain.link = "|cffffffff|Hitem:405::::::1200::|h[Heavy Woolen Pants of the Eagle]|h|r"
local says = _G.BlackthornesEquipment.Butler.Advise
local cat
_G.BlackthornesEquipment.Butler.Advise = function(self, link)
    if tostring(link):find("1200", 1, true) then return { alt = { key = "cat", level = 30, have = cat } } end
    return says(self, link)
end
ns.Bags:Changed()
for _, case in ipairs({ { 5, 6, "keep Bob Stone, keep Cat Hill" }, { 25, 6, "keep Cat Hill, mail Bob Stone" },
    { 5, 26, "keep Bob Stone, mail Cat Hill" }, { 25, 26, "mail Bob Stone, mail Cat Hill" } }) do
    cat = case[2]
    Judge(case[1], 30)
    UI:Show("bags")
    why = {}
    for _, group in ipairs(Verdicts:Groups()) do
        for _, held in ipairs(group.rows) do
            if held.itemID == 405 then
                why[#why + 1] = group.verdict .. " " .. tostring(held.heldFor or held.mailTo)
            end
        end
    end
    table.sort(why)
    suite.check(("two versions, alts at %d and %d"):format(case[1], case[2]), table.concat(why, ", ") == case[3],
        table.concat(why, ", "))
end
-- Both versions for one alt: neither is sold for the other.
_G.BlackthornesEquipment.Butler.Advise = says
for _, case in ipairs({ { 5, "keep 1, keep 1" }, { 25, "mail 1, mail 1" } }) do
    Judge(case[1], 30)
    why = {}
    for _, group in ipairs(Verdicts:Groups()) do
        for _, held in ipairs(group.rows) do
            if held.itemID == 405 then why[#why + 1] = group.verdict .. " " .. held.count end
        end
    end
    table.sort(why)
    suite.check(("two versions for one alt at %d"):format(case[1]), table.concat(why, ", ") == case[2],
        table.concat(why, ", "))
end
-- Mailing one alt its copy never forgets the one mailed before.
Verdicts:UpgradesMailed("Bob Stone", { { itemID = 405, count = 1 } })
Verdicts:UpgradesMailed("Cat Hill", { { itemID = 405, count = 1 } })
suite.check("both alts have theirs", Verdicts:UpgradeWanted(405, "Bob Stone") == 0
    and Verdicts:UpgradeWanted(405, "Cat Hill") == 0)
Verdicts:UpgradesMailed("Bob Stone", { { itemID = 405, count = 1 } })
suite.check("a second mail adds up", ns.db.upgradeMailed[405].count == 2
    and ns.db.upgradeMailed[405].others["Cat Hill"].count == 1)
ns.db.upgradeMailed[405].others["Cat Hill"].at = time() - Verdicts.MAILED_KEEP - 1
Verdicts:UpgradesMailed("Cat Hill", { { itemID = 405, count = 1 } })
suite.check("a note past 30 days is not added in", ns.db.upgradeMailed[405].count == 1,
    ns.db.upgradeMailed[405].count)
ns.db.upgradeMailed = nil
plain.link = nil
ns.Bags:Changed()

-- Tradeskills asking first never hides that an item starts a quest.
UI.frame:Hide()
env.bags.bags[0][1].quest, env.bags.bags[0][2].quest = "starts", "starts"
alt = nil
for _, ask in ipairs({ "HeldForAlt", "Waiting" }) do
    Verdicts:Changed(true)
    Verdicts[ask](Verdicts, 405, 0, 1)
    local starts = ns.Bags.ReadSlot(0, 1)
    starts.quest = ns.Bags.ReadQuest(0, 1, 405)
    suite.check("an item that starts a quest is kept for it after " .. ask, (Verdicts:Judge(starts)) == "keep",
        (Verdicts:Judge(starts)))
end
env.bags.bags[0][1].quest, env.bags.bags[0][2].quest = nil, nil
ns.Bags:Changed()

-- Four copies: one waits, and each of the other three gets its own verdict.
for slot = 4, 5 do
    env.bags.Put({ bag = 0, slot = slot, id = 405, name = "Heavy Woolen Pants", quality = 2, price = 100 })
end
ns.Bags:Changed()
Judge(5, 30)
UI:Show("bags")
places = {}
for _, group in ipairs(Verdicts:Groups()) do
    for _, held in ipairs(group.rows) do
        if held.itemID == 405 then places[group.verdict] = (places[group.verdict] or 0) + (held.count or 0) end
    end
end
suite.check("of four pairs one waits and three are free", places.keep == 1 and places.auction == 3,
    tostring(places.keep) .. " " .. tostring(places.auction))
suite.check("Tradeskills holds one of the four", Verdicts:HeldForAlt(405, 0, 5) == 1)

-- 8.
ns.HandleSlash("settings")
ns.SettingsUI:Show("keep")
local reach = env.ListControls(ns).upgradeReach
local row = reach:GetParent()
local clicks = {}
for index, choice in ipairs(reach.segments) do choice.EnableMouse = function(_, on) clicks[index] = on end end
ns.SettingsUI:Show("keep")
local function Takes() return clicks[1] and clicks[2] and clicks[3] and clicks[4] end
suite.check("lit while upgrades are mailed", row:GetAlpha() == 1 and Takes() == true)
reach.choose("any")
suite.check("a click saves the choice", ns.db.altUpgradeReach == "any" and Judge(5, 30) == "mail")
reach.choose(10)
suite.check("and 10 Levels holds it again", ns.db.altUpgradeReach == 10 and Judge(5, 30) == "keep")
Verdicts:SetAltUpgrades(false)
ns.SettingsUI:Show("keep")
suite.check("dimmed while the switch is off, and takes no clicks",
    (row:GetAlpha() < 1 or row.label:GetAlpha() < 1) and Takes() == false)

_G.BlackthornesEquipment = nil
_G.BlackthornesTS = nil
suite.done()
