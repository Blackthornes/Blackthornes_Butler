-- Butler Beside Item Name (a player asked on Discord, the owner said build
-- it 2026-12-04, from a mockup): Butler's answer on the right of the
-- tooltip's first line, in the color of its bag mark, so it is seen at once.
--
-- What must hold:
--   1. Off until the player turns it on: the name line is left alone.
--   2. On, a carried item gets its answer beside the name, in its mark's
--      color, and the "Butler Says:" line stays in the block.
--   3. Not held back for Shift: the word shows while the block line waits.
--   4. Nothing when Butler's tooltip line is off, or the item isn't carried.
--   5. A right side something else already wrote is never written over.
--   6. The word goes when the tooltip clears, and only our own word.
--   7. The Settings switch turns it on and off.

local env = dofile(lfs_cwd .. "/tools/testenv.lua")
local suite = env.NewSuite("verdicttop")

local ns = env.Load()
env.FakeBags({
    { bag = 0, slot = 1, id = 701, name = "Broken Fang", quality = 0, price = 125 },
})

local postCalls = {}
_G.Enum = { TooltipDataType = { Item = 0 } }
_G.TooltipDataProcessor = {
    AddTooltipPostCall = function(kind, fn) postCalls[#postCalls + 1] = { kind = kind, fn = fn } end,
}
local function Double(self, left, right) self._lines[#self._lines + 1] = left .. " | " .. right end
GameTooltip.AddDoubleLine = Double
GameTooltip.GetName = function() return "GameTooltip" end
_G.GameTooltipTextRight1 = env.Stub({})
local right1 = _G.GameTooltipTextRight1

env.Enable(ns)
ns.db.vendorPrice = false
local VerdictTip = ns.VerdictTip

local button = env.Stub({ GetBagID = function() return 0 end, GetID = function() return 1 end })
local function Hover(itemID)
    GameTooltip._lines = {}
    GameTooltip.GetOwner = function() return button end
    for _, call in ipairs(postCalls) do call.fn(GameTooltip, { id = itemID }) end
    return GameTooltip._lines
end
local function Clear()
    local fn = GameTooltip:GetScript("OnTooltipCleared")
    if fn then fn(GameTooltip) end
end

-- 1.
Hover(701)
suite.check("off at first: the name line is left alone", right1:GetText() == "" and not right1:IsShown(),
    right1:GetText())
Clear()

-- 7, then 2.
ns.HandleSlash("settings")
local switch = env.SettingsControl(ns, "all", "tooltips", "Butler Beside Item Name:")
suite.check("Settings has the switch, off", switch ~= nil and not switch:GetChecked())
switch:GetScript("OnClick")(switch)
suite.check("the switch turns it on", ns.db.verdictTop == true)

local lines = Hover(701)
suite.check("the answer sits beside the name", right1:GetText() == "Sell" and right1:IsShown(), right1:GetText())
local want = ns.Marks.KINDS.sell[2]
local got = right1._color or {}
suite.check("in the color of its bag mark", got[1] == want[1] and got[2] == want[2] and got[3] == want[3])
local says = false
for _, line in ipairs(lines) do if line:find("^Butler Says: | Sell") then says = true end end
suite.check("the Butler Says line stays", says, table.concat(lines, " / "))

-- 6.
Clear()
suite.check("the word goes when the tooltip clears", right1:GetText() == "" and not right1:IsShown())
right1:SetText("Unique")
right1:Show()
Clear()
suite.check("someone else's word is not wiped", right1:GetText() == "Unique")

-- 5.
Hover(701)
suite.check("someone else's word is not written over", right1:GetText() == "Unique", right1:GetText())
right1:SetText("")
right1:Hide()

-- 3. On Shift with Shift up, the block line waits; the word does not.
local savedShift = _G.IsShiftKeyDown
_G.IsShiftKeyDown = function() return false end
ns.db.tooltipShift = { [VerdictTip.SHIFT_KEY] = true }
lines = Hover(701)
local hasLine = false
for _, line in ipairs(lines) do if line:find("^Butler Says") then hasLine = true end end
suite.check("Shift up: the block line waits", not hasLine)
suite.check("but the word still shows", right1:GetText() == "Sell", right1:GetText())
ns.db.tooltipShift = {}
_G.IsShiftKeyDown = savedShift
Clear()

-- 4.
Hover(999)
suite.check("an item not carried gets no word", right1:GetText() == "", right1:GetText())
VerdictTip:SetEnabled(false)
Hover(701)
suite.check("no word while Butler's line is off", right1:GetText() == "", right1:GetText())
VerdictTip:SetEnabled(true)

-- 7.
switch:GetScript("OnClick")(switch)
Hover(701)
suite.check("the switch turns it off", ns.db.verdictTop == false and right1:GetText() == "", right1:GetText())

suite.done()
