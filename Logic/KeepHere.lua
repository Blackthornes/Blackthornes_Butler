-- Blackthornes Butler -- Logic/KeepHere.lua
-- Keep a number of an item on one character (a player asked, the owner
-- said build it, 2026-10-17): keep 5 elixirs on the rogue, and anything
-- past that gets Butler's usual verdict.
--
-- Saved account wide, by character GUID, never renamed:
--   keepHere = { [GUID] = { name = full name, items = { [itemID] = count } } }
-- so Settings can show and change any character's list from any character.
-- The character playing's list is also copied to its own save
-- (BlackthornesButlerCharDB.keepHere, never renamed), read when the client
-- won't give the GUID (a dungeon); nothing is written then.
--
-- Which stacks are kept (KeepHere.Plan): the biggest stacks that still fit
-- what is left to keep, then the smallest stack past that. That last one
-- would hold more than the count, so while the Butler window is up and no
-- fight is on, Butler splits the extra off into a free bag slot
-- (KeepHere:SplitNext), one stack a look; the extra then gets its own
-- verdict. Nothing is sold or deleted by a split: items only move in the
-- bags. With no free slot the whole stack is kept.
--
-- Tradeskills has the same choice for its Sell list (its Logic/KeepHere.lua,
-- 2026-10-18). Where both have a number, the bigger one wins, in both
-- addons (the owner): KeepHere:Effective reads Tradeskills', inside a pcall,
-- read only, and Tradeskills reads Count here. Count stays Butler's own, so
-- neither asks the other back.
--
-- "Keep Kept Items Out of Crafts:" (the owner, 2026-11-30, off by
-- default): while on, Tradeskills counts only what is past the keep for
-- this character's own crafts, so Take from bank leaves it too (Tradeskills'
-- FromBank). One switch for both addons: each saves `keepOutOfCrafts` and
-- `keepOutOfCraftsAt` (account wide, never renamed) and reads the other's
-- through KeepHere:OutOfCraftsSaved, the newest winning.
--
-- "Count the Bank:" (the owner, 2026-12-22, on by default): what this
-- character's bank holds comes off its number first, so with 10 banked a
-- Keep of 10 holds none in the bags. The bank is what was last seen there;
-- one never seen counts as empty, so more is kept, never less. Only
-- Keep on This Character counts it (Butler's and Tradeskills'), not the
-- restock list or a list's Keep Here. One switch for both addons, as
-- above: `keepCountsBank` (nil reads as on) and `keepCountsBankAt`
-- (never renamed), read through KeepHere:CountsBankSaved.

local _, ns = ...
local L = ns.L

local KeepHere = ns.NewModule("KeepHere")

local Items = ns.Items

-- The most a box takes. Keep All saves this too, so every stack stays.
KeepHere.MOST = 9999

--- This addon's own "Keep Kept Items Out of Crafts:": on, and when it was
--- set (0 for never). Tradeskills reads it, read only.
function KeepHere:OutOfCraftsSaved()
    local db = ns.db
    if type(db) ~= "table" then return false, 0 end
    return db.keepOutOfCrafts == true, tonumber(db.keepOutOfCraftsAt) or 0
end

-- Tradeskills' switch: on, and when it was set (0 for never or not loaded).
local function TradeskillsOutOfCrafts()
    local ts = _G.BlackthornesTS
    local theirs = type(ts) == "table" and type(ts.KeepHere) == "table" and ts.KeepHere
    if not (theirs and type(theirs.OutOfCraftsSaved) == "function") then return false, 0 end
    local ok, on, at = pcall(theirs.OutOfCraftsSaved, theirs)
    if not ok then return false, 0 end
    return on == true, tonumber(at) or 0
end

--- True while kept items stay out of this character's crafts: this
--- addon's switch or Tradeskills', whichever was set last.
function KeepHere:OutOfCrafts()
    local on, at = self:OutOfCraftsSaved()
    local theirOn, theirAt = TradeskillsOutOfCrafts()
    if theirAt > at then return theirOn end
    return on
end

--- Turn "Keep Kept Items Out of Crafts:" on or off, for both addons.
function KeepHere:SetOutOfCrafts(on)
    if type(ns.db) ~= "table" then return end
    local _, mine = self:OutOfCraftsSaved()
    local _, theirs = TradeskillsOutOfCrafts()
    ns.db.keepOutOfCrafts = on and true or false
    ns.db.keepOutOfCraftsAt = math.max(type(time) == "function" and time() or 0, mine + 1, theirs + 1)
end

