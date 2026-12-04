-- Clear a job at its source (a player's report, the owner said build it
-- 2026-12-03). A player right-clicked a Butler job, picked Clear Items,
-- and the job stayed: Clear Items forgets saved bags, never the queue.
--
-- What must hold:
--   1. A craft's menu leads with Take Off Queue; it asks Tradeskills to
--      take that crafter's craft off (Unqueue).
--   2. A mail of materials leads with Take Off Queue for the crafts it
--      feeds; a mail of finished crafts with Forget This Mail (ForgetOwed);
--      a mailbox visit with Forget This Mail (ForgetInFlight).
--   3. Another character's line leads with Clear Their Queue
--      (ClearQueueFor), above Ignore Until Next Login and Clear Items.
--   4. The first click arms a red Confirm; the second acts, says so in
--      chat and closes the menu.
--   5. No row for a cooldown, or with a Tradeskills too old to clear.
--   6. In a fight it waits, then clears once the fight ends.

local env = dofile(lfs_cwd .. "/tools/testenv.lua")
local suite = env.NewSuite("jobclear")

local ns = env.Load()
env.FakeBags({})
_G.C_Item.GetItemNameByID = function(id)
    return ({ [2318] = "Light Leather", [2319] = "Medium Leather", [4238] = "Linen Bag" })[id]
end
local Jobs, UI = ns.Jobs, ns.UI

