-- Butler's marks in a bag window that draws its own squares and offers a
-- public corner hook (UI/BagMarks.lua): signed up once, shown only while
-- Marks on Bags is on, and only on this character's own bag squares.

local env = dofile(lfs_cwd .. "/tools/testenv.lua")
local suite = env.NewSuite("bagcorner")

local ns = env.Load()
env.FakeBags({
    { bag = 0, slot = 1, id = 701, name = "Broken Fang", quality = 0, price = 10 },
    { bag = 0, slot = 3, id = 300, name = "Linen Cloth", quality = 1, price = 13 },
})

-- The other window's public hook, as a stand-in.
local signed, refreshes = {}, 0
local host = {
    API = {
        RegisterCornerWidget = function(label, id, onUpdate, onInit, position)
            signed[#signed + 1] = { label = label, id = id, onUpdate = onUpdate,
                onInit = onInit, position = position }
        end,
        RequestItemButtonsRefresh = function() refreshes = refreshes + 1 end,
    },
}
local Marks = ns.BagMarks
_G[Marks.CORNER_HOST] = host

env.Enable(ns)
ns.db.bagWindow = false
env.Fire("PLAYER_ENTERING_WORLD")
env.Fire("PLAYER_ENTERING_WORLD")

suite.check("signed up once", #signed == 1, tostring(#signed))
local corner = signed[1]
suite.check("with its own id and our label", corner.id == Marks.CORNER_ID and corner.label == "Butler Marks")
suite.check("top right, like the game's bags", corner.position.corner == "top_right")

local button = env.Stub()
local frame = corner.onInit(button)
suite.check("our own frame on its square", frame ~= button and frame:GetParent() == button)

local function Details(bag, slot, itemID)
    return { itemID = itemID, itemLocation = { bagID = bag, slotIndex = slot } }
end

-- Off unless ticked.
suite.check("off: no mark", corner.onUpdate(frame, Details(0, 1, 701)) == false)

Marks:SetOn(true)
ns.Bags:Fresh()
suite.check("on: asks the window to redraw", refreshes > 0)
suite.check("junk wears the coin", corner.onUpdate(frame, Details(0, 1, 701)) == true
    and frame.mark:IsShown())
suite.check("cloth to keep wears none", corner.onUpdate(frame, Details(0, 3, 300)) == false)
suite.check("another item in the slot (an alt's bags): none",
    corner.onUpdate(frame, Details(0, 1, 999)) == false)
suite.check("no bag spot (bank or another character): none",
    corner.onUpdate(frame, { itemID = 701 }) == false)

-- A bag change: the bags are read before a mark is given again.
ns.Bags.stale = true
local before = refreshes
local first = corner.onUpdate(frame, Details(0, 1, 701))
suite.check("stale bags: read, then redraw", first == false and refreshes > before and not ns.Bags.stale)
suite.check("and the mark comes back", corner.onUpdate(frame, Details(0, 1, 701)) == true)

-- A hook that throws does no harm.
_G[Marks.CORNER_HOST] = nil
Marks.cornerSigned = false
suite.check("no hook: nothing signed", Marks:SignCorner() == false)
_G[Marks.CORNER_HOST] = { API = { RegisterCornerWidget = function() error("boom") end } }
suite.check("a hook that fails: nothing signed, no error", Marks:SignCorner() == false)

Marks:SetOn(false)
suite.check("unticked: no mark", corner.onUpdate(frame, Details(0, 1, 701)) == false)

suite.done()
