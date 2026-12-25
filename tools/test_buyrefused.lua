-- Buying and selling when the vendor is slow or says no (2026-12-25).
--
-- What must hold:
--   1. A vendor that refuses the buys: chat never says they were bought.
--   2. Some of them refused: chat counts only what came, and its price.
--   3. A drink drunk while buying was still bought.
--   4. The most of an item the player may own: not "your bags are full".
--   5. The quiet selling test waits out lag before it says "blocked", and
--      learns nothing from a vendor left. A stack the player's own click
--      sold is not Butler's sale.

local env = dofile(lfs_cwd .. "/tools/testenv.lua")
local suite = env.NewSuite("buyrefused")

local ns = env.Load()
local WATER = 159
local fake = env.FakeBags({
    { bag = 0, slot = 1, id = 201, name = "Junk One", quality = 0, price = 10 },
    { bag = 0, slot = 2, id = 202, name = "Junk Two", quality = 0, price = 10 },
    { bag = 0, slot = 3, id = 203, name = "Junk Three", quality = 0, price = 10 },
})
fake.info[WATER] = { id = WATER, name = "Refreshing Spring Water", price = 1, stack = 20 }
fake.money = 10000
_G.C_Item.GetItemCount = function(id)
    local total = 0
    for _, item in pairs(fake.bags[0]) do if item.id == id then total = total + (item.count or 1) end end
    return total
end
_G.GetMerchantNumItems = function() return 1 end
_G.GetMerchantItemLink = function() return ("|cffffffff|Hitem:%d::|h[Refreshing Spring Water]|h|r"):format(WATER) end
_G.C_MerchantFrame = { GetItemInfo = function()
    return { name = "Refreshing Spring Water", texture = 1, price = 5, stackCount = 1, numAvailable = -1,
        isPurchasable = true, isUsable = true, hasExtendedCost = false }
end }

-- A clock and timers that wait, as in the game.
local now, timers = 100, {}
_G.GetTime = function() return now end
_G.C_Timer.After = function(wait, fn) timers[#timers + 1] = { at = now + wait, fn = fn } end
local function Wait(seconds)
    local stop = now + seconds
    while true do
        local first
        for i, timer in ipairs(timers) do
            if timer.at <= stop and (not first or timer.at < timers[first].at) then first = i end
        end
        if not first then break end
        local timer = table.remove(timers, first)
        now = math.max(now, timer.at)
        timer.fn()
    end
    now = stop
end

env.Enable(ns)
Wait(10)
env.Fire("MERCHANT_SHOW")
Wait(2)
local BuyMany, Selling = ns.BuyMany, ns.Selling

-- What the vendor does with each buy: nil refuses it.
local sells, calls = nil, 0
_G.BuyMerchantItem = function(_, count)
    calls = calls + 1
    if sells then sells(count) end
end
local function Give(count)
    fake.money = fake.money - 5 * count
    for slot = 4, 16 do
        if not fake.bags[0][slot] then
            fake.Put({ bag = 0, slot = slot, id = WATER, name = "Refreshing Spring Water", count = count, price = 1,
                stack = 20 })
            return
        end
    end
end
local ended
local function Buy(count)
    for slot = 4, 16 do fake.bags[0][slot] = nil end
    for i = #env.chat, 1, -1 do env.chat[i] = nil end
    calls, ended = 0, nil
    local plan = BuyMany:Plan(1, count)
    BuyMany:Start(plan, function(bought, reason) ended = { bought = bought, reason = reason } end)
    Wait(20)
    return env.Plain(env.ChatText())
end

-- 1.
local said = Buy(100)
suite.check("every buy refused: nothing is said to be bought", not said:find("bought", 1, true), said)
suite.check("and why it stopped is said", said:find("the vendor stopped selling it", 1, true) ~= nil, said)
suite.check("the run ends with none bought", ended and ended.bought == 0 and not BuyMany:Running())
said = Buy(5)
suite.check("one buy refused: the same", not said:find("bought", 1, true)
    and said:find("the vendor stopped selling it", 1, true) ~= nil, said)

-- 2.
sells = function(count) if calls == 1 then Give(count) end end
said = Buy(40)
suite.check("only what came is counted", said:find("bought 20 Refreshing Spring Water for 1s", 1, true) ~= nil, said)

-- A buy that comes a second late still counts.
sells = function(count) C_Timer.After(1, function() Give(count) end) end
said = Buy(20)
suite.check("a slow buy counts once it comes", said:find("bought 20", 1, true) ~= nil
    and not said:find("Stopped early", 1, true), said)

-- 3.
sells = function(count)
    Give(count)
    for _, item in pairs(fake.bags[0]) do if item.id == WATER then item.count = item.count - 1 break end end
end
said = Buy(20)
suite.check("one drunk while buying was still bought", said:find("bought 20", 1, true) ~= nil
    and not said:find("Stopped early", 1, true), said)

-- 4.
_G.ERR_ITEM_MAX_COUNT = "You can't carry any more of those items."
sells = function() C_Timer.After(0.1, function() env.Fire("UI_ERROR_MESSAGE", 1, _G.ERR_ITEM_MAX_COUNT) end) end
said = Buy(100)
suite.check("the most one may own is not full bags", not said:find("bags are full", 1, true), said)
suite.check("it stops there", calls == 1 and ended and ended.reason == "limit", ended and ended.reason)
said = Buy(5)
suite.check("the same when the last buy is the one refused", ended.reason == "limit"
    and not said:find("Stopped early", 1, true), said)
for slot = 4, 16 do fake.bags[0][slot] = nil end

-- 5. A sale takes `lag` seconds to go through; nil: the game refuses it.
local lag
local used = {}
_G.C_Container.UseContainerItem = function(bag, slot)
    used[#used + 1] = slot
    if not lag then return end
    C_Timer.After(lag, function()
        fake.money = fake.money + 10
        fake.bags[bag][slot] = nil
    end)
end
local function Test(after)
    ns.db.sellTest = nil
    used = {}
    for slot, name in ipairs({ "Junk One", "Junk Two", "Junk Three" }) do
        fake.Put({ bag = 0, slot = slot, id = 200 + slot, name = name, quality = 0, price = 10 })
    end
    ns.Bags:Scan()
    Selling:QuietTest(nil)
    if after then after() end
    Wait(10)
    return ns.db.sellTest and ns.db.sellTest.result
end
lag = 0.2
suite.check("a quick sale: selling works", Test() == "works" and #used == 1)
lag = 2.5
suite.check("a slow sale works too", Test() == "works", ns.db.sellTest and ns.db.sellTest.result)
lag = nil
suite.check("a sale that never comes: blocked", Test() == "blocked")
suite.check("the vendor left before the answer: nothing learned", Test(function() env.Fire("MERCHANT_CLOSED") end) == nil)
env.Fire("MERCHANT_SHOW")
Wait(2)
Selling:Create()
local button = Selling.button
suite.check("the player's own click on the stack being tested is not Butler's sale", Test(function()
    local slot = used[1]
    button:GetScript("PreClick")(button)
    suite.check("the click aims at that stack", button:GetAttribute("macrotext") == "/use 0 " .. slot)
    fake.money, fake.bags[0][slot] = fake.money + 10, nil
    button:GetScript("PostClick")(button)
end) == "blocked", ns.db.sellTest and ns.db.sellTest.result)
suite.check("the test after that click tried another stack", #used == 2 and used[1] ~= used[2])
suite.done()
