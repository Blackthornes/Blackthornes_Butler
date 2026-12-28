-- Blackthornes Butler -- UI/VerdictTip.lua
-- Butler's verdict on item tooltips: one line, "Butler: Sell" with the
-- value it used (a player asked; the owner said yes 2026-10-13, as the
-- last line on the tooltip and only while Butler is loaded).
--
-- Only items in the bags of the character playing get the line, since a
-- verdict is about something carried. A hover reads one slot (the hovered
-- bag slot, else where Butler last saw the item) and takes the window's
-- verdict when that is up to date, else judges just that one item
-- (Verdicts:Judge keeps its answer). Nothing runs while no tooltip shows
-- an item.
--
-- Nothing is written on the game's tooltips but the word beside the name
-- (ShowTop): the lines go through the shared block (UI/TooltipBlock.lua).

local _, ns = ...
local L = ns.L

local VerdictTip = ns.NewModule("VerdictTip")

-- The line's key for Off, Shift or Always (UI/TooltipShift.lua). Whether it
-- is on at all stays in ns.db.verdictTip.
VerdictTip.SHIFT_KEY = "verdictTip"
ns.TooltipShift.KEYS = { "whoHas", VerdictTip.SHIFT_KEY, "vendorPrice" }

function VerdictTip:Enabled()
    return ns.db ~= nil and ns.db.verdictTip ~= false
end

--- Turn the line on or off (Settings and /bbutler tooltip).
function VerdictTip:SetEnabled(on)
    ns.db.verdictTip = on and true or false
end

