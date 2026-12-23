-- Blackthornes Butler -- Logic/Drops.lua
-- Which common (white) gear in the bags this character looted, for "Sell
-- Common Gear Drops:" (Verdicts.STEPS.commonDrops, 2026-12-23).
--
-- An item doesn't say where it came from. The game's chat line does, once,
-- when it arrives: "You receive loot" (LOOT_ITEM_SELF). So each copy of
-- common gear that line names, with a loot window open or just shut, is
-- counted. A quest reward, a vendor buy, mail, a craft or a trade is not
-- loot. A line that can't be read (chat can be secret in a dungeon) or
-- isn't clearly loot counts nothing: that gear keeps the usual rules.
--
-- Copies leave the bags too (sold, worn, banked, mailed). The first copies
-- to leave are taken off the count, so gear the player had before, or got
-- another way later, is never counted as a drop. When in doubt the count is
-- too low, never too high. One case is the other way round: while the
-- auction house is open, a copy that leaves was listed, and Tradeskills
-- lists only the copies Butler does not sell, so the drops stay counted.
--
-- Saved for each character, never rename them:
-- BlackthornesButlerCharDB.commonDrops[itemID] = { n, has }: `n`, how many
-- looted copies are still in the bags; `has`, how many copies in all the bags
-- held at the last look, so copies that left while Butler wasn't loaded are
-- noticed at the next login. The switch is BlackthornesButlerDB.sellCommonDrops,
-- account wide, off to start; never rename it either.
--
-- Smooth play: nothing is counted while the switch is off, and the bags are
-- only looked at while a drop is being followed, once after a burst.

local _, ns = ...

local Drops = ns.NewModule("Drops")

local Items = ns.Items

-- A loot line comes up to this long after its loot window shut.
Drops.LINE_WAIT = 3
-- The item can reach the bags a moment after its line.
Drops.ARRIVES = 1
-- One look at the bags this long after they last changed.
Drops.SETTLE = 0.3
-- At login the client can still be filling the bags.
Drops.LOGIN = 5

-- [itemID] = when its last loot line came, and how many copies its lines
-- named since the last look.
local lootedAt, came = {}, {}
-- [itemID] = copies of everything the bags held as the loot window opened.
local before
-- The followed items the bags hold now, read once a frame.
local live, liveAt

local function Now()
    local clock = rawget(_G, "GetTime")
    return type(clock) == "function" and clock() or 0
end

local function Saved()
    local char = ns.charDB
    local list = type(char) == "table" and char.commonDrops or nil
    return type(list) == "table" and list or nil
end

--- What is saved for one item: how many are drops, and how many copies the
--- bags held in all; or nil.
local function Entry(list, itemID)
    local entry = list and list[itemID]
    if type(entry) ~= "table" then return nil end
    local n, has = tonumber(entry.n), tonumber(entry.has)
    if not n or not has or n <= 0 then return nil end
    return n, has
end

--------------------------------------------------------------------------------
-- The game's words
--------------------------------------------------------------------------------

--- One of the game's lines ("You receive loot: %sx%d.") as a pattern, with
--- which capture is the item and which the count ("%2$d x %1$s" in some
--- languages), or nil. The same reading as Farmer's Tracker.LootPatterns.
local function Pattern(format)
    if type(format) ~= "string" or format == "" then return nil end
    local item, count
    local at = 0
    for kind in format:gmatch("%%%d*%$?([sd])") do
        at = at + 1
        if kind == "s" then item = item or at else count = count or at end
    end
    if not item then return nil end
    local text = format:gsub("%%%d+%$", "%%")
    text = text:gsub("[%^%$%(%)%.%[%]%*%+%-%?]", "%%%0")
    text = text:gsub("%%s", "(.+)"):gsub("%%d", "(%%d+)")
    return { pattern = "^" .. text .. "$", item = item, count = count }
end

local LOOT = { "LOOT_ITEM_SELF_MULTIPLE", "LOOT_ITEM_SELF" }
local OTHER = { "LOOT_ITEM_PUSHED_SELF_MULTIPLE", "LOOT_ITEM_PUSHED_SELF",
    "LOOT_ITEM_CREATED_SELF_MULTIPLE", "LOOT_ITEM_CREATED_SELF" }
local loot, other, patternWords

