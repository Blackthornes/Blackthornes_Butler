-- A lock for items the player marked Keep (Discord, 2026-12-04: a
-- player's Fish Bowl, which Butler keeps, wore no mark on the bags; the
-- owner picked "only items you marked Keep", not every item Butler keeps).
--
-- What must hold:
--   1. An item on the Always keep list wears the lock, in Butler's Bags
--      and on the game's bags.
--   2. An item kept with Keep on This Character wears it too.
--   3. An item Butler keeps on its own (vendors won't buy it) wears none.
--   4. Every other mark wins the spot over the lock.
--   5. The lock is the game's own lock, tinted gold.

local env = dofile(lfs_cwd .. "/tools/testenv.lua")
local suite = env.NewSuite("keepmark")

local ns = env.Load()
env.FakeBags({
    { bag = 0, slot = 1, id = 801, name = "Sample Fish Bowl", quality = 1, price = 25 },
    { bag = 0, slot = 2, id = 802, name = "Sample Keepsake", quality = 1, price = 40 },
    { bag = 0, slot = 3, id = 803, name = "Sample Plain Rock", quality = 1, price = 0, noValue = true },
})
env.Enable(ns)
ns.UI:Show()

local Verdicts = ns.Verdicts
local function Kind(slot) return ns.BagMarks.KindFor(0, slot) end

-- 1.
Verdicts:SetChoice(801, "keep")
Verdicts:Changed(true)
local marks = ns.BagView:Marks(ns.Bags.slots["0:1"])
suite.check("Always keep: its marks say keep", marks and marks.keep == true)
suite.check("Always keep: the game's bag square wears the lock", Kind(1) == "keep", Kind(1))

-- 2.
_G.UnitGUID = function(unit) if unit == "player" then return "Player-1-00000001" end end
ns.KeepHere:Set(802, 1)
Verdicts:Changed(true)
suite.check("Keep on This Character: wears the lock", Kind(2) == "keep", Kind(2))

-- 3.
local rock = ns.BagView:Marks(ns.Bags.slots["0:3"])
suite.check("kept by Butler alone: no lock", rock == nil or not rock.keep, rock and tostring(rock.verdict))

-- 4.
local order = ns.BagWindow.MARK_ORDER
suite.check("the lock comes last", order[#order] == "keep", order[#order])

-- 5.
local texture = env.Stub()
local tinted
texture.SetTexture = function(t, path) t._path = path end
texture.SetVertexColor = function(_, r, g, b) tinted = { r, g, b } end
ns.BagWindow.ShowMark(texture, "keep")
suite.check("drawn as Butler's own padlock", texture._path == ns.Marks.TEXTURE, texture._path)
local r, g, b = ns.Theme.Unpack("accentHi")
suite.check("tinted gold", tinted and tinted[1] == r and tinted[2] == g and tinted[3] == b)
ns.BagWindow.ShowMark(texture, "vendor")
r, g, b = ns.Marks.Color("vendor")
suite.check("the next mark is back to its own colour", tinted[1] == r and tinted[2] == g and tinted[3] == b)

Verdicts:SetChoice(801, nil)
ns.KeepHere:Set(802, 0)
suite.done()
