-- Butler on tooltips: the last line on a carried item's tooltip says what
-- Butler would do with it and what one is worth (the owner said yes
-- 2026-10-13: the last line, only while Butler is loaded).
--
-- What must hold:
--   1. The hook goes in only after the loading screen, so it is added after
--      the other lines (Who has it's among them).
--   2. A carried item gets "Butler: VERDICT" and its worth each.
--   3. An item not carried gets nothing; neither does the compare tooltip.
--   4. The hovered bag slot is read even when Butler's own read is stale.
--   5. Settings and /bbutler tooltip turn it off and on.
--   6. A mail says why under the line.

local env = dofile(lfs_cwd .. "/tools/testenv.lua")
local suite = env.NewSuite("verdicttip")

local ns = env.Load()
local fake = env.FakeBags({
    { bag = 0, slot = 1, id = 701, name = "Broken Fang", quality = 0, price = 125 },
})

local postCalls = env.TooltipCalls()
local compare = env.Stub({ _lines = {}, AddLine = function(self, t) self._lines[#self._lines + 1] = t end })

env.Enable(ns)
local VerdictTip = ns.VerdictTip
-- The vendor's lines come after the verdict; test_vendorprices.lua covers them.
ns.db.vendorPrice = false

-- 1. The shared tooltip block (UI/TooltipBlock.lua) puts every line on in
-- its own order, so Butler no longer waits for the loading screen.
suite.check("one hook for the block", VerdictTip.installed == "tooltip block" and #postCalls == 1,
    #postCalls)
env.Fire("PLAYER_ENTERING_WORLD")
suite.check("and only once", #postCalls == 1)

local function Hover(tooltip, itemID, owner)
    tooltip._lines = {}
    tooltip.GetOwner = function() return owner end
    for _, call in ipairs(postCalls) do call.fn(tooltip, { id = itemID }) end
    return tooltip._lines
end

-- 4. Butler's window has never been open, so its own read is empty.
local button = env.Stub({ GetBagID = function() return 0 end, GetID = function() return 1 end })
local lines = Hover(GameTooltip, 701, button)
local last = lines[#lines]
suite.check("the hovered slot gets the line though Butler's read is stale",
    last ~= nil and last:find("^Butler Says: | Sell") ~= nil, tostring(last))

-- 2.
suite.check("with what one is worth", last ~= nil and last:find("each", 1, true) ~= nil, tostring(last))

-- A chat link has no slot: on stale bags it asks for one read (which the
-- tests' timers run at once), and the next hover has it.
Hover(ItemRefTooltip, 701, nil)
lines = Hover(ItemRefTooltip, 701, nil)
suite.check("a link to a carried item gets it too", (lines[#lines] or ""):find("^Butler Says: | Sell") ~= nil,
    tostring(lines[#lines]))

-- 3.
suite.check("an item not carried gets nothing", #Hover(GameTooltip, 999, nil) == 0)
compare._lines = {}
for _, call in ipairs(postCalls) do call.fn(compare, { id = 701 }) end
suite.check("the compare tooltip gets nothing", #compare._lines == 0)

-- A slot that no longer holds the item is not believed.
fake.bags[0][1] = nil
lines = Hover(GameTooltip, 701, button)
suite.check("an emptied slot gets nothing", #lines == 0, table.concat(lines, " / "))
fake.Put({ bag = 0, slot = 1, id = 701, name = "Broken Fang", quality = 0, price = 125 })

-- 6. A mail says why under it, so "Mail to NAME" is never read as "NAME
-- can wear it" (a player read an enchanter's mail as an upgrade).
fake.Put({ bag = 0, slot = 2, id = 702, name = "Heavy Mace", quality = 2, price = 900 })
ns.Verdicts:MarkList("alwaysMail")[702] = "Bob Stone"
ns.Verdicts:Changed(true)
local mailButton = env.Stub({ GetBagID = function() return 0 end, GetID = function() return 2 end })
lines = Hover(GameTooltip, 702, mailButton)
local mailLine, whyLine = lines[#lines - 1] or "", lines[#lines] or ""
suite.check("a mail names who it goes to", mailLine:find("^Butler Says: | Mail to Bob Stone") ~= nil, mailLine)
suite.check("and says why under it", whyLine ~= "" and not whyLine:find("^Butler"), whyLine)
lines = Hover(GameTooltip, 701, button)
suite.check("a sale has no reason line", #lines == 2, #lines)

-- 5.
ns.HandleSlash("tooltip")
suite.check("/bbutler tooltip turns it off", ns.db.verdictTip == false and #Hover(GameTooltip, 701, button) == 0)
ns.HandleSlash("settings")
local box = env.SettingsFind(ns, "all", "tooltips", "Butler")
suite.check("Settings shows it off", not box:GetChecked())
box:GetScript("OnClick")(box)
suite.check("Always turns it on", ns.db.verdictTip == true and #Hover(GameTooltip, 701, button) == 2)

-- A line on Shift, with Shift held, goes at the bottom of the block
-- (2026-11-26); on Always it stays put.
local savedShiftKey = _G.IsShiftKeyDown
_G.IsShiftKeyDown = function() return true end
ns.db.tooltipShift = { [VerdictTip.SHIFT_KEY] = true }
local got = VerdictTip:BlockLines(GameTooltip, { id = 701 })
suite.check("Shift: the verdict is marked for the bottom", got and got[1] and got[1].shift == true)
ns.db.tooltipShift = {}
got = VerdictTip:BlockLines(GameTooltip, { id = 701 })
suite.check("Always: the verdict stays put", got and got[1] and got[1].shift == nil)
_G.IsShiftKeyDown = savedShiftKey

-- Butler's line is teal, name and answer both, so it stands out from the
-- game's yellow and white (2026-12-28). A reason under it stays grey.
local function Is(color, r, g, b)
    return type(color) == "table" and math.abs(color[1] - r) < 0.003
        and math.abs(color[2] - g) < 0.003 and math.abs(color[3] - b) < 0.003
end
got = VerdictTip:BlockLines(GameTooltip, { id = 701 })
suite.check("the name is teal", got and Is(got[1].leftColor, 92 / 255, 225 / 255, 230 / 255))
suite.check("and so is the answer", got and Is(got[1].rightColor, 92 / 255, 225 / 255, 230 / 255))
local realLine = VerdictTip.Line
VerdictTip.Line = function() return "Butler: Mail to Bob Stone", nil, "To disenchant", "Mail to Bob Stone", "mail" end
got = VerdictTip:BlockLines(GameTooltip, { id = 701 })
suite.check("a mail is teal with its reason in grey", got and Is(got[1].rightColor, 92 / 255, 225 / 255, 230 / 255)
    and Is(got[2].leftColor, 0.7, 0.7, 0.7))
VerdictTip.Line = realLine
do
    -- The glass look writes its money in white with coin pictures; on this
    -- line the numbers take the teal and the coins stay.
    local realCoins = ns.Items.GlassCoins
    ns.Items.GlassCoins = ns.GlassLook.Money
    got = VerdictTip:BlockLines(GameTooltip, { id = 701 })
    ns.Items.GlassCoins = realCoins
    suite.check("glass: no white numbers inside the teal", got and got[1][2]:find("|T", 1, true) ~= nil
        and not got[1][2]:find("|c", 1, true) and not got[1][2]:find("|r", 1, true), got and got[1][2])
end
do
    -- What reaches the tooltip itself, through the shared block.
    local real, drawn = GameTooltip.AddDoubleLine, nil
    GameTooltip.AddDoubleLine = function(tip, left, right, ...)
        if left == "Butler Says:" then drawn = { ... } end
        return real(tip, left, right, ...)
    end
    Hover(GameTooltip, 701, button)
    GameTooltip.AddDoubleLine = real
    suite.check("the teal reaches the tooltip", drawn and Is(drawn, 92 / 255, 225 / 255, 230 / 255)
        and Is({ drawn[4], drawn[5], drawn[6] }, 92 / 255, 225 / 255, 230 / 255))
end

suite.check("the probe says how it is hooked", VerdictTip:ProbeText():find("tooltip block", 1, true) ~= nil)

suite.done()
