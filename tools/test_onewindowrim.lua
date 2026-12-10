-- The Butler window's own rim comes back after the one window (found in
-- the Pets bug pass, 2026-12-10).
--
-- Inside the one window the Butler window is laid in bare: the rim bands
-- drawn on its own frame (the BORDER layer) are hidden and kept, to show
-- again when Butler leaves. Laid in a second time (opened on its own first,
-- then in the one window, which lays it in as it enters and again as it
-- shows), it found them hidden already and kept nothing, so they never came
-- back: with One Window turned off, the Butler window had no rim until
-- /reload.
--
-- What must hold:
--   1. Inside the one window the Butler window's rim is hidden.
--   2. Opened on its own first, then in the one window, then One Window
--      turned off: its whole rim is back.
--   3. The same after the one window is opened and left a second time.

local env = dofile(lfs_cwd .. "/tools/testenv.lua")
local suite = env.NewSuite("onewindowrim")

_G.BlackthornesWindow = nil
local ns = env.Load()
env.KeepRegions()
local UI, SW, Tabs = ns.UI, ns.SharedWindow, ns.ButlerTabs

ns.MinimapButton.button = env.Stub()
ns.MinimapButton:JoinShared()
local hub = _G.BlackthornesWindow

-- How many rim bands a window's frame has, and how many show.
local function Rim(frame)
    local count, shown = 0, 0
    for _, region in ipairs({ frame:GetRegions() }) do
        if region:GetDrawLayer() == "BORDER" then
            count = count + 1
            if region:IsShown() then shown = shown + 1 end
        end
    end
    return count, shown
end

local function Leave()
    SW.SetOn(false)
    local onHide = hub.frame:GetScript("OnHide")
    if onHide then onHide(hub.frame) end
end

-- Opened on its own first.
ns.db.oneWindow = false
UI:Show("bags")
UI:Hide()
local count, shown = Rim(UI.frame)
suite.check("the Butler window has its rim bands", count > 0 and shown == count, shown .. " of " .. count)

-- 1.
SW.SetOn(true)
UI:Show("bags")
suite.check("in the one window", Tabs:Hosted() and UI.frame:IsShown())
count, shown = Rim(UI.frame)
suite.check("its rim hidden there", shown == 0, shown)

-- 2.
Leave()
suite.check("Butler left the one window", not Tabs:Hosted())
UI:Show("bags")
count, shown = Rim(UI.frame)
suite.check("its whole rim is back", count > 0 and shown == count, shown .. " of " .. count)
UI:Hide()

-- 3.
SW.SetOn(true)
UI:Show("bags")
suite.check("back in the one window", Tabs:Hosted() and select(2, Rim(UI.frame)) == 0)
Leave()
UI:Show("bags")
count, shown = Rim(UI.frame)
suite.check("its rim is back the second time too", count > 0 and shown == count, shown .. " of " .. count)

_G.BlackthornesWindow = nil
suite.done()
