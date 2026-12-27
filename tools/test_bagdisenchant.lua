-- The Disenchant button on Butler Bags (the owner picked it, 2026-12-20).
--
-- What must hold:
--   1. It sits on the Disenchant group's heading, left of the price, placed
--      against the heading: the game refuses a secure button placed against
--      a label, and the error stopped the bags drawing (testenv.lua refuses
--      it too). Only
--      on the Bags tab, only when Group By is What To Do, and only while
--      something is under Disenchant.
--   2. It is the same secure button as Butler's main window: aimed at the
--      next item still under Disenchant just before the click, bought
--      items first, and nothing stays aimed after.
--   3. Never in a fight: just before one it is hidden, its aim emptied and
--      handed back to UIParent; after, it is back on its heading.

local env = dofile(lfs_cwd .. "/tools/testenv.lua")
local suite = env.NewSuite("bagdisenchant")

local ns = env.Load()
-- Which game template each named frame was made from.
local templates = {}
local realCreate = _G.CreateFrame
_G.CreateFrame = function(kind, name, parent, template, ...)
    local frame = realCreate(kind, name, parent, template, ...)
    if name then templates[name] = template end
    return frame
end
env.FakeBags({
    { bag = 0, slot = 1, id = 502, name = "Ridge Cleaver", quality = 2, price = 400 },
    { bag = 0, slot = 2, id = 501, name = "Dire Wand", quality = 2, price = 300, count = 1 },
    { bag = 0, slot = 3, id = 503, name = "Linen Cloth", quality = 1, price = 13, count = 20 },
})


local marked = { [501] = 1 }
_G.BlackthornesTS = { Butler = {
    Advise = function(_, id)
        if id == 501 then
            return { auction = 50000, disenchant = 11000, canDisenchant = true, bought = marked[501] }
        end
        if id == 502 then return { auction = 100, disenchant = 8500, canDisenchant = true } end
        if id == 503 then return { auction = 40 } end
    end,
} }
_G.IsPlayerSpell = function(spell) return spell == 13262 end

env.Enable(ns)

local EndFrame = env.HoldTimers()

local BagWindow, BagView, Disenchanting = ns.BagWindow, ns.BagView, ns.Disenchanting

BagView:SetGroupBy("todo")
ns.Bags:Scan(); EndFrame()
BagWindow:Show(); EndFrame()
BagWindow:Draw()

local function DisenchantHeading()
    for _, section in ipairs(BagView:Sections()) do
        if section.verdict == "disenchant" then return section end
    end
end
-- 1. On the Disenchant heading.
suite.check("something is under Disenchant", DisenchantHeading() ~= nil)
local button = Disenchanting.bagButton
suite.check("the Disenchant button is made", button ~= nil)
suite.check("it shows on the Bags tab in What To Do", button and button:IsShown())
suite.check("it says Disenchant", button and button.label:GetText() == "Disenchant",
    button and button.label:GetText())
suite.check("it is a secure button", button
    and rawget(_G, "BlackthornesButlerBagDisenchant") == button
    and templates.BlackthornesButlerBagDisenchant == "SecureActionButtonTemplate")
suite.check("a different one from the main window's", button ~= Disenchanting.button)
suite.check("inside the bag window", button and button:GetParent() == BagWindow.content)
local point = button and button._point or {}
local heading = BagWindow.disenchantHeading
suite.check("on the Disenchant heading", heading and heading.section.verdict == "disenchant")
-- How far left of the heading's right end the price reaches, and then 8.
local function LeftOfPrice(to, on)
    local at = to._point or {}
    return at[1] == "RIGHT" and at[2] == on and at[3] == "RIGHT"
        and at[4] == -(6 + on.rightLabel:GetStringWidth() + 8), tostring(at[4])
end
suite.check("the heading has a price", heading and heading.rightLabel:GetStringWidth() > 0)
suite.check("left of its price", LeftOfPrice(button, heading))
do
    -- The rest of the draw after it still runs: the foot and the scroll.
    local foot, scroll = BagWindow.UpdateFoot, BagWindow.SizeScroll
    local ran = 0
    BagWindow.UpdateFoot = function(...) ran = ran + 1 return foot(...) end
    BagWindow.SizeScroll = function(...) ran = ran + 1 return scroll(...) end
    BagWindow:Draw()
    BagWindow.UpdateFoot, BagWindow.SizeScroll = foot, scroll
    suite.check("the foot and the scroll bar are drawn after it", ran == 2, ran)
    -- A longer price pushes it further left.
    local before = button._point[4]
    local money = ns.Items.FormatMoney
    ns.Items.FormatMoney = function(...) return "1234" .. money(...) end
    BagWindow:Draw()
    suite.check("a longer price moves it left", button._point[4] < before and LeftOfPrice(button, heading))
    ns.Items.FormatMoney = money
    BagWindow:Draw()
