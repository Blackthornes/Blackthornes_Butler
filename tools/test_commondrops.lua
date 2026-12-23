-- Sell Common Gear Drops: (the owner said build it, 2026-12-23): common
-- gear this character looted goes under Sell by itself.
--
-- What must hold:
--   1. Off to start; off, nothing is counted and every verdict is as before.
--   2. Only a "You receive loot" line with a loot window open or just shut
--      counts, in any language's word order. A quest reward, vendor buy,
--      mail, craft, unreadable line or anything but common gear does not.
--   3. Sold only when Equipment judged it and has no use for it. No
--      Equipment, an older one, or no answer yet: never sold by this rule.
--   4. Kept: upgrades, equipment sets, the player's marks, Keep on This
--      Character, gear held for an alt. At least 1 gold more at auction
--      stays under Auction.
--   5. Only as many copies as were looted. A copy the player had, bought,
--      wore or enchanted is never one of them, also right after a sale.
--   6. Counts are saved, survive a login that is still filling the bags and
--      go down when copies leave.
--   7. DropsToVendor for Tradeskills.
--   8. Settings and the Order page: off to start, dimmed without Equipment.

local env = dofile(lfs_cwd .. "/tools/testenv.lua")
local suite = env.NewSuite("commondrops")
local check = suite.check

_G.UnitGUID = function(unit) return unit == "player" and "Player-1-ME" or nil end
local ns = env.Load()