--- The bag and slot a tooltip's owner is, when it is a bag's item button
--- (its GetBagID, else its bag frame's ID, and its own ID). Read in a
--- pcall; the slot is checked against the item before it is used.
local function OwnerSlot(tooltip)
    local ok, bag, slot = pcall(function()
        local owner = tooltip.GetOwner and tooltip:GetOwner()
        if type(owner) ~= "table" or type(owner.GetID) ~= "function" then return nil end
        local bagID
        if type(owner.GetBagID) == "function" then
            bagID = owner:GetBagID()
        elseif type(owner.GetParent) == "function" then
            local parent = owner:GetParent()
            if type(parent) == "table" and type(parent.GetID) == "function" then bagID = parent:GetID() end
        end
        return bagID, owner:GetID()
    end)
    if ok and type(bag) == "number" and type(slot) == "number" and slot > 0 then return bag, slot end
    return nil
end
VerdictTip.OwnerSlot = OwnerSlot

--- The slot as the client has it now, if it still holds `itemID`: the kept
--- entry when nothing in it changed (the window's verdict knows it), else
--- a fresh one with its quest read.
local function Fresh(bag, slot, itemID)
    local entry = ns.Bags.ReadSlot(bag, slot)
    if not (entry and entry.itemID == itemID) then return nil end
    local kept = ns.Bags.slots[bag .. ":" .. slot]
    if kept and kept.key == entry.key then return kept end
    entry.quest = ns.Bags.ReadQuest(bag, slot, itemID)
    return entry
end

--- A carried slot holding `itemID`: the hovered bag slot when the tooltip
--- belongs to one, else the first slot Butler's last read saw it in,
--- read again to be sure. Butler reads the bags only while its window or
--- a vendor is up, so a hover that finds nothing on stale bags asks for
--- one read (spread over frames), for the next hover. Nil when not carried.
function VerdictTip:Entry(itemID, tooltip)
    local bag, slot = OwnerSlot(tooltip)
    if bag then
        local entry = Fresh(bag, slot, itemID)
        if entry then return entry end
    end

    local version = ns.Bags.version
    if self.byIDVersion ~= version or not self.byID then
        local byID = {}
        for _, kept in pairs(ns.Bags.slots) do
            local id = kept.itemID
            local known = id and byID[id]
            if id and (not known or kept.bag < known.bag
                or (kept.bag == known.bag and kept.slot < known.slot)) then
                byID[id] = kept
            end
        end
        self.byID, self.byIDVersion = byID, version
    end
    local kept = self.byID[itemID]
    local entry = kept and Fresh(kept.bag, kept.slot, itemID)
    if entry then return entry end

    if ns.Bags.stale and not ns.Bags.scanning then ns.Bags:Scan() end
    return nil
end

--- The window's row for this slot, when the kept groups are up to date:
--- it knows which copies an alt's upgrade takes.
local function KeptRow(entry)
    local cache = ns.Verdicts.groupCache
    if not (cache and cache.bags == ns.Bags.version and cache.verdicts == ns.Verdicts.version) then return nil end
    return cache.rowOf[entry]
end

--- The line for a carried item: left ("Butler: Mail to Bob Stone"),
--- right (what one is worth, or nil) and, for a mail, the reason it goes.
--- Nil when not carried.
function VerdictTip:Line(itemID, tooltip)
    local entry = itemID and self:Entry(itemID, tooltip)
    if not entry then return nil end
    ns.Verdicts:ForgetIfOld()
    local verdict, unit, to, reason, craft, heldFor
    local row = KeptRow(entry)
    if row then
        verdict, unit, to, reason, craft = row.verdict, row.unit, row.mailTo, row.reason, row.craft
        heldFor = row.heldFor
    else
        local extra
        verdict, reason, unit, extra = ns.Verdicts:Judge(entry)
        to = type(extra) == "table" and extra.to or nil
        craft = type(extra) == "table" and extra.craft or nil
        heldFor = type(extra) == "table" and extra.heldFor or nil
    end
    local label = verdict and ns.Verdicts.LABELS[verdict]
    if not label then return nil end
    local left, answer
    local details = verdict == "craft" and type(craft) == "table" and type(craft.name) == "string"
        and self:DetailsOn()
    if verdict == "mail" and type(to) == "string" and to ~= "" then
        left, answer = L.Format("Butler: Mail to %s", to), L.Format("Mail to %s", to)
    elseif details then
        left, answer = L.Format("Butler: Craft %s", craft.name), L.Format("Craft %s", craft.name)
    else
        left, answer = L.Format("Butler: %s", label), label
    end
    local right = (type(unit) == "number" and unit > 0) and L.Format("%s each", ns.Items.FormatMoney(unit)) or nil
    -- A mail says why under it (to disenchant, an upgrade, your list), so
    -- "Mail to NAME" is never read as "NAME can wear it". The words are
    -- the window's own reason, already in every language. Gear kept until
    -- an alt is close to its level says so the same way.
    local why = nil
    if (verdict == "mail" or heldFor) and type(reason) == "string" and reason ~= "" then why = reason end
    if details then why = VerdictTip.CraftWhy(craft) end
    return left, right, why, answer, verdict
end

--- Whether "Craft Details:" is ticked: off unless the player ticks it
--- (the owner said build it as an optional thing, 2026-11-14).
function VerdictTip:DetailsOn()
    return ns.db ~= nil and ns.db.craftDetails == true
end

function VerdictTip:SetDetails(on)
    if not ns.db then return end
    ns.db.craftDetails = on and true or false
end

--------------------------------------------------------------------------------
-- Butler Beside Item Name (a player asked on Discord; the owner said build
-- it 2026-12-04, from a mockup)
--------------------------------------------------------------------------------

-- The answer on the right of the tooltip's first line, beside the item's
-- name, in the color of its bag mark, so it is seen at once. Off unless
-- the player turns it on (`verdictTop`, never rename it). The game can't
-- add a line above the name, so this is the one place Butler writes into
-- a line it did not add: only that line's empty right side, only while
-- the switch is on, and the word comes off when the tooltip clears. A
-- right side that something else wrote is left alone.

--- Whether "Butler Beside Item Name:" is on.
function VerdictTip:TopOn()
    return ns.db ~= nil and ns.db.verdictTop == true
end

function VerdictTip:SetTop(on)
    if not ns.db then return end
    ns.db.verdictTop = on and true or false
end

-- Where each answer's color comes from: its bag mark (UI/Marks.lua), else
-- a Theme key.
VerdictTip.TOP_MARKS = { sell = "sell", mail = "mail", keep = "keep", disenchant = "disenchant",
    craft = "craft", quest = "quest" }
VerdictTip.TOP_THEME = { auction = "auction", bank = "rare", wait = "muted", look = "muted" }

function VerdictTip.TopColor(verdict)
    local mark = VerdictTip.TOP_MARKS[verdict]
    local kind = mark and ns.Marks and ns.Marks.KINDS and ns.Marks.KINDS[mark]
    if type(kind) == "table" and type(kind[2]) == "table" then return kind[2][1], kind[2][2], kind[2][3] end
    return ns.Theme.Unpack(VerdictTip.TOP_THEME[verdict] or "accent")
end

-- [tooltip] = the word Butler put beside the name this showing.
VerdictTip.topWords = setmetatable({}, { __mode = "k" })
VerdictTip.topHooked = setmetatable({}, { __mode = "k" })

--- The right side of a tooltip's first line, or nil.
local function NameRight(tooltip)
    local ok, text = pcall(function()
        local name = tooltip:GetName()
        if type(name) ~= "string" then return nil end
        return _G[name .. "TextRight1"]
    end)
    if ok and type(text) == "table" then return text end
    return nil
end

--- Take Butler's word off the name line, if it is still ours.
function VerdictTip:ClearTop(tooltip)
    local word = self.topWords[tooltip]
    if not word then return end
    self.topWords[tooltip] = nil
    local right = NameRight(tooltip)
    if not right then return end
    pcall(function()
        if right:GetText() == word then
            right:SetText("")
            right:Hide()
        end
    end)
end

--- Put `answer` beside the item's name. Never raises.
function VerdictTip:ShowTop(tooltip, verdict, answer)
    if not self:TopOn() or type(answer) ~= "string" or answer == "" then return end
    local right = NameRight(tooltip)
    if not right then return end
    if not self.topHooked[tooltip] and type(tooltip.HookScript) == "function" then
        local hooked = pcall(tooltip.HookScript, tooltip, "OnTooltipCleared", function(shown)
            VerdictTip:ClearTop(shown)
        end)
        self.topHooked[tooltip] = hooked
    end
    pcall(function()
        local mine = self.topWords[tooltip]
        local now = right:GetText()
        if right:IsShown() and type(now) == "string" and now ~= "" and now ~= mine then return end
        right:SetText(answer)
        right:SetTextColor(VerdictTip.TopColor(verdict))
        right:Show()
        self.topWords[tooltip] = answer
    end)
end

--- The grey line under "Butler: Craft NAME": "With Tin Bar." for the other
--- materials carried, "Needs 4 Tin Bar." for what is missing, then what it
--- earns. Only from what Tradeskills already said; nothing is read again.
function VerdictTip.CraftWhy(craft)
    local parts, missing = {}, {}
    local needs = type(craft.needs) == "table" and craft.needs or {}
    for _, need in ipairs(needs) do missing[need.itemID] = true end
    local with = {}
    for _, other in ipairs(type(craft.others) == "table" and craft.others or {}) do
        if other.itemID and not missing[other.itemID] then
            with[#with + 1] = ns.Verdicts.NeedName(other.itemID)
        end
    end
    if #with > 0 then parts[#parts + 1] = L.Format("With %s.", table.concat(with, ", ")) end
    local short = {}
    for _, need in ipairs(needs) do
        short[#short + 1] = ("%d %s"):format(need.count, ns.Verdicts.NeedName(need.itemID))
    end
    if #short > 0 then parts[#parts + 1] = L.Format("Needs %s.", table.concat(short, ", ")) end
    if type(craft.gain) == "number" and craft.gain > 0 then
        parts[#parts + 1] = L.Format("About %s more than selling it.", ns.Items.FormatMoney(craft.gain))
    end
    if #parts == 0 then return nil end
    return table.concat(parts, " ")
end

--------------------------------------------------------------------------------
-- The shared tooltip block (UI/TooltipBlock.lua, 2026-11-21)
--------------------------------------------------------------------------------

--- "Butler Says:" and what Butler would do: "Sell, 12s each", both in teal
--- so Butler's line stands out (2026-12-28). The reason or craft details
--- under it stay grey. Lines and whether held back.
function VerdictTip:BlockLines(tooltip, data)
    if not ns.WhoHas.Decorates(tooltip) or not self:Enabled() then return nil end
    local itemID = ns.WhoHas.ItemID(tooltip, data)
    if not itemID then return nil end
    local left, right, why, answer, verdict = self:Line(itemID, tooltip)
    if not left then return nil end
    -- Beside the name whatever Shift says: it is there to be seen at once.
    self:ShowTop(tooltip, verdict, answer)
    if not ns.TooltipShift:Shows(self.SHIFT_KEY) then return nil, true end
    local teal = { ns.Theme.Unpack("advice") }
    local says = right and L.Format("%s, %s", answer, right) or answer
    -- The glass look writes money in white, which would win over the teal.
    says = says:gsub("|cffffffff(.-)|r", "%1")
    local lines = { { L["Butler Says:"], says, leftColor = teal, rightColor = teal } }
    if why then lines[2] = { why, leftColor = { 0.7, 0.7, 0.7 }, wrap = true } end
    return ns.WhoHas.MarkShift(lines, self.SHIFT_KEY)
end

--- What a vendor pays and charges, for the price part of the block.
function VerdictTip:PriceLines(tooltip, data)
    if not ns.WhoHas.Decorates(tooltip) then return nil end
    local itemID = ns.WhoHas.ItemID(tooltip, data)
    return ns.VendorPrices:BlockLines(tooltip, itemID)
end

--- Hand the block Butler's advice and vendor prices.
function VerdictTip:Provide()
    local block = ns.TooltipBlock
    block:Provide("Butler:price", "price", 2, function(tooltip, data)
        return VerdictTip:PriceLines(tooltip, data)
    end)
    block:Provide("Butler:advice", "advice", 2, function(tooltip, data)
        return VerdictTip:BlockLines(tooltip, data)
    end)
    block:Install()
    self.installed = "tooltip block"
end

--- One line for /bbutler probe.
function VerdictTip:ProbeText()
    return (self.installed or "not hooked yet") .. (self:Enabled() and "" or ", turned off")
end

function VerdictTip:OnEnable()
    self:Provide()
end

ns.RegisterCommand("tooltip", L["show or hide Butler's advice on the tooltips of items in your bags"], function()
    VerdictTip:SetEnabled(not VerdictTip:Enabled())
    ns.Print(VerdictTip:Enabled() and L["item tooltips show what Butler would do with them."]
        or L["item tooltips no longer show what Butler would do with them."])
end)

-- Craft Details: typed only, so it stays out of the help line.
ns.commands.craftdetails = { fn = function(arg)
    arg = (arg or ""):lower():match("^%s*(.-)%s*$")
    local on
    if arg == "on" then on = true elseif arg == "off" then on = false
    else on = not VerdictTip:DetailsOn() end
    VerdictTip:SetDetails(on)
    ns.Print(L["Craft Details:"] .. " " .. (on and L["On"] or L["Off"]))
end }
