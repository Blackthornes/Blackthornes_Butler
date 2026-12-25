-- Blackthornes Butler -- Logic/Sisters.lua
-- What the other four Blackthornes addons say about an item.
--
-- Each sister has one call made for Butler (see CLAUDE.md, "How Butler
-- talks to the other four"), read only, inside a pcall, with no TOC
-- dependency. A sister that is not loaded, has no Butler call yet, raises
-- or answers something other than a table is simply not asked: its steps
-- in Logic/Verdicts.lua are skipped and Butler judges as it did on its own.
--
-- Verdicts:Judge keeps its verdict per item until Verdicts.version moves,
-- which it does whenever the Butler window opens. Only Tradeskills' answers
-- are kept here, for a moment (Sisters.SOON), so each sister is asked about
-- an item once per look.

local _, ns = ...

local L = ns.L

local Sisters = ns.NewModule("Sisters")

-- name = the global and whether Advise takes the item ID or the link.
-- Equipment also takes the bag and slot, which is how it tells soulbound
-- gear apart (its sell coin).
Sisters.LIST = {
    ts = { name = "Tradeskills", global = "BlackthornesTS", byLink = false },
    equipment = { name = "Equipment", global = "BlackthornesEquipment", byLink = true },
    farmer = { name = "Farmer", global = "BlackthornesFarmer", byLink = false },
    pets = { name = "Pets", global = "BlackthornesPets", byLink = false },
}

--- The sister's Butler table, when it is loaded and answers Butler.
function Sisters.Butler(key)
    local info = Sisters.LIST[key]
    if not info then return nil end
    local global = rawget(_G, info.global)
    if type(global) ~= "table" then return nil end
    local butler = rawget(global, "Butler")
    if type(butler) ~= "table" or type(butler.Advise) ~= "function" then return nil end
    return butler
end

-- What Tradeskills said a moment ago. It weighs prices and queues for each
-- answer, and one look asks several times for the same item: a rule, the
-- next rule, a second copy, the bag window's marks. An answer is used again
-- for SOON seconds, while the verdicts stand and as many are carried, and
-- only for an item being judged (Verdicts:Judge gives its entry `judgeKey`).
-- The values are weak, so nothing is held for longer than it is of use.
Sisters.SOON = 1
local soon, soonAt, soonVersion, soonForgot = nil, 0, nil, nil
-- [the entry's key] = does a craft want it, for as long as the verdicts
-- stand, as the verdicts themselves do.
local wants, wantsVersion, wantsForgot = {}, nil, nil

local function Wants()
    local verdicts = ns.Verdicts
    if wantsVersion ~= verdicts.version or wantsForgot ~= verdicts.forgot then
        wants, wantsVersion, wantsForgot = {}, verdicts.version, verdicts.forgot
    end
    return wants
end

local function CraftWants(answer)
    return (Sisters.Number(answer, "need") or 0) > 0 or (Sisters.Number(answer, "mailCount") or 0) > 0
end

local function Soon(entry)
    local base = entry.judgeKey
    local clock = base and rawget(_G, "GetTime")
    if type(clock) ~= "function" or entry.judgeCount ~= ns.Bags:Carried(entry.itemID) then return nil end
    local now, verdicts = clock(), ns.Verdicts
    if not soon or now - soonAt > Sisters.SOON or now < soonAt
        or soonVersion ~= verdicts.version or soonForgot ~= verdicts.forgot then
        soon = setmetatable({}, { __mode = "v" })
        soonAt, soonVersion, soonForgot = now, verdicts.version, verdicts.forgot
    end
    return soon, base
end

--- The verdict is not settled yet (Verdicts:Judge): ask afresh next time.
function Sisters.AskAgain(entry)
    if entry.judgeKey then wants[entry.judgeKey] = nil end
    if soon and entry.judgeKey then
        soon[entry.judgeKey], soon["craft|" .. entry.judgeKey] = nil, nil
    end
end

--- What one sister says about a carried item (`entry` from Bags), or nil.
function Sisters:Ask(key, entry)
    if key == "ts" then
        local kept, base = Soon(entry)
        if kept then
            local answer = kept[base]
            if answer == nil then
                answer = self:AskNow(key, entry) or false
                kept[base] = answer
                Wants()[base] = CraftWants(answer)
            end
            return answer or nil
        end
    end
    return self:AskNow(key, entry)
end

--- Does a craft or craft order want this carried item? Known from the
--- answer its verdict was made of, so nothing is asked twice.
function Sisters:CraftWants(entry)
    local base = entry.judgeKey
    if base and entry.judgeCount == ns.Bags:Carried(entry.itemID) then
        local known = Wants()[base]
        if known ~= nil then return known end
    end
    return CraftWants(self:Ask("ts", entry))
end

--- The same, asked now whatever was said before.
function Sisters:AskNow(key, entry)
    local butler = Sisters.Butler(key)
    if not butler then return nil end
    -- Tradeskills takes the link too once it says so (TAKES_LINK), so a
    -- random suffix ("of the Monkey") is priced as that suffix sells.
    local byLink = Sisters.LIST[key].byLink or rawget(butler, "TAKES_LINK") == true
    local arg = byLink and (entry.link or entry.itemID) or entry.itemID
    if arg == nil then return nil end
    local ok, answer
    if key == "equipment" then
        ok, answer = pcall(butler.Advise, butler, arg, entry.bag, entry.slot)
    else
        ok, answer = pcall(butler.Advise, butler, arg)
    end
    if not ok then
        if ns.Debug then ns.Debug("Butler:Advise raised in " .. Sisters.LIST[key].name) end
        return nil
    end
    if type(answer) ~= "table" then return nil end
    return answer
end

--- Everything the four say about an item: { ts, equipment, farmer, pets },
--- each a table or nil.
function Sisters:AskAll(entry)
    return {
        ts = self:Ask("ts", entry),
        equipment = self:Ask("equipment", entry),
        farmer = self:Ask("farmer", entry),
        pets = self:Ask("pets", entry),
    }
end

--------------------------------------------------------------------------------
-- Bought to disenchant (Tradeskills keeps the marks, 2026-10-11)
--------------------------------------------------------------------------------

--- Can Tradeskills mark an item bought to disenchant?
function Sisters.CanMarkBought()
    local butler = Sisters.Butler("ts")
    return butler ~= nil and type(butler.SetBoughtToDisenchant) == "function"
end

--- Mark `count` of an item bought to disenchant, or take the mark off.
-- @return true, or false and why
function Sisters:MarkBought(itemID, on, count)
    if not Sisters.CanMarkBought() then return false, L["Blackthornes Tradeskills isn't loaded."] end
    local butler = Sisters.Butler("ts")
    local ok, done, why = pcall(butler.SetBoughtToDisenchant, butler, itemID, on and true or false, count)
    if not ok then return false, L["Tradeskills couldn't mark it."] end
    return done == true, why
end

--------------------------------------------------------------------------------
-- Craft When It Pays More (a player asked, the owner said build it, 2026-10-19)
--------------------------------------------------------------------------------

--- The known craft that makes one of an item worth the most, from
--- Tradeskills, or nil. `carried` is how many the bags hold. The answer is
--- checked field by field: { recipeID, name, crafts, per, perItem, needs, others }.
--- With the `entry` being judged, an answer from a moment ago is used again.
function Sisters:CraftFor(itemID, carried, entry)
    local kept, base = nil, nil
    if entry then kept, base = Soon(entry) end
    if not kept then return self:CraftNow(itemID, carried) end
    base = "craft|" .. base
    local answer = kept[base]
    if answer == nil then
        answer = self:CraftNow(itemID, carried) or false
        kept[base] = answer
    end
    return answer or nil
end

function Sisters:CraftNow(itemID, carried)
    local butler = Sisters.Butler("ts")
    if not (butler and type(butler.CraftFor) == "function") then return nil end
    local ok, answer = pcall(butler.CraftFor, butler, itemID, carried)
    if not ok or type(answer) ~= "table" then return nil end
    local recipeID, crafts, perItem = Sisters.Number(answer, "recipeID"), Sisters.Number(answer, "crafts"),
        Sisters.Number(answer, "perItem")
    local name, per = Sisters.String(answer, "name"), Sisters.Number(answer, "per") or 1
    if not (recipeID and crafts and crafts >= 1 and perItem and name and per >= 1) then return nil end
    local function Lines(list)
        local out = {}
        if type(list) == "table" then
            for _, line in ipairs(list) do
                local id, count = Sisters.Number(line, "itemID"), Sisters.Number(line, "count")
                if id and count and count > 0 then out[#out + 1] = { itemID = id, count = count } end
            end
        end
        return out
    end
    -- others (since 2026-11-14): every other material the crafts use, carried or not
    return { recipeID = recipeID, name = name, crafts = math.floor(crafts), per = math.floor(per),
        perItem = perItem, needs = Lines(answer.needs), others = Lines(answer.others) }
end

--------------------------------------------------------------------------------
-- Keep Level Up Materials (a player asked, the owner said build it, 2026-11-17)
--------------------------------------------------------------------------------

local levelUpMap, levelUpVersion

--- The profession an orange or yellow craft on Tradeskills' Level Up list
--- uses `itemID` for (the client's name), or nil. Tradeskills is asked
--- once per look (Verdicts.version), not once per item.
function Sisters:LevelUpFor(itemID)
    local butler = Sisters.Butler("ts")
    if not (butler and type(butler.LevelUpMaterials) == "function") then return nil end
    local version = ns.Verdicts and ns.Verdicts.version
    if not levelUpMap or levelUpVersion ~= version then
        local ok, answer = pcall(butler.LevelUpMaterials, butler)
        levelUpMap = ok and type(answer) == "table" and answer or {}
        levelUpVersion = version
    end
    local name = levelUpMap[itemID]
    if type(name) ~= "string" or name == "" then return nil end
    return name
end

--------------------------------------------------------------------------------
-- Mats and recipes to alts (a player asked, the owner said build it, 2026-11-27)
--------------------------------------------------------------------------------

local altMap, altVersion

--- { to, count, profession } when another character's Road to 300 still
--- needs `itemID`, less what it has; nil otherwise. Tradeskills is asked
--- once per look (Verdicts.version), not once per item.
function Sisters:AltLevelUpFor(itemID)
    local butler = Sisters.Butler("ts")
    if not (butler and type(butler.AltLevelUp) == "function") then return nil end
    local version = ns.Verdicts and ns.Verdicts.version
    if not altMap or altVersion ~= version then
        local leaveOut = ns.Verdicts and ns.Verdicts.AltsLeftOut and ns.Verdicts:AltsLeftOut() or nil
        local ok, answer = pcall(butler.AltLevelUp, butler, leaveOut)
        altMap = ok and type(answer) == "table" and answer or {}
        altVersion = version
    end
    local need = altMap[itemID]
    if type(need) ~= "table" then return nil end
    local to, count = Sisters.String(need, "to"), Sisters.Number(need, "count")
    if not to or not count or count < 1 then return nil end
    return { to = to, count = math.floor(count), profession = Sisters.String(need, "profession") or "?" }
end

--- { to, profession, skill, now } for a recipe item that should go to the
--- character who can learn it; nil otherwise.
function Sisters:RecipeFor(itemID)
    local butler = Sisters.Butler("ts")
    if not (butler and type(butler.RecipeFor) == "function") then return nil end
    local leaveOut = ns.Verdicts and ns.Verdicts.AltsLeftOut and ns.Verdicts:AltsLeftOut() or nil
    local ok, answer = pcall(butler.RecipeFor, butler, itemID, leaveOut)
    if not ok or type(answer) ~= "table" then return nil end
    local to = Sisters.String(answer, "to")
    if not to then return nil end
    return { to = to, profession = Sisters.String(answer, "profession") or "?",
        skill = math.floor(Sisters.Number(answer, "skill") or 0), now = Sisters.True(answer, "now") }
end

--- { me, to, profession, skill, now } for a recipe item one of the
--- player's characters can learn, now or once their skill is high enough
--- (`me` for the one playing, else `to` names the alt); nil otherwise.
function Sisters:LearnerFor(itemID)
    local butler = Sisters.Butler("ts")
    if not (butler and type(butler.LearnerFor) == "function") then return nil end
    local leaveOut = ns.Verdicts and ns.Verdicts.AltsLeftOut and ns.Verdicts:AltsLeftOut() or nil
    local ok, answer = pcall(butler.LearnerFor, butler, itemID, leaveOut)
    if not ok or type(answer) ~= "table" then return nil end
    local me, to = Sisters.True(answer, "me"), Sisters.String(answer, "to")
    if not me and not to then return nil end
    return { me = me, to = to, profession = Sisters.String(answer, "profession") or "?",
        skill = math.floor(Sisters.Number(answer, "skill") or 0), now = Sisters.True(answer, "now") }
end

--- Queue at least `crafts` of a recipe in Tradeskills.
-- @return true, or false
function Sisters:QueueCraft(recipeID, crafts)
    local butler = Sisters.Butler("ts")
    if not (butler and type(butler.QueueCraft) == "function") then return false end
    local ok, done = pcall(butler.QueueCraft, butler, recipeID, crafts)
    return ok and done == true
end

--- Ask Tradeskills to forget one character's saved bags, bank, mail and
--- gold (its Characters tab's Clear Items).
-- @return true and the full name, or false and why
function Sisters:ClearHoldings(name)
    local butler = Sisters.Butler("ts")
    if not (butler and type(butler.ClearHoldings) == "function") then return false, "missing" end
    local ok, done, full = pcall(butler.ClearHoldings, butler, name)
    if not ok then return false, "error" end
    if done == true then return true, type(full) == "string" and full or name end
    return false, type(full) == "string" and full or "error"
end

--- Can Tradeskills clear a job at its source (the job menu's clear row,
--- 2026-12-03)? An older Tradeskills without the calls hides the row.
function Sisters:CanClearJobs()
    local butler = Sisters.Butler("ts")
    return butler ~= nil and type(butler.Unqueue) == "function" and type(butler.ForgetOwed) == "function"
        and type(butler.ForgetInFlight) == "function" and type(butler.ClearQueueFor) == "function"
end

-- One of the four, inside a pcall: true and a name, or false and why.
local function ClearCall(method, ...)
    local butler = Sisters.Butler("ts")
    if not (butler and type(butler[method]) == "function") then return false, "missing" end
    local ok, done, name = pcall(butler[method], butler, ...)
    if not ok then return false, "error" end
    if done == true then return true, type(name) == "string" and name or "?" end
    return false, type(name) == "string" and name or "error"
end

--- Take Off Queue: one character's craft off Tradeskills' queue.
function Sisters:Unqueue(recipeID, crafter) return ClearCall("Unqueue", recipeID, crafter) end
--- Forget This Mail: crafts one character still owes another.
function Sisters:ForgetOwed(fromKey, toKey, items) return ClearCall("ForgetOwed", fromKey, toKey, items) end
--- Forget This Mail: mail noted as on its way to a character.
function Sisters:ForgetInFlight(toKey, items) return ClearCall("ForgetInFlight", toKey, items) end
--- Clear Their Queue: every craft for a character and what it owes.
function Sisters:ClearQueueFor(who) return ClearCall("ClearQueueFor", who) end

--------------------------------------------------------------------------------
-- Reading answers safely: a field of the wrong type counts as not given.
--------------------------------------------------------------------------------

function Sisters.Number(answer, field)
    local value = answer and answer[field]
    if type(value) == "number" and value == value then return value end
    return nil
end

function Sisters.String(answer, field)
    local value = answer and answer[field]
    if type(value) == "string" and value ~= "" then return value end
    return nil
end

function Sisters.True(answer, field)
    return answer ~= nil and answer[field] == true
end