-- A clock and timers that wait, as in the game.
local now, timers = 100, {}
_G.GetTime = function() return now end
_G.C_Timer.After = function(wait, fn) timers[#timers + 1] = { at = now + wait, fn = fn } end
local function Wait(seconds)
    local stop = now + seconds
    while true do
        local nextOne
        for i, timer in ipairs(timers) do
            if timer.at <= stop and (not nextOne or timer.at < timers[nextOne].at) then nextOne = i end
        end
        if not nextOne then break end
        local timer = table.remove(timers, nextOne)
        now = math.max(now, timer.at)
        timer.fn()
    end
    now = stop
end

_G.LOOT_ITEM_SELF = "You receive loot: %s."
_G.LOOT_ITEM_SELF_MULTIPLE = "You receive loot: %sx%d."
_G.LOOT_ITEM_PUSHED_SELF = "You receive item: %s."
_G.LOOT_ITEM_PUSHED_SELF_MULTIPLE = "You receive item: %sx%d."
_G.LOOT_ITEM_CREATED_SELF = "You create: %s."
_G.LOOT_ITEM_CREATED_SELF_MULTIPLE = "You create: %sx%d."

local VEST, AXE, CLOTH, GREEN, SHIRT, RING = 2121, 2489, 2589, 9775, 3428, 5009
local fake = env.FakeBags({})
local facts = {
    [VEST] = { name = "Quilted Vest", quality = 1, price = 100, class = 4, equipLoc = "INVTYPE_CHEST", bind = 2 },
    [AXE] = { name = "Plain Axe", quality = 1, price = 150, class = 2, equipLoc = "INVTYPE_WEAPON", bind = 2 },
    [CLOTH] = { name = "Linen Cloth", quality = 1, price = 5, class = 7 },
    [GREEN] = { name = "Bandit Boots", quality = 2, price = 200, class = 4, equipLoc = "INVTYPE_FEET", bind = 2 },
    [SHIRT] = { name = "Grey Shirt", quality = 1, price = 50, class = 4, equipLoc = "INVTYPE_BODY" },
    [RING] = { name = "Bound Mace", quality = 1, price = 90, class = 2, equipLoc = "INVTYPE_WEAPON", bind = 1 },
}
for id, item in pairs(facts) do item.id = id fake.info[id] = item end
_G.C_Container.GetContainerItemID = function(bag, slot)
    local item = fake.bags[bag] and fake.bags[bag][slot]
    return item and item.id or nil
end

local function Link(id, enchant)
    return ("|cffffffff|Hitem:%d:%s:::::::|h[%s]|h|r"):format(id, enchant or "", facts[id].name)
end
local function Put(slot, id, more)
    local item = {}
    for key, value in pairs(facts[id]) do item[key] = value end
    item.bag, item.slot, item.link = 0, slot, Link(id)
    for key, value in pairs(more or {}) do item[key] = value end
    fake.bags[0][slot] = item
end

-- What Equipment and Tradeskills say, by item.
local says, prices = {}, {}
_G.BlackthornesEquipment = { Butler = { SAYS_NO_USE = true, Advise = function(_, link)
    return says[tonumber(tostring(link):match("item:(%d+)"))]
end } }
_G.BlackthornesTS = { Butler = {
    Advise = function(_, item) return { auction = prices[tonumber(tostring(item):match("%d+"))] } end,
    Holdings = function()
        return { { key = "me", short = "Me Here", realm = "R", faction = "Horde", isCurrent = true },
            { key = "bob", short = "Bob Stone", realm = "R", faction = "Horde" } }
    end,
    Mailbox = function() end,
} }
local function NoUse() return { sell = false, noUse = true } end
for id in pairs(facts) do says[id] = NoUse() end
says[CLOTH] = nil

env.Enable(ns)
local Verdicts, Drops, Bags = ns.Verdicts, ns.Drops, ns.Bags
Wait(10)

local function Read()
    env.Fire("BAG_UPDATE_DELAYED")
    Bags.stale = true
    Bags:Scan()
    Wait(2)
    Bags:Scan()
    Wait(1)
end
local function Say(id, format, count)
    env.Fire("CHAT_MSG_LOOT", count and (format or _G.LOOT_ITEM_SELF_MULTIPLE):format(Link(id), count)
        or (format or _G.LOOT_ITEM_SELF):format(Link(id)))
end
--- Loot one from a corpse into `slot`, the way the game does it.
local function Loot(slot, id, more)
    env.Fire("LOOT_READY")
    env.Fire("LOOT_OPENED")
    Say(id)
    env.Fire("LOOT_CLOSED")
    Put(slot, id, more)
    Read()
end
--- What the window says about each slot.
local function Says(slot)
    return Verdicts:VerdictOf(Bags.slots["0:" .. slot] or Bags.ReadSlot(0, slot))
end
local function RowOf(verdict, id)
    for _, row in ipairs(Verdicts:Group(verdict).rows) do
        if row.itemID == id then return row end
    end
end
local function Clear()
    fake.bags[0] = {}
    -- One plain item, so the bags are never empty.
    Put(16, CLOTH)
    Read()
    ns.charDB.commonDrops = nil
end
local function Saved(id) return ns.charDB.commonDrops and ns.charDB.commonDrops[id] or 0 end

-- 1.
prices[VEST], prices[AXE], prices[RING] = 600, 700, 500
Clear()
check("off to start", ns.db.sellCommonDrops == false and Verdicts:CommonDropsOn() == false)
Loot(1, VEST)
check("off: a looted vest is judged as before", Says(1) == "auction", Says(1))
check("off: nothing is counted", Saved(VEST) == 0)
check("the rule sits after the bank alt, before Sell Below", (function()
    for i, id in ipairs(Verdicts.DEFAULT_ORDER) do
        if id == "commonDrops" then
            return Verdicts.DEFAULT_ORDER[i - 1] == "bankAlt" and Verdicts.DEFAULT_ORDER[i + 1] == "sellBelow"
        end
    end
end)())
Verdicts:SetCommonDrops(true)
check("turned on: gear looted before isn't one", Says(1) == "auction")

-- 2.
Clear()
Loot(1, VEST)
check("a looted vest goes under Sell", Says(1) == "sell", Says(1))
local row = RowOf("sell", VEST)
check("and says why", row and row.reason == "Common drop" and row.unit == 100, row and row.reason)
check("it is on no list of the player's", Verdicts:Choice(VEST) == nil)

local function NotCounted(label, before, format, after, count)
    Clear()
    if before then before() end
    Say(AXE, format, count)
    if after then after() end
    Put(1, AXE)
    Read()
    check(label .. " is not a drop", Saved(AXE) == 0 and Says(1) == "auction", Saved(AXE) .. " " .. tostring(Says(1)))
end
local function Open() env.Fire("LOOT_OPENED") end
local function Shut() env.Fire("LOOT_CLOSED") end
Wait(10)
NotCounted("a loot line with no loot window")
NotCounted("a quest reward", Open, _G.LOOT_ITEM_PUSHED_SELF, Shut)
NotCounted("a quest reward of two", Open, _G.LOOT_ITEM_PUSHED_SELF_MULTIPLE, Shut, 2)
NotCounted("a craft", Open, _G.LOOT_ITEM_CREATED_SELF, Shut)
NotCounted("a line long after the window shut", function() Open() Shut() Wait(4) end)
NotCounted("a vendor buy", function() Open() env.Fire("MERCHANT_SHOW") end, nil,
    function() Shut() env.Fire("MERCHANT_CLOSED") end)
NotCounted("mail", function() Open() ns.Errands.mailOpen = true end, nil,
    function() Shut() ns.Errands.mailOpen = false end)
NotCounted("a reward handed over just now, in loot's words",
    function() Open() Shut() env.Fire("QUEST_COMPLETE") env.Fire("QUEST_FINISHED") end)
Wait(10)

Clear()
Open()
Say(AXE)
Shut()
Put(1, AXE)
Read()
check("the next corpse counts again", Says(1) == "sell")

for _, case in ipairs({ { CLOTH, "cloth" }, { GREEN, "green gear" }, { SHIRT, "a shirt" } }) do
    Clear()
    Loot(1, case[1])
    check(case[2] .. " is not counted", Saved(case[1]) == 0)
end

-- A secret line raises when it is touched.
local secret = setmetatable({}, { __concat = function() error("secret") end, __index = function() error("secret") end })
Clear()
Open()
check("a line that can't be read raises nothing", pcall(env.Fire, "CHAT_MSG_LOOT", secret))
env.Fire("CHAT_MSG_LOOT", nil)
env.Fire("CHAT_MSG_LOOT", "Bob receives loot: " .. Link(AXE) .. ".")
Shut()
check("nor counts, and neither does someone else's loot", Saved(AXE) == 0)

-- Languages: the count first, magic characters, and one that says loot and
-- a pushed item the same way.
local self_, many, pushed = _G.LOOT_ITEM_SELF, _G.LOOT_ITEM_SELF_MULTIPLE, _G.LOOT_ITEM_PUSHED_SELF
_G.LOOT_ITEM_SELF, _G.LOOT_ITEM_SELF_MULTIPLE = "Loot (you) + %1$s?", "Loot (you) + %2$d x %1$s?"
Open()
local id, count = Drops.ParseLine(("Loot (you) + 3 x %s?"):format(Link(AXE)))
check("a count before the item", id == AXE and count == 3, tostring(id) .. " " .. tostring(count))
id, count = Drops.ParseLine(("Loot (you) + %s?"):format(Link(VEST)))
check("one item", id == VEST and count == 1)
_G.LOOT_ITEM_PUSHED_SELF = "Loot (you) + %1$s?"
id = Drops.ParseLine(("Loot (you) + %s?"):format(Link(VEST)))
check("where both lines read the same, the loot window tells", id == VEST)
_G.LOOT_ITEM_SELF, _G.LOOT_ITEM_SELF_MULTIPLE, _G.LOOT_ITEM_PUSHED_SELF = nil, nil, nil
check("no words from the game: nothing", Drops.ParseLine("You receive loot: " .. Link(VEST) .. ".") == nil)
_G.LOOT_ITEM_SELF, _G.LOOT_ITEM_SELF_MULTIPLE, _G.LOOT_ITEM_PUSHED_SELF = self_, many, pushed
Shut()

-- 3.
local function With(answer, label, want)
    says[VEST] = answer
    Verdicts:Changed(true)
    local got = Says(1)
    check(label, got == want, got)
end
Clear()
Loot(1, VEST)
With({ sell = false, upgrade = "now", noUse = true }, "an upgrade now is kept", "keep")
With({ sell = false, upgrade = "later" }, "an upgrade later is kept", "keep")
With({ sell = true }, "no word on use (sell coin only): as before", "auction")
With({ sell = false, tool = true }, "a tool is kept", "keep")
With({ sell = false, backup = true }, "a backup weapon is never sold by it", Verdicts:Judge(Bags.slots["0:1"]))
With(NoUse(), "no use for it: Sell", "sell")

-- Not judged yet: Look at it, asked again while the window shows, then the
-- usual rules.
says[VEST] = nil
ns.UI:Show()
Verdicts:Changed(true)
check("not judged yet: Look at it", Says(1) == "look", Says(1))
says[VEST] = NoUse()
Wait(2.5)
check("asked again by itself", Says(1) == "sell", Says(1))
says[VEST] = nil
Verdicts:Changed(true)
for _ = 1, 8 do Says(1) Wait(2.5) end
check("never judged: the usual rules take it", Says(1) == "auction", Says(1))
local before = #timers
Says(1)
check("and it is asked no more", #timers == before)
says[VEST] = NoUse()
Verdicts:Changed(true)
check("judged later after all: Sell", Says(1) == "sell")
ns.UI:Hide()

local equipment = _G.BlackthornesEquipment
_G.BlackthornesEquipment = nil
Verdicts:Changed(true)
check("without Equipment: as before", Says(1) == "auction" and not Verdicts.CanJudgeDrops())
_G.BlackthornesEquipment = { Butler = { Advise = function() return { sell = true, noUse = true } end } }
Verdicts:Changed(true)
check("an older Equipment: as before", Says(1) == "auction" and not Verdicts.CanJudgeDrops())
_G.BlackthornesEquipment = equipment
Verdicts:Changed(true)
local ts = _G.BlackthornesTS
_G.BlackthornesTS = nil
Verdicts:Changed(true)
check("without Tradeskills it still sells", Says(1) == "sell")
_G.BlackthornesTS = ts

-- 4.
for _, case in ipairs({ { 10099, "sell" }, { 10100, "auction" }, { 50000, "auction" } }) do
    prices[VEST] = case[1]
    Verdicts:Changed(true)
    check(("%d at auction, 100 at a vendor: %s"):format(case[1], case[2]), Says(1) == case[2], Says(1))
end
prices[VEST] = 600
Verdicts:SetChoice(VEST, "keep")
check("the player's own Keep wins", Says(1) == "keep")
Verdicts:SetChoice(VEST, "auction")
check("and their Auction", Says(1) == "auction")
Verdicts:SetChoice(VEST, nil)
local inSet, setCopy = Verdicts.InSet, Verdicts.SetCopyHere
Verdicts.InSet, Verdicts.SetCopyHere = function(_, id2) return id2 == VEST and "Tank" or nil end, function() return true end
Verdicts:Changed(true)
check("in an equipment set: kept", Says(1) == "keep", Says(1))
Verdicts.InSet, Verdicts.SetCopyHere = inSet, setCopy

-- For an alt: only while Mail Upgrades to Alts is on.
says[VEST] = { sell = false, noUse = true, alt = { key = "bob", level = 30, have = 5 } }
Verdicts:Changed(true)
check("for an alt, mailing off: Sell", Says(1) == "sell")
Verdicts:SetAltUpgrades(true)
check("mailing on, the alt too far off: kept", Says(1) == "keep", Says(1))
says[VEST].alt.have = 28
Verdicts:Changed(true)
check("close enough: mailed", Says(1) == "mail", Says(1))
local order = {}
for _, rule in ipairs(Verdicts.DEFAULT_ORDER) do if rule ~= "commonDrops" then order[#order + 1] = rule end end
table.insert(order, 1, "commonDrops")
Verdicts:SetOrder(order)
check("also with this rule moved first", Says(1) == "mail", Says(1))
says[VEST].alt.have = 5
Verdicts:Changed(true)
check("and held first", Says(1) == "keep", Says(1))
Verdicts:SetOrder(nil)
Put(2, VEST)
Loot(3, VEST)
check("two more copies: one kept for the alt, one sold, one as before", (function()
    local got = { Says(1), Says(2), Says(3) }
    table.sort(got)
    return table.concat(got, " ") == "keep sell sell" and Saved(VEST) == 2
end)(), Says(1) .. " " .. Says(2) .. " " .. Says(3) .. " " .. Saved(VEST))
Verdicts:SetAltUpgrades(false)
says[VEST] = NoUse()

-- 5.
Clear()
Put(1, VEST)
Read()
Loot(2, VEST)
local function Counts(id2)
    local found = {}
    for slot = 1, 15 do
        local item = fake.bags[0][slot]
        if item and item.id == id2 then
            local verdict = Says(slot)
            found[verdict] = (found[verdict] or 0) + 1
        end
    end
    return found
end
local got = Counts(VEST)
check("one had, one looted: one sold", got.sell == 1 and got.auction == 1)

-- A sale: the copy left is the player's own at once, before any look.
local soldSlot = Says(1) == "sell" and 1 or 2
fake.bags[0][soldSlot] = nil
Bags.stale = true
Bags:Scan()
check("right after the sale the other is not a drop", Counts(VEST).sell == nil, Counts(VEST).sell)
Read()
check("and the count is gone", Saved(VEST) == 0)
-- A bought copy brings the number carried back to two.
Put(5, VEST)
Read()
check("a bought copy is not one either", Counts(VEST).sell == nil)

Clear()
Loot(1, VEST, { bound = true })
check("a copy worn since is not sold", Says(1) ~= "sell", Says(1))
Clear()
Loot(1, VEST, { link = Link(VEST, "41") })
check("nor one enchanted", Says(1) ~= "sell", Says(1))
Clear()
Loot(1, RING, { bound = true })
check("gear that binds when picked up is", Says(1) == "sell", Says(1))

Clear()
Open()
Say(AXE, nil, 2)
Shut()
Put(1, AXE)
Put(2, AXE)
Put(3, AXE)
Read()
got = Counts(AXE)
check("two looted of three", got.sell == 2 and got.auction == 1, got.sell)
row = RowOf("sell", AXE)
check("one row for both", row and row.count == 2)
ns.KeepHere:Set(AXE, 1)
Verdicts:Changed(true)
got = Counts(AXE)
check("Keep on This Character keeps its one first", got.keep == 1 and got.sell == 2, tostring(got.keep) .. tostring(got.sell))
ns.KeepHere:Set(AXE, nil)

-- 6.
Clear()
Loot(1, AXE)
Loot(2, AXE)
check("two corpses, two drops", Saved(AXE) == 2, Saved(AXE))
Open() Say(AXE) Say(VEST) Shut()
Wait(0.2)
env.Fire("BAG_UPDATE_DELAYED")
Wait(0.6)
check("the item can come after its line", Saved(AXE) == 3 and Saved(VEST) == 1, Saved(AXE))
Put(3, AXE)
Put(4, VEST)
Read()
Open() Say(AXE)
Wait(0.9)
Say(AXE) Shut()
Put(5, AXE)
Wait(0.3)
Put(6, AXE)
Read()
check("one line just before the look at another's item", Saved(AXE) == 5, Saved(AXE))
fake.bags[0][5], fake.bags[0][6] = nil, nil
Read()
check("and still counts", Saved(AXE) == 3 and Saved(VEST) == 1 and Says(4) == "sell")
fake.bags[0][3] = nil
Verdicts:SetCommonDrops(false)
Read()
check("copies that leave are noticed with the switch off too", Saved(AXE) == 2, Saved(AXE))
Verdicts:SetCommonDrops(true)
local bags = fake.bags[0]
fake.bags[0] = {}
Drops:Look()
check("bags that show nothing yet lose no counts", Saved(AXE) == 2)
fake.bags[0] = bags
Read()
_G.C_Container.GetContainerItemID, bags = nil, _G.C_Container.GetContainerItemID
fake.bags[0][2] = nil
Read()
check("a client without the quick call is read the other way", Saved(AXE) == 1 and Saved(VEST) == 1, Saved(AXE))
_G.C_Container.GetContainerItemID = bags
local looks = 0
local look = Drops.Look
Drops.Look = function(...) looks = looks + 1 return look(...) end
for _ = 1, 20 do env.Fire("BAG_UPDATE_DELAYED") end
Wait(2)
check("a burst of bag changes is one look", looks == 1, looks)
Clear()
Wait(5)
looks = 0
for _ = 1, 5 do env.Fire("BAG_UPDATE_DELAYED") Wait(1) end
check("nothing followed, nothing looked at", looks == 0, looks)
Drops.Look = look
for _, junk in ipairs({ "rubbish", { [AXE] = "x" } }) do
    ns.charDB.commonDrops = junk
    check("a spoiled save raises nothing", pcall(Read) and Drops:Count(AXE) == 0)
end

-- 7.
Clear()
Put(1, VEST)
Read()
Loot(2, VEST)
local held, why = Verdicts:DropsToVendor(VEST, 0, 1)
check("Tradeskills: hold one, and why", held == 1 and why == "Common drop", tostring(held) .. " " .. tostring(why))
check("another item: nothing", Verdicts:DropsToVendor(CLOTH, 0, 16) == nil)
check("a slot that holds something else: nothing", Verdicts:DropsToVendor(VEST, 0, 16) == nil)
check("no slot: nothing", Verdicts:DropsToVendor(VEST) == nil and Verdicts:DropsToVendor(nil, nil, nil) == nil)
prices[VEST] = 50000
Verdicts:Changed(true)
check("worth listing: nothing", Verdicts:DropsToVendor(VEST, 0, 2) == nil)
prices[VEST] = 600
ns.KeepHere:Set(VEST, 1)
Verdicts:Changed(true)
check("with one kept here besides: two", Verdicts:DropsToVendor(VEST, 0, 2) == 2, Verdicts:DropsToVendor(VEST, 0, 2))
ns.KeepHere:Set(VEST, nil)
Verdicts:SetCommonDrops(false)
check("off: nothing", Verdicts:DropsToVendor(VEST, 0, 2) == nil)

-- 8.
local rows = env.SettingsRows(ns, "butler", "errands")
local settings = rows["Sell Common Gear Drops:"]
check("the switch is on the Errands page, off", settings and settings.rowSwitch:GetChecked() == false)
env.Click(settings.rowSwitch)
check("a click turns it on", ns.db.sellCommonDrops == true)
check("and says what it does", settings.hover and settings.hover:find("at least 1 gold more", 1, true) ~= nil)
check("bright with Equipment", settings:GetAlpha() == 1)
_G.BlackthornesEquipment = nil
rows = env.SettingsRows(ns, "butler", "errands")
settings = rows["Sell Common Gear Drops:"]
ns.OneSettings.Window:Content("butler", "errands").kit:Sync()
check("dimmed without it, and says what it needs",
    settings:GetAlpha() < 1 and settings.hover == "Needs Blackthornes Equipment.", settings.hover)
env.SettingsRows(ns, "butler", "order")
local function OrderRow()
    for _, frame in ipairs(env.Descendants(ns.OneSettings.Window:Content("butler", "order").kit.content)) do
        if rawget(frame, "id") == "commonDrops" then return frame end
    end
end
check("dimmed on the Order page too", OrderRow() and OrderRow():GetAlpha() < 1)
_G.BlackthornesEquipment = equipment
env.SettingsRows(ns, "butler", "order")
ns.OneSettings.Window:Content("butler", "order").kit:Sync()
check("and bright again with it", OrderRow():GetAlpha() == 1)
check("the rule is on with it", Verdicts:RuleOn("commonDrops") and Verdicts:SetRuleOn("commonDrops", false)
    and ns.db.sellCommonDrops == false)
Verdicts:SetCommonDrops(true)
ns.SettingsUI:RestoreDefaults()
check("Set Default turns it off", ns.db.sellCommonDrops == false)

suite.done()