end
suite.check("over the heading", heading and button:GetFrameLevel() == heading:GetFrameLevel() + 2)
suite.check("wide enough for its word", button and button:GetWidth() >= ns.Theme.TextWidth("small", "Disenchant") + 24)

BagWindow:SetTab("bank"); EndFrame()
suite.check("hidden on the Bank tab", not button:IsShown())
BagWindow:SetTab("everyone"); EndFrame()
suite.check("hidden on the Everyone tab", not button:IsShown())
BagWindow:SetTab("bags"); EndFrame()
suite.check("back on the Bags tab", button:IsShown())

for _, groupBy in ipairs({ "type", "grid", "bag" }) do
    BagView:SetGroupBy(groupBy); BagWindow:Draw()
    suite.check("hidden when grouped by " .. groupBy, not button:IsShown())
end
BagView:SetGroupBy("todo"); BagWindow:Draw()
suite.check("back in What To Do", button:IsShown())

-- 2. The same rules as the main window's: aimed just before the click.
suite.check("nothing aimed before a click", button:GetAttribute("target-bag") == nil)
button:GetScript("PreClick")(button)
suite.check("a click casts the spell", button:GetAttribute("type") == "spell"
    and button:GetAttribute("spell") == 13262)
suite.check("on the bought item first", button:GetAttribute("target-bag") == 0
    and button:GetAttribute("target-slot") == 2, button:GetAttribute("target-slot"))
button:GetScript("PostClick")(button)
suite.check("nothing left aimed after", button:GetAttribute("type") == nil
    and button:GetAttribute("target-slot") == nil)
-- A slot that changed under the button is skipped.
env.bags.bags[0][2] = { bag = 0, slot = 2, id = 503, name = "Linen Cloth", quality = 1, price = 13 }
button:GetScript("PreClick")(button)
suite.check("a slot holding something else now is skipped", button:GetAttribute("target-slot") == 1,
    button:GetAttribute("target-slot"))
button:GetScript("PostClick")(button)
env.bags.bags[0][2] = { bag = 0, slot = 2, id = 501, name = "Dire Wand", quality = 2, price = 300 }

-- 3. Never in a fight.
button:GetScript("PreClick")(button)
env.Fire("PLAYER_REGEN_DISABLED")
suite.check("a fight hides it", not button:IsShown())
suite.check("with its aim emptied", button:GetAttribute("target-slot") == nil)
suite.check("handed back to UIParent", button:GetParent() == UIParent)
_G.InCombatLockdown = function() return true end
BagWindow:Draw()
suite.check("a draw in the fight leaves it hidden", not button:IsShown())
_G.InCombatLockdown = function() return false end
env.Fire("PLAYER_REGEN_ENABLED"); EndFrame()
suite.check("back on its heading after", button:IsShown() and button:GetParent() == BagWindow.content)

-- Asked for in a fight with none up before it: there once the fight ends.
BagWindow:Hide(); EndFrame()
button:Hide()
env.Fire("PLAYER_REGEN_DISABLED")
_G.InCombatLockdown = function() return true end
BagWindow:Show()
BagWindow:Draw()
suite.check("the bags opened in a fight have no button", not button:IsShown())
BagWindow.layoutWaiting = nil
_G.InCombatLockdown = function() return false end
env.Fire("PLAYER_REGEN_ENABLED"); EndFrame()
suite.check("it comes once the fight ends", button:IsShown() and button:GetParent() == BagWindow.content)

-- The button guards the window out of a fight. That alone never makes the
-- secure cover over the close gem, which would guard it in one too.
do
    local frame = BagWindow.frame
    local square = BagWindow.AnySquare()
    frame.IsProtected = function() return true end
    square.IsProtected = function() return false end
    BagWindow.closeCover = nil
    BagWindow:SecureClose()
    suite.check("the button alone makes no cover", BagWindow.closeCover == nil)
    square.IsProtected = function() return true end
    BagWindow:SecureClose()
    suite.check("guarded squares do", BagWindow.closeCover ~= nil)
    BagWindow.closeCover, frame.IsProtected, square.IsProtected = nil, nil, nil
end

-- Nothing under Disenchant: no button.
marked[501] = nil
_G.BlackthornesTS.Butler.Advise = function(_, id)
    if id == 501 or id == 502 then return { auction = 50000, disenchant = 10, canDisenchant = true } end
    if id == 503 then return { auction = 40 } end
end
ns.Bags:Scan(); EndFrame()
ns.Verdicts:Changed(true); EndFrame()
BagWindow:Draw()
suite.check("nothing under Disenchant, no button", DisenchantHeading() == nil and not button:IsShown())

-- Suites share one Lua state: take the game's calls away again.
_G.ContainerFrameCombinedBags, _G.BlackthornesTS, _G.IsPlayerSpell, _G.InCombatLockdown = nil, nil, nil, nil
_G.CreateFrame = realCreate

suite.done()
