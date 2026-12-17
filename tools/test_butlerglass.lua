-- Butler's own parts of the glass look as the default (UI/ButlerGlass.lua,
-- UI/ButlerTabs.lua, 2026-12-17). The shared parts (the card, Window Style,
-- the gold rim) are tested in test_glassdefault.lua and test_glasslook.lua.
--
-- What must hold:
--   1. In glass the Butler window names itself beside the emblem and its
--      tabs run along its top row, Settings last, clear of the name, the
--      Bags button and the gems. The window grows by the top row.
--   2. The tabs fit that row in all six languages.
--   3. Money shows coin pictures with the coins of nothing left out; none
--      at all is "0" with a copper coin; a chat line gets letters back.
--   4. Headings are Title Case one size up, with a chevron where they fold.
--   5. A slot's edge is four 1 px lines inside the square, in its rarity
--      color for green and up.
--   6. The size grip sits inside the corner, and the foot keeps clear of it.
--   7. The Bags window's height counts its top row.
--   8. Gold Goals rows are 4 taller in glass.
--   9. The step line reads "Step 2 of 4, about 6 minutes".
--  10. Docked in the one window the tabs sit at the band's left.
--  11. Without Blackthornes UI nothing of this shows.

local env = dofile(lfs_cwd .. "/tools/testenv.lua")
local suite = env.NewSuite("butlerglass")
local check = suite.check

local NAMES = { "C_AddOns", "IsAddOnLoaded", "GetAddOnEnableState", "UnitName", "CreateColor", "BlackthornesWindow" }
local saved = {}
for _, name in ipairs(NAMES) do saved[name] = rawget(_G, name) end

local function Load(bui, locale)
    _G.UnitName = function() return "Tester" end
    _G.CreateColor = function(r, g, b, a) return { r = r, g = g, b = b, a = a } end
    _G.IsAddOnLoaded = nil
    _G.GetAddOnEnableState = nil
    _G.BlackthornesWindow = nil
    _G.C_AddOns = {
        IsAddOnLoaded = function(name) return bui and name == "Blackthornes_UI" end,
        GetAddOnEnableState = function(name) return bui and name == "Blackthornes_UI" and 2 or 0 end,
        IsAddOnLoadable = function(name) return bui and name == "Blackthornes_UI" end,
    }
    local ns = env.Load(locale)
    ns.db.oneWindow = false
    if bui then
        ns.db.windowStyle = "glass"
        ns.GlassLook.Reset()
    end
    return ns
end

local function Anchor(region, point)
    local anchors = rawget(region, "_anchors")
    return anchors and anchors[point]
end

