-- Money in Butler's chat lines (2026-12-21), outside WoW.
--
-- What must hold:
--   1. In the glass look, a chat line keeps the coin pictures, as the other
--      addons' chat lines do ("3" and a gold coin, "20" and a silver coin),
--      never the coloured letters "3g 20s".
--   2. In Gold Frame, chat money is the coloured letters as before.

local env = dofile(lfs_cwd .. "/tools/testenv.lua")
local suite = env.NewSuite("chatcoins")
local check = suite.check

local savedAddOns = rawget(_G, "C_AddOns")
_G.C_AddOns = {
    IsAddOnLoaded = function() return false end,
    GetAddOnEnableState = function() return 0 end,
    IsAddOnLoadable = function() return false end,
}

local function Load(save)
    _G.BlackthornesSharedChoices = nil
    local ns = env.Load()
    _G.BlackthornesButlerDB = save
    ns.LoadSavedVariables()
    ns.GlassLook.Reset()
    return ns
end

local function LastLine()
    return env.chat[#env.chat] or ""
end

-- 1. Glass: the training line keeps its coin pictures.
do
    local ns = Load(nil)
    check("glass is on", ns.GlassLook.On() == true)
    ns.Print(ns.L.Format("you can train %d new spells now, %s in all.", 4, ns.ClassTraining.CostText(32000, 0, 4)))
    local line = LastLine()
    check("the gold coin picture stays", line:find("coin_gold", 1, true) ~= nil, line)
    check("the silver coin picture stays", line:find("coin_silver", 1, true) ~= nil, line)
    check("no coin letters", not line:find("|cffffd700g|r", 1, true), line)
    ns.PrintRaw(ns.Items.FormatMoney(593))
    check("a raw line keeps its coins too", LastLine():find("coin_copper", 1, true) ~= nil, LastLine())
end

-- 2. Gold Frame: coloured letters, as before.
do
    local ns = Load({ windowStyle = "titanforged" })
    check("glass is off", ns.GlassLook.On() == false)
    ns.Print(ns.Items.FormatMoney(32000))
    local line = LastLine()
    check("gold frame money is letters", line:find("|cffffd700g|r", 1, true) ~= nil
        and not line:find("|T", 1, true), line)
end

_G.C_AddOns = savedAddOns
_G.BlackthornesSharedChoices = nil
suite.done()
