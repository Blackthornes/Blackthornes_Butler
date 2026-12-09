-- The bank's search hint stays inside its box (a player's report,
-- 2026-12-09: "Search the bank" ran out past the box's edge). The box was
-- sized from the small font while the hint is drawn in the normal one, and
-- the hint had only a LEFT anchor, so a long hint drew on past the box.
--
-- What must hold, in all six languages:
--   1. The hint is held inside the box at both ends, so the game cuts a
--      hint too long for the room rather than letting it run out.
--   2. At the normal text size the whole hint fits right of the magnifier
--      where the window has the room (English, Chinese). In German,
--      French, Spanish and Russian, Group By leaves the box at its least
--      width, so there the hint is cut inside the box.

local env = dofile(lfs_cwd .. "/tools/testenv.lua")
local suite = env.NewSuite("banksearchhint")

local INSET = 26
local FITS = { enUS = true, zhCN = true }

for _, locale in ipairs({ "enUS", "deDE", "frFR", "esES", "ruRU", "zhCN" }) do
    env.sizedFonts = true
    local ns = env.Load(locale)
    env.FakeBags({})
    env.Enable(ns)

    ns.BankWindow:Build()
    local search = ns.BankWindow.search
    local hint = search.hint
    suite.check(locale .. ": the box keeps its hint", type(hint) == "table")

    local anchors = rawget(hint, "_anchors") or {}
    local left, right = anchors.LEFT, anchors.RIGHT
    suite.check(locale .. ": the hint is held at the left", left and left[2] == INSET)
    suite.check(locale .. ": the hint is held at the right, inside the box",
        right and right[2] < 0, right and right[2])

    local room = (tonumber(search:GetWidth()) or 0) - INSET + (right and right[2] or 0)
    local wants = hint:GetStringWidth()
    if FITS[locale] then
        suite.check(locale .. ": the whole hint fits", wants <= room,
            ("%q wants %s, room %s"):format(hint:GetText(), wants, room))
    end
end
env.sizedFonts = nil

suite.done()
