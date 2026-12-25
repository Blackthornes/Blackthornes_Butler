-- Blackthornes Butler -- Logic/QuestBuy.lua
-- Buy quest items (a player asked on Discord, the owner said yes,
-- 2026-10-18, off unless ticked): at the auction house, the Jobs group
-- lists each item an open quest still needs (Quests:ToBuy) under the
-- "For your quests" line, with what it should cost and its own Buy button.
--
-- Nothing is bought without two clicks. Buy asks the game for the real
-- price of that many (C_AuctionHouse.StartCommoditiesPurchase), the row
-- then shows the total, and only Pay spends it
-- (ConfirmCommoditiesPurchase). A price that moves while it waits is shown
-- again and needs Pay again. Gear and other items not sold in stacks can't
-- be bought this way, so their row has Tradeskills' Search instead
-- (Quests:Search for that one item).
--
-- The price shown before the click is Tradeskills' public price
-- (_G.BlackthornesTS_API.GetPrice, read in a pcall); without it the row
-- has no price until Buy is clicked.
--
-- What was bought comes by mail, so the quest log still counts it as
-- missing. Its row then says it is in the mail and has no button, and For
-- your quests leaves it out, until the quest has it (QuestBuy:Coming).
--
-- Saved, never rename them: questBuy (account wide, off unless ticked;
-- Settings, Selling page, "Buy Quest Items:", and /bbutler quests buy
-- on|off) and, per character, questBought
-- ([itemID] = { count, bought, have, at }).

local _, ns = ...
local L = ns.L

local QuestBuy = ns.NewModule("QuestBuy")

local Items = ns.Items

-- How long Buy waits for the game's price before it gives up.
QuestBuy.QUOTE_WAIT = 10
-- How long Pay waits for the game to say the buy went through.
QuestBuy.BUY_WAIT = 15
-- How long after a mailbox shuts the quest log can still be catching up.
QuestBuy.MAIL_LAG = 5
-- How long after Pay an answer still counts once the wait was given up.
QuestBuy.LATE = 60

-- A bought item waits in the mail this long, then the game takes it away.
QuestBuy.MAIL_KEEP = 30 * 24 * 60 * 60

-- Moves whenever a row's words or button change.
QuestBuy.version = 0

-- The one buy under way: { itemID, count, phase = "asking" | "quoted" |
-- "buying", unit, total, at }, or nil.
QuestBuy.pending = nil

-- C_AuctionHouse's commodity status: 1 is an item sold one at a time, 2 one
-- sold in stacks, and 0 not known yet.
local NOT_A_STACK, A_STACK = 1, 2

local function Now()
    return type(GetTime) == "function" and GetTime() or 0
end

local function Moved()
    QuestBuy.version = QuestBuy.version + 1
    if ns.UI and ns.UI.IsShown and ns.UI:IsShown() then ns.UI:Refresh(true) end
end

function QuestBuy:IsOn()
    return ns.db ~= nil and ns.db.questBuy == true and ns.Quests ~= nil and ns.Quests:IsOn()
end

function QuestBuy:SetOn(on)
    ns.db.questBuy = on and true or false
    if not on then self:Cancel() end
    Moved()
end

--- Are the rows shown? At the auction house, ticked, on a client that
--- can buy from it.
function QuestBuy:Shows()
    return self:IsOn() and ns.Quests.auctionOpen == true
        and Items.Resolve("C_AuctionHouse.StartCommoditiesPurchase") ~= nil
end

