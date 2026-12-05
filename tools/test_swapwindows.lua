-- The swap gem on Butler's windows and the one window (UI/SharedWindow.lua
-- AddSwap and Swap, ButlerTabs' tab, show and hide; the owner said build
-- it, 2026-11-19).
--
-- What must hold:
--   1. The Butler window carries a join gem; the one window a split gem.
--   2. Split from the one window on All Characters: the one window closes
--      and Butler opens on its own on All Characters; the One Window
--      switch reads off.
--   3. Join from the Butler window: the one window opens on Butler, still
--      on All Characters, and the switch reads on.

local env = dofile(lfs_cwd .. "/tools/testenv.lua")
local suite = env.NewSuite("swapwindows")

_G.BlackthornesWindow = nil
local ns = env.Load()
local UI, SettingsUI, Tabs, SW = ns.UI, ns.SettingsUI, ns.ButlerTabs, ns.SharedWindow

ns.MinimapButton.button = env.Stub()
ns.MinimapButton:JoinShared()
local hub = _G.BlackthornesWindow

-- The game runs a frame's OnHide as it hides; the fake game does not.
local function HidesLikeTheGame(frame)
    local hide = frame.Hide
    frame.Hide = function(self)
        local was = self:IsShown()
        hide(self)
        local onHide = was and self:GetScript("OnHide")
        if onHide then onHide(self) end
    end
end

local function Gem(frame) return frame and rawget(frame, "blackthornesSwap") end

-- 1.
SW.SetOn(true)
Tabs:Open("all")
HidesLikeTheGame(hub.frame)
HidesLikeTheGame(UI.frame)
local oneGem = Gem(hub.frame)
suite.check("the one window has the split gem", oneGem and rawget(oneGem, "join") == false)
local butlerGem = Gem(UI.frame)
suite.check("the Butler window has the join gem", butlerGem and rawget(butlerGem, "join") == true
    and rawget(butlerGem, "swapKey") == "butler")
suite.check("on All Characters in the one window", Tabs:Hosted() and Tabs:Current() == "all")

-- 2.
oneGem:GetScript("OnClick")(oneGem)
suite.check("split: the choice is off", not SW.On() and ns.db.oneWindow == false)
suite.check("the one window closed", not hub.frame:IsShown())
suite.check("Butler opens on its own", not Tabs:Hosted() and UI.frame:IsShown()
    and UI.frame:GetParent() ~= hub.frame.area)
suite.check("on the same tab", Tabs:Current() == "all")
local oneSwitch = env.SettingsControl(ns, "all", "panels", "All Addons in One Window:")
suite.check("the One Window switch reads off", oneSwitch and oneSwitch:GetChecked() == false)
SettingsUI:Hide()

-- 3.
butlerGem:GetScript("OnClick")(butlerGem)
suite.check("join: the choice is on", SW.On() and ns.db.oneWindow == true)
suite.check("the one window opens on Butler", hub.frame:IsShown() and hub.current == hub.entries.butler)
suite.check("still on All Characters, inside it", Tabs:Hosted() and Tabs:Current() == "all"
    and UI.frame:GetParent() == hub.frame.area)
oneSwitch = env.SettingsControl(ns, "all", "panels", "All Addons in One Window:")
suite.check("the One Window switch reads on", oneSwitch and oneSwitch:GetChecked() == true)
SettingsUI:Hide()

SW.SetOn(false)
_G.BlackthornesWindow = nil
suite.done()