local ok, err = pcall(function()
    -- 1. The Butler window's top row.
    local ns = Load(true)
    local UI, Tabs, Glass = ns.UI, ns.ButlerTabs, ns.GlassLook
    check("glass is on", Glass.On() == true)
    check("the top row has room", Tabs.Band() == Tabs.TOP_BAND and Tabs.TOP_BAND > 0)
    local opts = Tabs.DressOptions({}, "Butler")
    check("the name sits beside the emblem", opts.nameBeside == true and opts.title == "Butler")
    UI:Show("bags")
    local strip = rawget(UI, "tabStrip")
    check("the tabs are on top", strip ~= nil and rawget(strip, "onTop") == true)
    local spot = strip and Anchor(strip, "TOPLEFT")
    check("past the name", spot and spot[2] == UI.frame and spot[4] == Tabs.Clear()
        and spot[4] > Glass.EMBLEM_X + Glass.EMBLEM, spot and spot[4])
    check("in the top row", spot and spot[5] == Tabs.TOP_Y, spot and spot[5])
    local tabs = Tabs.Tabs()
    check("Settings is last", tabs[#tabs] and tabs[#tabs].key == "settings", tabs[#tabs] and tabs[#tabs].key)
    local width = UI.frame:GetWidth()
    local room = Tabs.TopRoom(UI)
    check("the tabs end before the Bags button and the gems",
        Tabs.Clear() + room + UI:TopRightRoom() + Glass.GemRoom(UI.frame) <= width, room)
    local w, h = Tabs:Size()
    ns.GlassLook.Reset()
    UI:Hide()

    -- 10. Docked in the one window.
    ns.MinimapButton.button = env.Stub()
    ns.MinimapButton:JoinShared()
    ns.SharedWindow.SetOn(true)
    UI:Show("bags")
    spot = Anchor(rawget(UI, "tabStrip"), "TOPLEFT")
    check("docked, the tabs sit at the band's left", spot and spot[4] == Tabs.DOCKED_X and spot[5] == Tabs.TOP_Y,
        spot and spot[4])
    UI:Hide()
    ns.SharedWindow.SetOn(false)

    -- 3. Money.
    local Items = ns.Items
    local text = Items.FormatMoney(900000)
    check("money shows coin pictures", type(text) == "string" and text:find("coin_gold", 1, true) ~= nil, text)
    check("the coins of nothing are left out", not text:find("coin_silver", 1, true)
        and not text:find("coin_copper", 1, true), text)
    local zero = Items.FormatMoney(0)
    check("nothing is 0 with a copper coin", zero:find("0", 1, true) and zero:find("coin_copper", 1, true), zero)
    local chat = Items.CoinWords(Items.FormatMoney(59300))
    check("a chat line gets letters back", not chat:find("|T", 1, true) and chat:find(ns.Items.FormatMoney and "93", 1, true), chat)

    -- 4. Headings.
    local G = ns.ButlerGlass
    check("headings keep their Title Case words", G.HeadWords("Trade Goods") == "Trade Goods", G.HeadWords("Trade Goods"))
    local label = env.Stub()
    local size
    label.GetFont = function() return "font", 12, "" end
    label.SetFont = function(_, _, s) size = s end
    G.HeadingSize(label)
    check("one size up", size == 13, size)
    local fold = env.Stub()
    check("a chevron where it folds", G.Chevron(fold, true, UIParent) ~= false)
    check("Item Type words are Title Case", ns.BagView.TypeWord("trade") ~= nil
        and not tostring(ns.BagView.TypeWord("trade")):find("^%u%u"), ns.BagView.TypeWord("trade"))

    -- 5. Slot edges.
    local button = CreateFrame("Button", nil, UIParent)
    button:SetSize(36, 36)
    G.SlotEdge(button, 3)
    local lines = rawget(button, "glassEdges")
    check("four lines", type(lines) == "table" and #lines == 4, lines and #lines)
    if type(lines) == "table" and lines[1] then
        local got
        lines[1].SetColorTexture = function(_, r, g, b) got = { r, g, b } end
        G.SlotEdge(button, 3)
        local r, g, b = ns.Items.QualityRGB(3)
        check("in the rarity color", got and got[1] == r and got[2] == g and got[3] == b)
        G.SlotEdge(button, 1)
        local br, bg, bb = ns.Theme.Unpack("border")
        check("grey border below green", got and got[1] == br and got[2] == bg and got[3] == bb)
    end

    -- The bank's squares take their rarity edge when painted.
    local bankButton = CreateFrame("Button", nil, UIParent)
    bankButton:SetSize(36, 36)
    G.SlotEdge(bankButton, nil)
    local bankGot
    bankButton.glassEdges[1].SetColorTexture = function(_, r, g, b) bankGot = { r, g, b } end
    pcall(ns.BankWindow.Paint, ns.BankWindow, bankButton, { quality = 3, icon = 1, count = 1 }, nil)
    local qr = ns.Items.QualityRGB(3)
    check("a bank square takes its rarity edge when painted", bankGot and bankGot[1] == qr, bankGot and bankGot[1])

    -- A thin scroll bar.
    local bar = ns.Widgets.CreateScrollbar(CreateFrame("Frame", nil, UIParent), "metal")
    check("the scroll bar is thin", bar.glassThin == true and bar:GetWidth() == G.BAR, bar:GetWidth())

    -- 6. Grip inside and the foot clear of it.
    local grip = CreateFrame("Frame", nil, UIParent)
    local frame = CreateFrame("Frame", nil, UIParent)
    check("the grip moves inside", G.InnerGrip(grip, frame) == true)
    spot = Anchor(grip, "BOTTOMRIGHT")
    check("inside the corner", spot and spot[4] < 0 and spot[5] > 0, spot and spot[4])
    check("the foot keeps clear", G.FootRoom() == G.FOOT_ROOM and G.FOOT_ROOM > 0)

    -- 7. Bags height.
    ns.BagWindow:Show()
    check("the Bags window counts its top row",
        ns.BagWindow:Height() > ns.BagWindow:Height() - (ns.BagWindow.glassTop or 0)
        and math.abs(ns.BagWindow.frame:GetHeight() - ns.BagWindow:Height()) < 0.5, ns.BagWindow:Height())
    ns.BagWindow:Hide()

    -- 8. Gold Goals.
    check("Gold Goals rows are 4 taller", ns.GoldGoalsUI.Glass() == true and ns.GoldGoalsUI.GLASS_EXTRA == 4)

    -- 9. The step line.
    local saveMinutes = ns.Travel.Minutes
    ns.Travel.Minutes = function() return 6 end
    local line = ns.L.Format("%s, %s", ns.L.Format("Step %d of %d", 2, 4), ns.TravelCard.LaterText({}))
    check("Step 2 of 4, about 6 minutes", line == "Step 2 of 4, about 6 minutes", line)
    ns.Travel.Minutes = function() return 1 end
    check("about 1 minute", ns.TravelCard.LaterText({}) == "about 1 minute")
    ns.Travel.Minutes = saveMinutes

    -- 2. Tabs fit in every language.
    for _, locale in ipairs({ "enUS", "deDE", "frFR", "esES", "ruRU", "zhCN" }) do
        local nsl = Load(true, locale)
        nsl.UI:Show("bags")
        local s = rawget(nsl.UI, "tabStrip")
        local need = s and type(s.Need) == "function" and s:Need() or nil
        local fits = s and rawget(s, "onTop") and (need == nil or need <= nsl.ButlerTabs.TopRoom(nsl.UI))
        check(locale .. ": the tabs fit the top row", fits, need)
        nsl.UI:Hide()
    end

    -- 11. Without Blackthornes UI.
    ns = Load(false)
    check("no glass", ns.GlassLook.On() == false and ns.ButlerTabs.Band() == 0)
    check("no name beside", ns.ButlerTabs.DressOptions({}, "Butler").nameBeside == nil)
    ns.UI:Show("bags")
    check("the tabs hang below as always", not rawget(rawget(ns.UI, "tabStrip") or {}, "onTop"))
    ns.UI:Hide()
    check("money as before", not ns.Items.FormatMoney(900000):find("coin_", 1, true))
    check("headings in capitals as before", ns.ButlerGlass.HeadWords("Trade Goods") == "TRADE GOODS")
    check("the grip stays put", ns.ButlerGlass.InnerGrip(env.Stub(), env.Stub()) == false
        and ns.ButlerGlass.FootRoom() == 0)
    check("Gold Goals rows as before", ns.GoldGoalsUI.Glass() == false)
    check("the scroll bar as before", ns.Widgets.CreateScrollbar(CreateFrame("Frame", nil, UIParent), "metal"):GetWidth() == 8)
    local trip = { plan = { steps = { {} } }, index = 2, count = 4, step = {} }
    local okLines, title, sub, where = pcall(ns.TravelCard.Lines, { trip = trip, place = "Here" })
    check("the step line as before", okLines and type(where) == "string" and where:find(" · ", 1, true) ~= nil, where)
end)
check("the suite ran to its end", ok, err)

for _, name in ipairs(NAMES) do _G[name] = saved[name] end
suite.done()