local function Patterns()
    local words, same = "", {}
    for _, name in ipairs(LOOT) do
        local text = rawget(_G, name)
        words = words .. tostring(text) .. "\n"
        if type(text) == "string" then same[text] = true end
    end
    for _, name in ipairs(OTHER) do words = words .. tostring(rawget(_G, name)) .. "\n" end
    if words == patternWords then return loot, other end
    patternWords, loot, other = words, {}, {}
    for _, name in ipairs(LOOT) do loot[#loot + 1] = Pattern(rawget(_G, name)) end
    for _, name in ipairs(OTHER) do
        local text = rawget(_G, name)
        -- Where a language says both the same way the words can't tell, and
        -- only the loot window does (Drops:Looting).
        if not same[text] then other[#other + 1] = Pattern(text) end
    end
    return loot, other
end

--- The item ID and count in a "You receive loot" line, or nil for any other
--- line and for one that can't be read.
function Drops.ParseLine(message)
    local ok, itemID, count = pcall(function()
        message = ns.Travel and ns.Travel.Readable(message)
        if not message then return nil end
        local mine, others = Patterns()
        for _, entry in ipairs(others) do
            if message:match(entry.pattern) then return nil end
        end
        for _, entry in ipairs(mine) do
            local found = { message:match(entry.pattern) }
            local id = found[entry.item] and tonumber(found[entry.item]:match("|Hitem:(%d+)"))
            if id then return id, entry.count and tonumber(found[entry.count]) or 1 end
        end
    end)
    if ok and itemID and count and count > 0 then return itemID, count end
    return nil
end

--------------------------------------------------------------------------------
-- Counting
--------------------------------------------------------------------------------

-- Gear with a place to wear it, but nothing to judge there.
local NOT_GEAR = { [""] = true, INVTYPE_NON_EQUIP = true, INVTYPE_NON_EQUIP_IGNORE = true,
    INVTYPE_BAG = true, INVTYPE_QUIVER = true, INVTYPE_AMMO = true, INVTYPE_BODY = true, INVTYPE_TABARD = true }
local WEAPON, ARMOR = 2, 4
-- GetItemInfo's bindType for "Binds when picked up".
local BIND_ON_PICKUP = 1

--- Is this common armor or a common weapon? A quality not loaded yet passes:
--- the rule asks again with the bag's own answer.
function Drops.IsCommonGear(itemID)
    local _, _, _, equipLoc, _, classID = Items.Call({ "C_Item.GetItemInfoInstant", "GetItemInfoInstant" }, itemID)
    classID = tonumber(classID)
    if classID ~= WEAPON and classID ~= ARMOR then return false end
    if type(equipLoc) ~= "string" or NOT_GEAR[equipLoc] then return false end
    local quality = Items:Quality(itemID)
    return quality == nil or quality == 1
end

--- Has this copy been worn or enchanted since it dropped? Bound counts as
--- worn, but for an item that binds when picked up.
function Drops.Used(entry)
    local enchant = type(entry.link) == "string" and entry.link:match("|Hitem:%d+:(%d+)")
    if enchant and enchant ~= "0" then return true end
    if not entry.bound then return false end
    local bind = select(14, Items.Call({ "C_Item.GetItemInfo", "GetItemInfo" }, entry.itemID))
    return tonumber(bind) ~= BIND_ON_PICKUP
end

--- Is what arrives now loot? With a loot window open or just shut, and no
--- vendor, mailbox or quest reward it could have come from instead.
function Drops:Looting()
    if ns.Selling and ns.Selling.merchantOpen then return false end
    if ns.Errands and ns.Errands.mailOpen then return false end
    local now = Now()
    if self.rewardOpen or (self.rewardAt and now - self.rewardAt <= self.LINE_WAIT) then return false end
    return self.lootOpen == true or (self.lootAt ~= nil and now - self.lootAt <= self.LINE_WAIT)
end

--- How many of each item in `list` (of every item, without one) the bags
--- hold now, and whether they show anything at all; nil when they can't be
--- read.
local function Carried(list)
    local itemAt = Items.Resolve("C_Container.GetContainerItemID")
    local ok, found, any = pcall(function()
        local found, any = {}, false
        for _, bag in ipairs(ns.Bags.BagIDs()) do
            for slot = 1, ns.Bags.NumSlots(bag) do
                local id
                if itemAt then
                    id = itemAt(bag, slot)
                else
                    local entry = ns.Bags.ReadSlot(bag, slot)
                    id = entry and entry.itemID
                end
                if id then
                    any = true
                    -- Gear never stacks: a slot is one copy.
                    if not list or list[id] then found[id] = (found[id] or 0) + 1 end
                end
            end
        end
        return found, any
    end)
    if ok then return found, any end
    return nil
end

--- The drops left of `n`, when the bags held `has` copies at the last look,
--- loot lines named `new` more since, and they hold `carried` now.
local function Left(n, has, new, carried)
    local gone = Drops.auctionOpen and 0 or math.max(0, has + new - carried)
    return math.max(0, math.min(n - gone, carried))
end

--- How many copies of an item in the bags are drops. Asked of the bags
--- themselves, not Butler's last read of them (which is old while its window
--- is shut), so a second click right after a sale never takes a copy the
--- player already had.
function Drops:Count(itemID)
    local list = Saved()
    local n, has = Entry(list, itemID)
    if not n then return 0 end
    local now = Now()
    if not live or now == 0 or liveAt ~= now then live, liveAt = Carried(list) or {}, now end
    return Left(n, has, came[itemID] or 0, live[itemID] or 0)
end

--- A loot window opened: what the bags hold before anything in it arrives,
--- so a new item's own older copies are known (Drops:Line).
function Drops:Before()
    before = ns.db and ns.db.sellCommonDrops == true and Carried() or nil
end

--- A chat loot line.
function Drops:Line(message)
    if not (ns.db and ns.db.sellCommonDrops == true) or not ns.charDB then return end
    if not before or not self:Looting() then return end
    local itemID, count = Drops.ParseLine(message)
    if not itemID or not Drops.IsCommonGear(itemID) then return end
    local list = Saved()
    if not list then
        list = {}
        ns.charDB.commonDrops = list
    end
    local n, has = Entry(list, itemID)
    if not n then came[itemID] = nil end
    list[itemID] = { n = (n or 0) + count, has = has or before[itemID] or 0 }
    came[itemID] = (came[itemID] or 0) + count
    lootedAt[itemID] = Now()
    live = nil
    self:LookSoon(self.ARRIVES)
end

--- The auction house shut. What was listed last is looked at while it still
--- counts as listed.
function Drops:LeftAuction()
    if not self.auctionOpen then return end
    self:Look()
    self.auctionOpen = false
end

--- A followed item went on at the auction house, where copies that leave
--- the bags stay counted: that one was worn, not listed.
function Drops:Worn(slot)
    if not self.auctionOpen then return end
    local list = Saved()
    local itemID = tonumber((Items.Call({ "GetInventoryItemID" }, "player", slot)))
    local n, has = Entry(list, itemID)
    if n then list[itemID] = n > 1 and { n = n - 1, has = has } or nil end
end

--- Look at the bags and take the copies that left off the counts. An item
--- whose loot line just came waits for the next look: it may not be in the
--- bags yet.
function Drops:Look()
    local list = Saved()
    if not list or next(list) == nil then return end
    local found, any = Carried(list)
    -- Bags that show nothing at all: a client still loading them.
    if not found or not any then return end
    live = nil
    local now, moved, again = Now(), nil, false
    for itemID in pairs(list) do
        local fresh = lootedAt[itemID]
        if fresh and now - fresh < self.ARRIVES then
            again = true
        else
            local n, has = Entry(list, itemID)
            local carried = found[itemID] or 0
            local left = n and Left(n, has, came[itemID] or 0, carried) or 0
            if fresh or left ~= n then
                moved = moved or {}
                moved[itemID] = true
            end
            lootedAt[itemID], came[itemID] = nil, nil
            list[itemID] = left > 0 and { n = left, has = carried } or nil
        end
    end
    if again then self:LookSoon(self.ARRIVES) end
    if moved and ns.db.sellCommonDrops == true then ns.Verdicts:ForgetItems(moved) end
end

--- One look `wait` seconds from now, however often it is asked for.
function Drops:LookSoon(wait)
    if self.looking then return end
    self.looking = true
    C_Timer.After(wait, function()
        Drops.looking = false
        Drops:Look()
    end)
end

--------------------------------------------------------------------------------
-- Gear Equipment has not judged yet
--------------------------------------------------------------------------------

-- Asked again this often, this far apart, before the usual rules take it.
Drops.ASKS = 4
Drops.ASK_WAIT = 2
-- [itemID] = how often it was asked again; and those due to be.
Drops.asked = {}
local due = {}

--- Equipment said nothing about this drop, so the item isn't loaded yet:
--- true while Butler still means to ask again. Only while someone looks.
function Drops:AskAgain(itemID)
    if (self.asked[itemID] or 0) >= self.ASKS then return false end
    local waiting = next(due) ~= nil
    due[itemID] = true
    if waiting then return true end
    C_Timer.After(self.ASK_WAIT, function()
        local ids = due
        due = {}
        if not ns.Bags:Wanted() then return end
        for id in pairs(ids) do Drops.asked[id] = (Drops.asked[id] or 0) + 1 end
        ns.Verdicts:ForgetItems(ids)
    end)
    return true
end

--- Other gear went on, or a level came: a drop there was no use for can be
--- an upgrade now. Its answer is dropped at once, and once more after the
--- burst (a whole set going on).
function Drops:JudgeAgain()
    if self.judging or not ns.Verdicts:CommonDropsOn() then return end
    local function Forget()
        local ids = {}
        for itemID in pairs(Saved() or {}) do ids[itemID] = true end
        if next(ids) == nil then return false end
        ns.Verdicts:ForgetItems(ids)
        return true
    end
    if not Forget() then return end
    self.judging = true
    C_Timer.After(self.SETTLE, function()
        Drops.judging = false
        Forget()
    end)
end

--------------------------------------------------------------------------------
-- Events
--------------------------------------------------------------------------------

function Drops:OnEnable()
    local function Opened()
        -- LOOT_READY and LOOT_OPENED both come; loot can arrive in between.
        if not Drops.lootOpen then Drops:Before() end
        -- A clam opened at the auction house is no walk away from it.
        local house = rawget(_G, "AuctionHouseFrame")
        local ok, shown = pcall(function() return house:IsShown() end)
        if not (ok and shown) then Drops:LeftAuction() end
        Drops.lootOpen, Drops.rewardOpen = true, false
    end
    ns.RegisterEvent(self, "LOOT_READY", Opened)
    ns.RegisterEvent(self, "LOOT_OPENED", Opened)
    ns.RegisterEvent(self, "LOOT_CLOSED", function() Drops.lootOpen, Drops.lootAt = false, Now() end)
    ns.RegisterEvent(self, "QUEST_COMPLETE", function() Drops.rewardOpen = true end)
    ns.RegisterEvent(self, "QUEST_FINISHED", function()
        if Drops.rewardOpen then Drops.rewardOpen, Drops.rewardAt = false, Now() end
    end)
    ns.RegisterEvent(self, "CHAT_MSG_LOOT", function(_, _, message) Drops:Line(message) end)
    ns.RegisterEvent(self, "BAG_UPDATE_DELAYED", function()
        live = nil
        local list = Saved()
        if Drops.ready and list and next(list) ~= nil then Drops:LookSoon(Drops.SETTLE) end
    end)
    ns.RegisterEvent(self, "AUCTION_HOUSE_SHOW", function()
        Drops:Look()
        Drops.auctionOpen = true
    end)
    -- Forever can end a visit without its close event, as it does for the
    -- mailbox and bank (see Errands), so the next visit ends this one too.
    for _, event in ipairs({ "AUCTION_HOUSE_CLOSED", "MERCHANT_SHOW", "MAIL_SHOW", "BANKFRAME_OPENED" }) do
        ns.RegisterEvent(self, event, function() Drops:LeftAuction() end)
    end
    ns.RegisterEvent(self, "PLAYER_INTERACTION_MANAGER_FRAME_HIDE", function(_, _, kind)
        local types = rawget(_G, "Enum") and rawget(Enum, "PlayerInteractionType")
        if kind == (type(types) == "table" and rawget(types, "Auctioneer") or 21) then Drops:LeftAuction() end
    end)
    ns.RegisterEvent(self, "PLAYER_EQUIPMENT_CHANGED", function(_, _, slot)
        Drops:Worn(slot)
        Drops:JudgeAgain()
    end)
    ns.RegisterEvent(self, "PLAYER_LEVEL_UP", function() Drops:JudgeAgain() end)
    C_Timer.After(self.LOGIN, function()
        Drops.ready = true
        Drops:Look()
    end)
end