--- This addon's own "Count the Bank:" for Keep on This Character: on, and
--- when it was set (0 for never). Tradeskills reads it, read only.
function KeepHere:CountsBankSaved()
    local db = ns.db
    if type(db) ~= "table" then return true, 0 end
    return db.keepCountsBank ~= false, tonumber(db.keepCountsBankAt) or 0
end

-- Tradeskills' switch: on, and when it was set (0 for never or not loaded).
local function TradeskillsCountsBank()
    local ts = _G.BlackthornesTS
    local theirs = type(ts) == "table" and type(ts.KeepHere) == "table" and ts.KeepHere
    if not (theirs and type(theirs.CountsBankSaved) == "function") then return true, 0 end
    local ok, on, at = pcall(theirs.CountsBankSaved, theirs)
    if not ok then return true, 0 end
    return on ~= false, tonumber(at) or 0
end

--- True while the bank counts toward Keep on This Character: this addon's
--- switch or Tradeskills', whichever was set last.
function KeepHere:CountsBank()
    local on, at = self:CountsBankSaved()
    local theirOn, theirAt = TradeskillsCountsBank()
    if theirAt > at then return theirOn end
    return on
end

--- Turn "Count the Bank:" on or off, for both addons.
function KeepHere:SetCountsBank(on)
    if type(ns.db) ~= "table" then return end
    local _, mine = self:CountsBankSaved()
    local _, theirs = TradeskillsCountsBank()
    ns.db.keepCountsBank = on and true or false
    ns.db.keepCountsBankAt = math.max(type(time) == "function" and time() or 0, mine + 1, theirs + 1)
    if ns.Verdicts then ns.Verdicts:Changed(true) end
end

--- True when the number means every one (Keep All).
function KeepHere.IsAll(count)
    return type(count) == "number" and count >= KeepHere.MOST
end

--- The number as a player reads it: "All" for Keep All.
function KeepHere.Shown(count)
    if KeepHere.IsAll(count) then return L["All"] end
    return tostring(count or 0)
end
-- How long after the window's lists are laid out a split waits, so the
-- bags have settled.
KeepHere.SPLIT_WAIT = 0.5
-- Splits tried for one item each time the window opens, in case the game
-- won't do one.
KeepHere.SPLITS = 4

local function Text(value)
    if type(value) == "string" and value ~= "" then return value end
    return nil
end

local UNIT_GUID, UNIT_NAME = { "UnitGUID" }, { "UnitName" }

local function IsPlayerGUID(guid)
    return type(guid) == "string" and guid:find("^Player%-") ~= nil
end

--- The character playing's GUID, or nil when the client won't give it.
function KeepHere.PlayerGUID()
    local guid = Items.Call(UNIT_GUID, "player")
    local ok, isPlayer = pcall(IsPlayerGUID, guid)
    if ok and isPlayer then return guid end
    return nil
end

--- The character playing's full name as Tradeskills gives it, else the
--- game's.
function KeepHere.PlayingName()
    local name = ns.Errands and ns.Errands.PlayingName and ns.Errands:PlayingName()
    if Text(name) then return name end
    local ok, first = pcall(Items.Call, UNIT_NAME, "player")
    return ok and Text(first) or nil
end

local function All(make)
    if not ns.db then return {} end
    if type(ns.db.keepHere) ~= "table" then
        if not make then return {} end
        ns.db.keepHere = {}
    end
    return ns.db.keepHere
end

local function Record(guid, make)
    local all = All(make)
    local record = all[guid]
    if type(record) == "table" and type(record.items) == "table" then return record end
    if not make then return nil end
    record = type(record) == "table" and record or {}
    record.items = {}
    all[guid] = record
    return record
end

local function Clean(count)
    count = math.floor(tonumber(count) or 0)
    return math.max(0, math.min(KeepHere.MOST, count))
end

local function CopyMine(items)
    if not ns.charDB then return end
    local copy = {}
    for itemID, count in pairs(items) do copy[itemID] = count end
    ns.charDB.keepHere = copy
end

--- The character playing's list, { [itemID] = count }.
function KeepHere:MyItems()
    local guid = self.PlayerGUID()
    if guid then
        local record = Record(guid)
        return record and record.items or {}
    end
    local mine = ns.charDB and ns.charDB.keepHere
    return type(mine) == "table" and mine or {}
end

--- How many of an item the character playing keeps, or nil for none.
function KeepHere:Count(itemID)
    if not itemID then return nil end
    local count = Clean(self:MyItems()[itemID])
    if count > 0 then return count end
    return nil
end