--- The rows under the For your quests line: one an item still to buy,
--- then one for each already bought and on its way.
function QuestBuy:Rows()
    local rows = {}
    if not self:Shows() then return rows end
    local items, coming = ns.Quests:ToBuy()
    for _, item in ipairs(items) do rows[#rows + 1] = { type = "questbuy", item = item } end
    for _, item in ipairs(coming) do rows[#rows + 1] = { type = "questbuy", item = item } end
    return rows
end

--------------------------------------------------------------------------------
-- Bought, and still in the mail
--------------------------------------------------------------------------------

local function Bought(make)
    local char = ns.charDB
    if not char then return {} end
    if type(char.questBought) ~= "table" then
        if not make then return {} end
        char.questBought = {}
    end
    return char.questBought
end

local function Note(itemID)
    local note = Bought()[itemID]
    if type(note) ~= "table" then return nil end
    local count, have, at = tonumber(note.count), tonumber(note.have), tonumber(note.at)
    if not (count and have and at) or time() - at >= QuestBuy.MAIL_KEEP then return nil end
    return note, math.floor(count), have
end

--- At a mailbox, or only just gone from it (the quest log is read a moment
--- after the bags fill).
function QuestBuy:AtMail()
    if ns.Errands and ns.Errands.mailOpen then return true end
    return self.leftMail ~= nil and Now() - self.leftMail < QuestBuy.MAIL_LAG
end

--- How many of an item were bought and are still in the mail, and how many
--- were bought. `item` is what the quest log says of it: at a mailbox,
--- `have` going up is the mail being opened. Anywhere else it is loot, or
--- items put in the bank coming back, and the mail is as it was.
function QuestBuy:Coming(item)
    local note, count, before = Note(item.itemID)
    if not note then return 0 end
    if self:AtMail() then count = math.max(0, count - math.max(0, item.have - before)) end
    return count, tonumber(note.bought) or count
end

--- The quest log was read (Quests:Read): each note keeps what is still on
--- its way. It goes once all came or the quests have enough. An item the
--- log doesn't name keeps its note, since names load late.
function QuestBuy:LogRead(byItem)
    local notes = Bought()
    for itemID in pairs(notes) do
        local item, note = byItem[itemID], Note(itemID)
        if not note then
            notes[itemID] = nil
        elseif item then
            note.count, note.have = self:Coming(item), item.have
            if note.count <= 0 or item.need <= 0 then notes[itemID] = nil end
        end
    end
end

--- Tradeskills' price for one, in copper, or nil.
function QuestBuy.Estimate(itemID)
    local api = rawget(_G, "BlackthornesTS_API")
    if type(api) ~= "table" or type(api.GetPrice) ~= "function" then return nil end
    local ok, price = pcall(api.GetPrice, itemID)
    price = ok and tonumber(price) or nil
    if price and price > 0 then return math.floor(price) end
    return nil
end

--- Where the bags hold one of an item, as the game's own ItemLocation, or nil.
local function InBags(itemID)
    local maker = rawget(_G, "ItemLocation")
    if type(maker) ~= "table" then return nil end
    for _, entry in pairs(ns.Bags.slots or {}) do
        if entry.itemID == itemID then
            local where = Items.Ask(maker, "CreateFromBagAndSlot", entry.bag, entry.slot)
            if where and Items.Ask(where, "IsValid") == true then return where end
        end
    end
    return nil
end

--- "buy" for an item sold in stacks (or one nobody can say yet),
--- "search" for one sold one at a time. The game answers for an item in the
--- bags and refuses an item ID, so one not carried goes by its stack size:
--- what never stacks is sold one at a time.
function QuestBuy.Kind(itemID)
    local where = InBags(itemID)
    local status = where and Items.Call({ "C_AuctionHouse.GetItemCommodityStatus" }, where)
    if status == NOT_A_STACK then return "search" end
    if status == A_STACK then return "buy" end
    return ns.Trash.MaxStack(itemID) == 1 and "search" or "buy"
end

--- The buy under way for this item, or nil.
function QuestBuy:PendingFor(itemID)
    local pending = self.pending
    if pending and pending.itemID == itemID then return pending end
    return nil
end

local function QuestNames(item)
    local names = table.concat(item.quests or {}, ", ")
    if names == "" then names = L["your quest"] end
    return names
end

--- The row's line under the name, and the money shown on its right.
function QuestBuy:Text(item)
    if item.bought then return L.Format("You bought %d. They are in the mail.", item.bought), nil end
    local pending = self:PendingFor(item.itemID)
    if pending and pending.total and (pending.phase == "quoted" or pending.phase == "buying") then
        return L.Format("%d for %s. Click Pay to buy them.", pending.count, Items.FormatMoney(pending.total)),
            pending.total
    end
    local quests = QuestNames(item)
    if QuestBuy.Kind(item.itemID) == "search" then
        return L.Format("%d for %s. Pick it in the auction house window.", item.count, quests), nil
    end
    local each = QuestBuy.Estimate(item.itemID)
    if each then
        return L.Format("%d for %s. About %s in all.", item.count, quests, Items.FormatMoney(each * item.count)),
            each * item.count
    end
    return L.Format("%d for %s.", item.count, quests), nil
end

--- The row's button: its words, its hover and whether it can be clicked,
--- or nil for no button.
function QuestBuy:Button(item)
    if item.bought then return nil end
    if QuestBuy.Kind(item.itemID) == "search" then
        if not ns.Quests.CanSearch() then return nil end
        return L["Search"], nil, true
    end
    local pending = self:PendingFor(item.itemID)
    if pending and (pending.phase == "quoted" or pending.phase == "buying") then
        return L["Pay"], L.Format("Buys %d %s for %s.", pending.count, ns.Jobs.ItemName(item.itemID),
            Items.FormatMoney(pending.total)), pending.phase == "quoted"
    end
    return L["Buy"], L["Checks the price. Nothing is bought until you click Pay."], pending == nil
end

--------------------------------------------------------------------------------
-- The clicks
--------------------------------------------------------------------------------

--- Give up on the buy under way, telling the game when it was asked.
function QuestBuy:Cancel()
    local pending = self.pending
    if not pending then return end
    self.pending = nil
    -- Paid for: the game may still say it went through.
    if pending.paid then self.late = pending end
    if pending.phase ~= "buying" then
        pcall(function()
            local cancel = Items.Resolve("C_AuctionHouse.CancelCommoditiesPurchase")
            if cancel then cancel() end
        end)
    end
    Moved()
end

--- The row's button was clicked.
function QuestBuy:Click(item)
    if not (item and item.itemID) or item.bought then return end
    if QuestBuy.Kind(item.itemID) == "search" then
        if ns.Quests:Search({ { itemID = item.itemID, count = item.count } }) then Moved() end
        return
    end
    local pending = self:PendingFor(item.itemID)
    if pending and pending.phase == "quoted" then return self:Pay(pending) end
    if pending then return end
    if not self:Shows() then return end
    -- Another item's buy waiting on Pay is let go.
    if self.pending then self:Cancel() end
    local start = Items.Resolve("C_AuctionHouse.StartCommoditiesPurchase")
    local ok = start and pcall(start, item.itemID, item.count)
    if not ok then
        ns.Print(L.Format("Couldn't buy %s. Try again.", ns.Jobs.ItemName(item.itemID)))
        return
    end
    local mine = { itemID = item.itemID, count = item.count, phase = "asking", at = Now() }
    self.pending = mine
    Moved()
    C_Timer.After(QuestBuy.QUOTE_WAIT, function()
        if QuestBuy.pending == mine and mine.phase == "asking" then
            QuestBuy:Cancel()
            ns.Print(L.Format("Couldn't buy %s. Try again.", ns.Jobs.ItemName(mine.itemID)))
        end
    end)
end

--- Pay was clicked: spend the total the row shows.
function QuestBuy:Pay(pending)
    local money = Items.Purse()
    if money and pending.total and money < pending.total then
        ns.Print(L.Format("You need %s for that.", Items.FormatMoney(pending.total)))
        return
    end
    local confirm = Items.Resolve("C_AuctionHouse.ConfirmCommoditiesPurchase")
    local ok = confirm and pcall(confirm, pending.itemID, pending.count)
    if not ok then
        self:Cancel()
        ns.Print(L.Format("Couldn't buy %s. Try again.", ns.Jobs.ItemName(pending.itemID)))
        return
    end
    pending.phase, pending.paid = "buying", true
    pending.at = Now()
    Moved()
    C_Timer.After(QuestBuy.BUY_WAIT, function()
        if QuestBuy.pending == pending and pending.phase == "buying" then
            QuestBuy:Cancel()
            ns.Print(L.Format("Couldn't buy %s. Try again.", ns.Jobs.ItemName(pending.itemID)))
        end
    end)
end

--------------------------------------------------------------------------------
-- What the game answers
--------------------------------------------------------------------------------

--- The game's price for the buy asked for. A price that comes while it is
--- buying moved under it, so it waits for Pay again.
function QuestBuy:PriceUpdated(_, total)
    local pending = self.pending
    if not pending then return end
    total = tonumber(total)
    if not total then return end
    pending.total = math.floor(total)
    pending.phase = "quoted"
    Moved()
end

function QuestBuy:Unavailable()
    local pending = self.pending
    if not pending then return end
    self.pending = nil
    Moved()
    ns.Print(L.Format("Nobody is selling %d %s right now.", pending.count, ns.Jobs.ItemName(pending.itemID)))
end

--- The paid buy the game's answer is about: the one under way, else one
--- let go a moment ago (the auction house closed right after Pay, or a slow
--- answer).
function QuestBuy:TakePaid()
    local pending, late = self.pending, self.late
    self.late = nil
    if pending and pending.paid then
        self.pending = nil
        return pending
    end
    if late and Now() - late.at < QuestBuy.LATE then return late end
    return nil
end

function QuestBuy:Succeeded()
    local pending = self:TakePaid()
    if not pending then
        -- A buy made in another window: the price asked for here is gone.
        if self.pending then
            self.pending = nil
            Moved()
        end
        return
    end
    ns.Print(L.Format("Bought %d %s.", pending.count, ns.Jobs.ItemName(pending.itemID)))
    -- It comes by mail, so the quest log goes on asking for it.
    local quest = ns.Quests and ns.Quests:For(pending.itemID)
    local count = (quest and self:Coming(quest) or 0) + pending.count
    Bought(true)[pending.itemID] = { count = count, bought = count, have = quest and quest.have or 0, at = time() }
    if ns.Quests then ns.Quests:Stale() end
    Moved()
end

function QuestBuy:Failed()
    local pending = self:TakePaid() or self.pending
    if not pending then return end
    self.pending = nil
    Moved()
    ns.Print(L.Format("Couldn't buy %s. Try again.", ns.Jobs.ItemName(pending.itemID)))
end

function QuestBuy:OnEnable()
    ns.RegisterEvent(self, "COMMODITY_PRICE_UPDATED", function(_, _, unit, total) QuestBuy:PriceUpdated(unit, total) end)
    ns.RegisterEvent(self, "COMMODITY_PRICE_UNAVAILABLE", function() QuestBuy:Unavailable() end)
    ns.RegisterEvent(self, "COMMODITY_PURCHASE_SUCCEEDED", function() QuestBuy:Succeeded() end)
    ns.RegisterEvent(self, "COMMODITY_PURCHASE_FAILED", function() QuestBuy:Failed() end)
    ns.RegisterEvent(self, "MAIL_CLOSED", function() QuestBuy.leftMail = Now() end)
    ns.RegisterEvent(self, "AUCTION_HOUSE_CLOSED", function() QuestBuy:Cancel() end)
end

function QuestBuy:ProbeText()
    return ("on %s, StartCommoditiesPurchase %s, ConfirmCommoditiesPurchase %s, Tradeskills price %s"):format(
        tostring(self:IsOn()),
        Items.Resolve("C_AuctionHouse.StartCommoditiesPurchase") and "found" or "missing",
        Items.Resolve("C_AuctionHouse.ConfirmCommoditiesPurchase") and "found" or "missing",
        type(rawget(_G, "BlackthornesTS_API")) == "table" and "yes" or "no")
end