local jobs
local calls = {}
local function Note(name, ...) calls[#calls + 1] = { name, ... } end
local ts = {
    Advise = function() return nil end,
    Holdings = function() return {} end,
    Mailbox = function() end,
    Jobs = function() return jobs end,
    ClearHoldings = function(_, name) return true, name end,
    Unqueue = function(_, recipeID, crafter) Note("Unqueue", recipeID, crafter) return true, "Linen Bag" end,
    ForgetOwed = function(_, from, to, items) Note("ForgetOwed", from, to, items) return true, "Ana Blackthorne" end,
    ForgetInFlight = function(_, to, items) Note("ForgetInFlight", to, items) return true, "Ana Blackthorne" end,
    ClearQueueFor = function(_, who) Note("ClearQueueFor", who) return true, "Blackthornes Wither" end,
}
_G.BlackthornesTS = { Butler = ts }
env.Enable(ns)

local ANA = { name = "Ana Blackthorne", key = "Player-1", isCurrent = true, steps = {
    { kind = "pickup", toKey = "Player-1", inFlight = true, items = { { itemID = 2319, count = 5 } } },
    { kind = "craft", recipeID = 11, itemID = 4238, name = "Linen Bag", count = 1, forNames = {},
      crafter = "Player-1", ready = true, missing = {} },
    { kind = "mail", to = "Blackthornes Wither", items = { { itemID = 2318, count = 30 } } },
    { kind = "mail", to = "Cy Waiting", crafts = true, fromKey = "Player-1", toKey = "Player-3",
      items = { { itemID = 4238, count = 1 } } },
    { kind = "cooldown", name = "Transmute", craft = "Transmute: Arcanite", recipeID = 99 },
} }
local WITHER = { name = "Blackthornes Wither", key = "Player-2", canClear = true, steps = {
    { kind = "craft", recipeID = 10, itemID = 2319, name = "Medium Leather", count = 20,
      forNames = { "Ana Blackthorne" }, crafter = "Player-2", ready = false,
      missing = { { itemID = 2318, count = 30, from = "Ana Blackthorne" } } },
} }

local function Rows()
    jobs = { ANA, WITHER }
    Jobs:Changed()
    return Jobs:Lines()
end

local function RowFor(rows, test)
    for _, row in ipairs(rows) do if test(row) then return row end end
end

-- The armed row lets go after a while; held here so a click stays armed.
_G.C_Timer.After = function() end
UI:Show("bags")
local rows = Rows()
local clear = nil

-- 1. A craft.
local craftRow = RowFor(rows, function(r) return r.type == "job" and r.step.kind == "craft" end)
UI:Clicked(craftRow, "RightButton")
clear = UI.menu.clearSource
suite.check("a craft's menu has the clear row", clear and clear:IsShown())
suite.check("it says Take Off Queue", clear.label:GetText() == "Take Off Queue", clear.label:GetText())
suite.check("first on the menu, Ignore Until Next Login under it",
    select(2, UI.menu.ignoreJobs:GetPoint(1)) == clear)
calls = {}
clear:GetScript("OnClick")(clear)
suite.check("the first click only arms it", #calls == 0 and clear.label:GetText() == "Confirm"
    and UI.menu:IsShown())
clear:GetScript("OnClick")(clear)
suite.check("the second click asks Tradeskills", calls[1] and calls[1][1] == "Unqueue"
    and calls[1][2] == 11 and calls[1][3] == "Player-1")
suite.check("and says so in chat", env.ChatText():find("Took Linen Bag off the queue.", 1, true) ~= nil)
suite.check("the menu goes", not UI.menu:IsShown())

-- 2. Mail.
rows = Rows()
local feedRow = RowFor(rows, function(r) return r.type == "job" and r.step.kind == "mail" and not r.step.crafts end)
UI:Clicked(feedRow, "RightButton")
suite.check("a mail of materials offers Take Off Queue", clear:IsShown()
    and clear.label:GetText() == "Take Off Queue")
calls = {}
clear:GetScript("OnClick")(clear)
clear:GetScript("OnClick")(clear)
suite.check("it takes off the craft the mail is for", calls[1] and calls[1][1] == "Unqueue"
    and calls[1][2] == 10 and calls[1][3] == "Player-2")

rows = Rows()
local owedRow = RowFor(rows, function(r) return r.type == "job" and r.step.kind == "mail" and r.step.crafts end)
UI:Clicked(owedRow, "RightButton")
suite.check("a mail of finished crafts offers Forget This Mail", clear:IsShown()
    and clear.label:GetText() == "Forget This Mail")
calls = {}
clear:GetScript("OnClick")(clear)
clear:GetScript("OnClick")(clear)
suite.check("it forgets what is owed", calls[1] and calls[1][1] == "ForgetOwed"
    and calls[1][2] == "Player-1" and calls[1][3] == "Player-3" and calls[1][4][1].itemID == 4238)
suite.check("and says so", env.ChatText():find("Forgot the mail to Ana Blackthorne.", 1, true) ~= nil)

rows = Rows()
local pickupRow = RowFor(rows, function(r) return r.type == "job" and r.step.kind == "pickup" end)
UI:Clicked(pickupRow, "RightButton")
suite.check("a mailbox visit offers Forget This Mail", clear:IsShown()
    and clear.label:GetText() == "Forget This Mail")
calls = {}
clear:GetScript("OnClick")(clear)
clear:GetScript("OnClick")(clear)
suite.check("it forgets the mail on its way", calls[1] and calls[1][1] == "ForgetInFlight"
    and calls[1][2] == "Player-1")

-- 5. A cooldown has nothing to clear.
rows = Rows()
local coolRow = RowFor(rows, function(r) return r.type == "job" and r.step.kind == "cooldown" end)
UI:Clicked(coolRow, "RightButton")
suite.check("no clear row for a cooldown", not clear:IsShown())
suite.check("Ignore Until Next Login leads then", select(2, UI.menu.ignoreJobs:GetPoint(1)) ~= clear)
UI:HideMenu()

-- 3. Another character's line.
rows = Rows()
local witherRow = RowFor(rows, function(r) return r.type == "jobnext" and r.job.name == "Blackthornes Wither" end)
UI:Clicked(witherRow, "RightButton")
suite.check("another character's line offers Clear Their Queue", clear:IsShown()
    and clear.label:GetText() == "Clear Their Queue")
suite.check("Clear Items is still there", UI.menu.clearItems:IsShown())
calls = {}
clear:GetScript("OnClick")(clear)
clear:GetScript("OnClick")(clear)
suite.check("it clears that character's queue by key", calls[1] and calls[1][1] == "ClearQueueFor"
    and calls[1][2] == "Player-2")
suite.check("and says so", env.ChatText():find("Cleared Blackthornes Wither's queue.", 1, true) ~= nil)

-- 6. In a fight it waits.
rows = Rows()
UI:Clicked(RowFor(rows, function(r) return r.type == "job" and r.step.kind == "craft" end), "RightButton")
Jobs.fighting = true
calls = {}
clear:GetScript("OnClick")(clear)
clear:GetScript("OnClick")(clear)
suite.check("in a fight nothing happens yet", #calls == 0)
env.Fire("PLAYER_REGEN_ENABLED")
suite.check("once the fight ends it clears", calls[1] and calls[1][1] == "Unqueue")

-- 7. A row with nothing to clear is not offered (2026-12-04): it closed
-- the menu, said nothing and left the job there.
ANA.steps[1].inFlight = nil
rows = Rows()
UI:Clicked(RowFor(rows, function(r) return r.type == "job" and r.step.kind == "pickup" end), "RightButton")
suite.check("no Forget This Mail for mail already in the mailbox", not clear:IsShown())
suite.check("Ignore Until Next Login leads there", select(2, UI.menu.ignoreJobs:GetPoint(1)) ~= clear)
UI:HideMenu()
ANA.steps[1].inFlight = true
WITHER.canClear = nil
rows = Rows()
UI:Clicked(RowFor(rows, function(r) return r.type == "jobnext" and r.job.name == "Blackthornes Wither" end), "RightButton")
suite.check("no Clear Their Queue for a line with nothing to clear", not clear:IsShown())
suite.check("Clear Items is still offered there", UI.menu.clearItems:IsShown())
UI:HideMenu()
WITHER.canClear = true

-- 5b. An older Tradeskills without the calls.
ts.Unqueue = nil
rows = Rows()
UI:Clicked(RowFor(rows, function(r) return r.type == "job" and r.step.kind == "craft" end), "RightButton")
suite.check("an older Tradeskills shows no clear row", not clear:IsShown())
UI:HideMenu()
_G.BlackthornesTS = nil
rows = Rows()
suite.check("no Tradeskills, no clear action", Jobs.ClearFor({ type = "jobnext", job = WITHER }) == nil)

UI:Hide()
suite.done()
