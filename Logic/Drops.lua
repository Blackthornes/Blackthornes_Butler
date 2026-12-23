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
-- too low, never too high.
--
-- Saved for each character, never rename it:
-- BlackthornesButlerCharDB.commonDrops[itemID] = how many looted copies are
-- still in the bags. The switch is BlackthornesButlerDB.sellCommonDrops,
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

-- [itemID] = copies carried at the last look, only for items followed.
local have = {}
-- [itemID] = when its last loot line came.
local lootedAt = {}

Drops.have = have

local function Now()
    local clock = rawget(_G, "GetTime")
    return type(clock) == "function" and clock() or 0
end

local function Saved()
    local char = ns.charDB
    local list = type(char) == "table" and char.commonDrops or nil
    return type(list) == "table" and list or nil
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

--- How many copies of an item in the bags are drops: the count kept, less
--- the copies that left since the last look, so a second click right after a
--- sale never takes a copy the player already had.
function Drops:Count(itemID)
    local list = Saved()
    local count = list and tonumber(list[itemID])
    if not count or count <= 0 then return 0 end
    local carried = ns.Bags:Carried(itemID)
    if have[itemID] and carried < have[itemID] then count = count - (have[itemID] - carried) end
    return math.max(0, math.min(count, carried))
end

--- A chat loot line.
function Drops:Line(message)
    if not (ns.db and ns.db.sellCommonDrops == true) or not ns.charDB then return end
    if not self:Looting() then return end
    local itemID, count = Drops.ParseLine(message)
    if not itemID or not Drops.IsCommonGear(itemID) then return end
    local list = Saved()
    if not list then
        list = {}
        ns.charDB.commonDrops = list
    end
    list[itemID] = (tonumber(list[itemID]) or 0) + count
    lootedAt[itemID] = Now()
    self:LookSoon(self.ARRIVES)
end

--- How many of each followed item the bags hold now, or nil when they show
--- nothing at all (a client still loading them) or can't be read.
local function Carried(list)
    local itemAt = Items.Resolve("C_Container.GetContainerItemID")
    local ok, found = pcall(function()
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
                    if list[id] then found[id] = (found[id] or 0) + 1 end
                end
            end
        end
        return any and found or nil
    end)
    return ok and found or nil
end

--- Look at the bags and take the copies that left off the counts. An item
--- whose loot line just came waits for the next look: it may not be in the
--- bags yet.
function Drops:Look()
    local list = Saved()
    if not list or next(list) == nil then return end
    local found = Carried(list)
    if not found then return end
    local now, moved, again = Now(), nil, false
    for itemID, count in pairs(list) do
        local fresh = lootedAt[itemID]
        if fresh and now - fresh < self.ARRIVES then
            again = true
        else
            local carried = found[itemID] or 0
            local left = tonumber(count) or 0
            -- A line that just came says how many arrived, before or after
            -- the last look, so only a look with none new counts who left.
            if not fresh and have[itemID] and carried < have[itemID] then left = left - (have[itemID] - carried) end
            left = math.max(0, math.min(left, carried))
            if fresh or left ~= count then
                moved = moved or {}
                moved[itemID] = true
            end
            lootedAt[itemID] = nil
            if left > 0 then
                list[itemID], have[itemID] = left, carried
            else
                list[itemID], have[itemID] = nil, nil
            end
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

--------------------------------------------------------------------------------
-- Events
--------------------------------------------------------------------------------

function Drops:OnEnable()
    local function Opened() Drops.lootOpen, Drops.rewardOpen = true, false end
    ns.RegisterEvent(self, "LOOT_READY", Opened)
    ns.RegisterEvent(self, "LOOT_OPENED", Opened)
    ns.RegisterEvent(self, "LOOT_CLOSED", function() Drops.lootOpen, Drops.lootAt = false, Now() end)
    ns.RegisterEvent(self, "QUEST_COMPLETE", function() Drops.rewardOpen = true end)
    ns.RegisterEvent(self, "QUEST_FINISHED", function()
        if Drops.rewardOpen then Drops.rewardOpen, Drops.rewardAt = false, Now() end
    end)
    ns.RegisterEvent(self, "CHAT_MSG_LOOT", function(_, _, message) Drops:Line(message) end)
    ns.RegisterEvent(self, "BAG_UPDATE_DELAYED", function()
        local list = Saved()
        if Drops.ready and list and next(list) ~= nil then Drops:LookSoon(Drops.SETTLE) end
    end)
    C_Timer.After(self.LOGIN, function()
        Drops.ready = true
        Drops:Look()
    end)
end