local function AskTradeskills(module, method, itemID)
    local ts = _G.BlackthornesTS
    local where = type(ts) == "table" and ts[module]
    if type(where) ~= "table" or type(where[method]) ~= "function" then return 0 end
    local ok, count = pcall(where[method], where, itemID)
    if not ok or type(count) ~= "number" or count ~= count then return 0 end
    return Clean(count)
end

-- The bigger of Butler's own number and Tradeskills' Keep on This
-- Character, or 0.
local function Numbered(itemID)
    return math.max(KeepHere:Count(itemID) or 0, AskTradeskills("KeepHere", "Count", itemID))
end

--- Does the character playing have a Keep on This Character number for an
--- item, Butler's or Tradeskills'?
function KeepHere:HasNumber(itemID)
    return Numbered(itemID) > 0
end

--- The number Butler keeps by in the bags: the biggest of its own (with the restock
--- list's, Logic/Restock.lua), Tradeskills' and a
--- list's Keep Here (Logic/ListRules.lua) and this character's share of
--- Keep Across Characters (Logic/KeepAcross.lua). The second return is
--- that list's name when its number is the one kept; the third is true
--- when the number across characters is. What the bank holds is off it
--- while "Count the Bank:" is on; the fourth is then the whole number the
--- player set, for the words. `whole` true leaves the bank out of it
--- (KeepHere:Whole).
function KeepHere:Effective(itemID, whole)
    local number = Numbered(itemID)
    local best = number
    if not whole and number > 0 and not self.IsAll(number) and self:CountsBank() then
        best = math.max(0, number - ns.Restock.Banked(itemID))
    end
    local shown = best < number and best > 0 and number or nil
    -- The restock list keeps its number too (Logic/Restock.lua), and so do
    -- the bag copies Tradeskills' Keep on Hand needs, the bank already off
    -- (a player's kept items were mailed off, 2026-12-08).
    local others = math.max(ns.Restock and ns.Restock:Keep(itemID) or 0,
        AskTradeskills("KeepOnHand", "Here", itemID))
    if others > best then best, shown = others, nil end
    if best <= 0 then best = nil end
    local list, listName
    if ns.ListRules then list, listName = ns.ListRules:Keep(itemID) end
    local across = ns.KeepAcross and ns.KeepAcross:Here(itemID)
    if across and (not best or across > best) and (not list or across > list) then
        return across, nil, true
    end
    if list and (not best or list > best) then return list, listName end
    return best, nil, nil, shown
end

--- The number with nothing off it for the bank: what the character keeps
--- wherever it is.
function KeepHere:Whole(itemID)
    return self:Effective(itemID, true)
end

--- For Tradeskills' Sell list (read in a pcall): how many of the item in
--- this bag slot stay in the bags for the numbers, 0 for none, nil when the
--- slot can't be read. Effective, but copies Butler would only bank keep
--- the whole number in the bags (Verdicts, STEPS.keepHere), so those are
--- not listed. Nor are copies kept because the player said so: Keep For
--- Now, or an item or kind set to Keep or Bank that Butler keeps for now
--- (the craft queue needs some). Butler's other keeps are Tradeskills' to
--- ask about.
function KeepHere:InBag(itemID, bag, slot)
    local entry = bag and slot and ns.Bags.ReadSlot(bag, slot)
    if not entry or entry.itemID ~= itemID then return nil end
    local count, whole = self:Effective(itemID) or 0, self:Whole(itemID) or 0
    if whole <= count then return count end
    local verdict = ns.Verdicts:Decide(entry, nil, "banked")
    if verdict == "bank" or ns.Verdicts:KeptForNow(itemID) then return whole end
    if verdict == "keep" then
        local set = ns.Verdicts:Choice(itemID)
            or ns.Kinds and ns.Verdicts:RuleOn("kinds") and ns.Kinds:For(entry)
        if set == "keep" or set == "bank" then return whole end
    end
    return count
end

--- What the character playing keeps of everything it holds, bags and
--- bank together, for what leaves it from both (Restock.Giveable,
--- Errands:PastKeep): the whole number, or Tradeskills' KeepOnHand:KeptHere when
--- that is bigger. Here, which Whole reads, names only the bag copies
--- after the bank's, so 10 carried and 10 banked of a Keep on Hand of 20
--- let a restock job mail 10 away (a bug pass, 2026-12-08). 0 for none.
function KeepHere:OnCharacter(itemID)
    local keep = tonumber((self:Whole(itemID))) or 0
    return math.max(keep, AskTradeskills("KeepOnHand", "KeptHere", itemID))
end

--- How many a character (by GUID) keeps, or nil for none.
function KeepHere:CountFor(guid, itemID)
    local record = guid and Record(guid)
    local count = record and Clean(record.items[itemID]) or 0
    if count > 0 then return count end
    return nil
end

--- Keep `count` of an item on a character (`guid`, the one playing when
--- nil). 0 or nil takes it off the list. True, or false and why.
function KeepHere:Set(itemID, count, guid)
    itemID = tonumber(itemID)
    local playing = self.PlayerGUID()
    guid = guid or playing
    if not itemID then return false end
    if not guid then
        return false, L["Butler can't tell which character you're on right now. Try again outside the dungeon."]
    end
    count = Clean(count)
    local record = Record(guid, count > 0)
    if not record then return true end
    if guid == playing then record.name = self.PlayingName() or record.name end
    record.items[itemID] = count > 0 and count or nil
    if guid == playing then CopyMine(record.items) end
    if ns.Verdicts then ns.Verdicts:Changed(true) end
    return true
end

--- Every character with a list, and the one playing: { guid, name,
--- count (items listed), playing }, the one playing first, then by name.
function KeepHere:Characters()
    local list, playing = {}, self.PlayerGUID()
    for guid, record in pairs(All()) do
        if type(guid) == "string" and type(record) == "table" and type(record.items) == "table" then
            local count = 0
            for _ in pairs(record.items) do count = count + 1 end
            if count > 0 or guid == playing then
                list[#list + 1] = { guid = guid, name = Text(record.name) or L["A character"],
                    count = count, playing = guid == playing }
            end
        end
    end
    local listed = false
    for _, each in ipairs(list) do
        if each.playing then
            listed = true
            each.name = self.PlayingName() or each.name
        end
    end
    if playing and not listed then
        list[#list + 1] = { guid = playing, name = self.PlayingName() or L["A character"],
            count = 0, playing = true }
    end
    table.sort(list, function(a, b)
        if a.playing ~= b.playing then return a.playing end
        if a.name ~= b.name then return a.name < b.name end
        return a.guid < b.guid
    end)
    return list
end

--- A character's list: { itemID, count, name }, by name.
function KeepHere:Items(guid)
    local record = guid and Record(guid)
    local list = {}
    if not record then return list end
    for itemID, count in pairs(record.items) do
        count = Clean(count)
        if type(itemID) == "number" and count > 0 then
            local itemName = Items.Call({ "C_Item.GetItemInfo", "GetItemInfo" }, itemID)
            if not itemName and Items.RequestLoad then Items:RequestLoad(itemID) end
            list[#list + 1] = { itemID = itemID, count = count,
                name = Text(itemName) or L.Format("item %s", tostring(itemID)) }
        end
    end
    table.sort(list, function(a, b)
        if a.name ~= b.name then return a.name < b.name end
        return a.itemID < b.itemID
    end)
    return list
end

--------------------------------------------------------------------------------
-- Which stacks are kept
--------------------------------------------------------------------------------

local function BagOrder(a, b)
    if a.bag ~= b.bag then return a.bag < b.bag end
    return a.slot < b.slot
end

--- Which of an item's slots keep it. `slots` are bag entries, `count` the
--- number to keep. Returns a set ([entry] = true) of the kept slots and,
--- when one holds more than is left to keep, { entry, extra } to split.
--- The biggest stacks that fit are taken first, so once a stack is split
--- the same ones are kept again.
function KeepHere.Plan(slots, count)
    local list = {}
    for _, entry in ipairs(slots) do list[#list + 1] = entry end
    table.sort(list, BagOrder)
    local kept, left = {}, count
    while left > 0 do
        local best
        for _, entry in ipairs(list) do
            local size = entry.count or 1
            if not kept[entry] and size <= left and (not best or size > (best.count or 1)) then
                best = entry
            end
        end
        if not best then break end
        kept[best] = true
        left = left - (best.count or 1)
    end
    local split
    if left > 0 then
        for _, entry in ipairs(list) do
            if not kept[entry] and (not split or (entry.count or 1) < (split.count or 1)) then
                split = entry
            end
        end
        if split then
            kept[split] = true
            split = { entry = split, extra = (split.count or 1) - left }
        end
    end
    return kept, split
end

--------------------------------------------------------------------------------
-- Splitting the extra off
--------------------------------------------------------------------------------

local function Has(path)
    return Items.Resolve and Items.Resolve(path) ~= nil
end

local function InCombat()
    local fn = rawget(_G, "InCombatLockdown")
    if type(fn) ~= "function" then return false end
    local ok, fighting = pcall(fn)
    return ok and fighting and true or false
end

local function CursorBusy()
    local has = Items.Call({ "CursorHasItem" })
    if has then return true end
    local kind = Items.Call({ "GetCursorInfo" })
    return kind ~= nil
end

local function CanSplit()
    return Has("C_Container.SplitContainerItem") or Has("SplitContainerItem")
end

--- An empty slot in a bag that takes anything, or nil.
function KeepHere:FreeSlot()
    local last = tonumber(_G.NUM_BAG_SLOTS) or 4
    for _, bag in ipairs(ns.Bags.BagIDs()) do
        if bag <= last then
            local _, family = Items.Call({ "C_Container.GetContainerNumFreeSlots", "GetContainerNumFreeSlots" }, bag)
            if family == nil or family == 0 then
                local slots = tonumber(Items.Call(Items.NUM_SLOTS, bag)) or 0
                for slot = 1, slots do
                    if not ns.Bags.ReadSlot(bag, slot) then return bag, slot end
                end
            end
        end
    end
    return nil
end

--- Can Butler split a stack now? A free slot and a client that splits.
function KeepHere:CanSplitNow()
    return CanSplit() and self:FreeSlot() ~= nil
end

--- The stacks to split, from the window's lists (Verdicts:Groups): each
--- { bag, slot, itemID, count, extra }. One is split a little later.
function KeepHere:SplitSoon(jobs)
    if not jobs or #jobs == 0 then return end
    self.pending = jobs
    if self.waiting then return end
    self.waiting = true
    C_Timer.After(self.SPLIT_WAIT, function()
        KeepHere.waiting = false
        KeepHere:SplitNext()
    end)
end

--- Split the first stack still waiting. The bag events that follow lay the
--- lists out again, and that asks for the next.
function KeepHere:SplitNext()
    local jobs = self.pending
    self.pending = nil
    if not jobs then return false end
    if not (ns.UI and ns.UI.IsShown and ns.UI:IsShown()) then return false end
    if InCombat() or CursorBusy() then return false end
    local opened = ns.Verdicts and ns.Verdicts.forgotAt
    if self.triesAt ~= opened then self.tries, self.triesAt = {}, opened end
    self.tries = self.tries or {}
    for _, job in ipairs(jobs) do
        local tries = self.tries[job.itemID] or 0
        if tries < self.SPLITS then
            self.tries[job.itemID] = tries + 1
            if self:Split(job) then return true end
        end
    end
    return false
end

--- Split `extra` off one stack into a free slot, or into `toBag`,
--- `toSlot`. True when it was done.
function KeepHere:Split(job)
    if not CanSplit() then return false end
    local entry = ns.Bags.ReadSlot(job.bag, job.slot)
    if not entry or entry.itemID ~= job.itemID or entry.locked or entry.count ~= job.count then
        return false
    end
    if not job.extra or job.extra <= 0 or job.extra >= entry.count then return false end
    local bag, slot = job.toBag, job.toSlot
    if not bag then bag, slot = self:FreeSlot() end
    if not bag then return false end
    Items.Call({ "C_Container.SplitContainerItem", "SplitContainerItem" }, job.bag, job.slot, job.extra)
    Items.Call({ "C_Container.PickupContainerItem", "PickupContainerItem" }, bag, slot)
    -- Anything still held goes back where it came from.
    if CursorBusy() then Items.Call({ "ClearCursor" }) end
    return true
end

function KeepHere:OnEnable()
    -- Keep the copy in this character's own save up to date, and its name.
    local guid = self.PlayerGUID()
    local record = guid and Record(guid)
    if record then
        record.name = self.PlayingName() or record.name
        CopyMine(record.items)
    end
end

--------------------------------------------------------------------------------
-- Chat
--------------------------------------------------------------------------------

--- Print this character's list (with /bbutler lists).
function KeepHere:PrintMine()
    local guid = self.PlayerGUID()
    local list = guid and self:Items(guid) or {}
    if #list == 0 then return end
    local names = {}
    for _, each in ipairs(list) do
        local _, link = Items.Call({ "C_Item.GetItemInfo", "GetItemInfo" }, each.itemID)
        names[#names + 1] = L.Format("%s: %s", link or each.name, KeepHere.Shown(each.count))
    end
    ns.PrintRaw(("  |c%s%s|r %s"):format(ns.COLORS.muted,
        L.Format("Keep on this character (%d):", #list), table.concat(names, ", ")))
end
