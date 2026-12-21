-- The name picker on the mail To line: a Pick button right of the game's
-- To box opens Last Mailed and Your Characters, and a click puts the whole
-- name in the box.
--
-- What must hold:
--   1. On unless unticked, and Settings has the box, ticked.
--   2. At a mailbox with Send Mail up, the button shows, placed by screen
--      position on UIParent beside the To box.
--   3. Your Characters lists this realm and side, not the one playing.
--   4. Last Mailed keeps the name of a mail that went, not one that failed,
--      and never shows the one playing.
--   5. A click on a name puts it in the To box and closes the list.
--   6. Hidden in a fight, when Send Mail is not up, away from the mailbox
--      and when unticked.
--   7. Without Tradeskills only Last Mailed shows; with nothing, no button.
--   8. The look it takes every 0.2 s asks Tradeskills for your characters
--      once a visit, not each time (a player's game lagged at the mailbox,
--      2026-11-27); opening the list and a mail that went ask again.
--   9. The button covers the game's "Postage:" words whole and stops short
--      of the cost (the owner's screenshot, 2026-12-03: "stage:" peeked out
--      to the right of the button).
--  10. The button's arrow is the family's down chevron (2026-12-21), its
--      middle where the four bars had it, in gold; without the art, the
--      bars. The button and its words keep their size and spot.

local env = dofile(lfs_cwd .. "/tools/testenv.lua")
local suite = env.NewSuite("mailpicker")

local ns = env.Load()
env.FakeBags({})
_G.GetTime = function() return 100 end

local holdings = {
    { key = "Player-1", name = "Ana Stone", realm = "Silverpine", faction = "Alliance",
        isCurrent = true, playing = true, bags = {}, bank = {}, mail = {} },
    { key = "Player-2", name = "Cara Stonefield", realm = "Silverpine", faction = "Alliance",
        bags = {}, bank = {}, mail = {} },
    { key = "Player-3", name = "Dain Emberforge", realm = "Silverpine", faction = "Alliance",
        bags = {}, bank = {}, mail = {} },
    { key = "Player-4", name = "Cid Horde", realm = "Silverpine", faction = "Horde",
        bags = {}, bank = {}, mail = {} },
}
_G.BlackthornesTS = { Butler = { Holdings = function() return holdings end } }

_G.SendMailFrame = env.Stub({ _shown = true })
function _G.SendMailFrame:IsVisible() return self._shown end
_G.SendMailNameEditBox = env.Stub({
    GetRight = function() return 300 end,
    _top = 500,
    GetBottom = function() return 480 end,
})

env.Enable(ns)
local Picker = ns.MailPicker

local function Showing() return Picker.button ~= nil and Picker.button:IsShown() end
local function Names()
    local list = {}
    for _, entry in ipairs(Picker:Entries()) do
        list[#list + 1] = entry.heading or entry.name
    end
    return table.concat(list, ", ")
end

-- 1.
suite.check("off until ticked", not Picker:Enabled())
ns.HandleSlash("settings")
local box = env.SettingsControl(ns, "butler", "errands", "Name Picker:")
suite.check("Settings has the box, unticked", box ~= nil and not box:GetChecked())
env.Fire("MAIL_SHOW")
suite.check("off shows nothing at the mailbox", not Showing())
env.Fire("MAIL_CLOSED")
box:GetScript("OnClick")(box)
suite.check("ticking turns it on", ns.db.namePicker == true and Picker:Enabled())

-- 2.
suite.check("nothing before a mailbox", not Showing())
env.Fire("MAIL_SHOW")
suite.check("at the mailbox the button shows", Showing())
local point = Picker.button._point or {}
local width = Picker.button:GetWidth()
suite.check("placed on UIParent beside the To box",
    point[1] == "RIGHT" and point[2] == UIParent and point[4] - width == 304 and point[5] == 490,
    tostring(point[1]) .. "," .. tostring(point[4]) .. "," .. tostring(width) .. "," .. tostring(point[5]))

-- 3.
suite.check("your characters, not the one playing or the other side",
    Names() == "Your Characters, Cara Stonefield, Dain Emberforge", Names())

-- 4.
Picker:Sending("Bob Wither")
env.Fire("MAIL_FAILED")
env.Fire("MAIL_SEND_SUCCESS")
suite.check("a failed mail is not kept", ns.db.namePickerLast == nil, tostring(ns.db.namePickerLast))
Picker:Sending("  Bob Wither ")
env.Fire("MAIL_SEND_SUCCESS")
suite.check("a mail that went is kept", ns.db.namePickerLast == "Bob Wither", tostring(ns.db.namePickerLast))
suite.check("Last Mailed comes first",
    Names() == "Last Mailed, Bob Wither, Your Characters, Cara Stonefield, Dain Emberforge", Names())
ns.db.namePickerLast = "Ana Stone"
suite.check("the one playing never shows as Last Mailed",
    Names() == "Your Characters, Cara Stonefield, Dain Emberforge", Names())
ns.db.namePickerLast = "Bob Wither"

-- 5.
Picker:Toggle()
suite.check("a click opens the list", Picker.menu ~= nil and Picker.menu:IsShown())
local row
for _, r in ipairs(Picker.menu.rows) do
    if r:IsShown() and r.name == "Cara Stonefield" then row = r end
end
suite.check("the list has the name", row ~= nil)
if row then row:GetScript("OnClick")(row) end
suite.check("the whole name goes in the To box", SendMailNameEditBox:GetText() == "Cara Stonefield",
    SendMailNameEditBox:GetText())
suite.check("and the list closes", not Picker.menu:IsShown())

-- 6.
_G.InCombatLockdown = function() return true end
env.Fire("PLAYER_REGEN_DISABLED")
suite.check("hidden in a fight", not Showing())
Picker:Update()
suite.check("and stays hidden while it lasts", not Showing())
_G.InCombatLockdown = nil
env.Fire("PLAYER_REGEN_ENABLED")
suite.check("back after the fight", Showing())

SendMailFrame._shown = false
Picker:Update()
suite.check("hidden when Send Mail is not up", not Showing())
SendMailFrame._shown = true
Picker:Update()

box:GetScript("OnClick")(box)
suite.check("unticking turns it off", ns.db.namePicker == false and not Showing())
box:GetScript("OnClick")(box)
suite.check("ticking brings it back", ns.db.namePicker == true and Showing())

env.Fire("MAIL_CLOSED")
suite.check("gone when the mailbox closes", not Showing())
env.Fire("MAIL_SHOW")

-- 7.
_G.BlackthornesTS = nil
Picker:Update()
suite.check("without Tradeskills only Last Mailed", Names() == "Last Mailed, Bob Wither", Names())
suite.check("the button still shows", Showing())
ns.db.namePickerLast = nil
env.Fire("MAIL_CLOSED")
env.Fire("MAIL_SHOW")
suite.check("nothing to show: no button", not Showing())
env.Fire("MAIL_CLOSED")

-- 8.
local asked = 0
_G.BlackthornesTS = { Butler = { Holdings = function() asked = asked + 1 return holdings end } }
env.Fire("MAIL_SHOW")
suite.check("at the mailbox the button shows again", Showing())
local before = asked
for _ = 1, 25 do Picker:Update() end
suite.check("25 looks ask Tradeskills no more", asked == before, tostring(asked - before))
Picker:Toggle()
suite.check("opening the list asks once", asked == before + 1, tostring(asked - before))
suite.check("and lists them", Picker.menu:IsShown())
Picker:CloseMenu()
Picker:Sending("Cara Stonefield")
env.Fire("MAIL_SEND_SUCCESS")
before = asked
Picker:Update()
suite.check("a mail that went looks again", asked == before + 1, tostring(asked - before))
Picker:Update()
suite.check("then rests", asked == before + 1, tostring(asked - before))
env.Fire("MAIL_CLOSED")

-- 9. The game's page: the To box ends at 300, "Postage:" runs 380 to 440
-- and the 30 copper starts at 442.
_G.POSTAGE_COLON = "Postage:"
local postage = env.Stub({ _text = "Postage:", _left = 380 })
function postage:GetRight() return 440 end
function postage:GetObjectType() return "FontString" end
local other = env.Stub({ _text = "To:", _left = 200 })
function other:GetRight() return 220 end
function other:GetObjectType() return "FontString" end
function SendMailFrame:GetRegions() return other, postage end
_G.SendMailCostMoneyFrame = env.Stub({ _left = 442 })
function SendMailCostMoneyFrame:GetRight() return 470 end
Picker:Sending("Cara Stonefield")
env.Fire("MAIL_SEND_SUCCESS")
env.Fire("MAIL_SHOW")
local function Cover()
    local p = Picker.button._point or {}
    local w = Picker.button:GetWidth()
    if p[1] ~= "RIGHT" then return nil, nil, tostring(p[1]) end
    return p[4] - w, p[4], (p[4] - w) .. " to " .. p[4]
end
local left, right, said = Cover()
suite.check("the button covers the Postage word whole",
    left ~= nil and left <= 380 and right >= 440, said)
suite.check("and leaves the cost in view", right ~= nil and right <= 442, said)
suite.check("and stays clear of the To box", left ~= nil and left >= 304, said)

-- A longer word, as some languages have, still hides whole.
postage._text = "Affranchissement :"
_G.POSTAGE_COLON = "Affranchissement :"
postage._left = 330
env.Fire("MAIL_CLOSED")
env.Fire("MAIL_SHOW")
left, right, said = Cover()
suite.check("a long word hides whole too",
    left ~= nil and left <= 330 and right >= 440 and right <= 442 and left >= 304, said)
env.Fire("MAIL_CLOSED")

-- 10. Last Mailed keeps to this realm and side (found 2026-12-12: the name
-- is saved for the whole account, so it showed on every character).
holdings[#holdings + 1] = { key = "Player-9-0000000E", name = "Eve Far", realm = "Otherrealm",
    faction = "Alliance", bags = {}, bank = {}, mail = {} }
ns.Verdicts:Changed()
ns.db.namePickerLast, ns.db.namePickerLastFrom = "Cid Horde", nil
suite.check("your own character on the other side is not Last Mailed",
    Names() == "Your Characters, Cara Stonefield, Dain Emberforge", Names())
ns.db.namePickerLast = "Eve Far"
suite.check("nor your own character on another realm",
    Names() == "Your Characters, Cara Stonefield, Dain Emberforge", Names())
-- A name that is none of yours, mailed from a Horde character.
local side = "Horde"
_G.UnitGUID = function(unit) if unit == "player" then return "Player-1-0000000A" end end
_G.GetRealmName = function() return "Silverpine" end
_G.UnitFactionGroup = function() return side end
Picker:Sending("Zed Outsider")
env.Fire("MAIL_SEND_SUCCESS")
suite.check("where the mail went from is kept", type(ns.db.namePickerLastFrom) == "table"
    and ns.db.namePickerLastFrom.realm == "Silverpine" and ns.db.namePickerLastFrom.faction == "Horde")
suite.check("on that side it is Last Mailed",
    Names() == "Last Mailed, Zed Outsider, Your Characters, Cara Stonefield, Dain Emberforge", Names())
side = "Alliance"
suite.check("on the other side it is not",
    Names() == "Your Characters, Cara Stonefield, Dain Emberforge", Names())
_G.GetRealmName = function() return "Otherrealm" end
side = "Horde"
suite.check("nor on another realm",
    Names() == "Your Characters, Cara Stonefield, Dain Emberforge", Names())
-- A name saved before this was kept still shows.
ns.db.namePickerLast, ns.db.namePickerLastFrom = "Bob Wither", nil
suite.check("an older saved name still shows",
    Names() == "Last Mailed, Bob Wither, Your Characters, Cara Stonefield, Dain Emberforge", Names())
_G.UnitGUID, _G.GetRealmName, _G.UnitFactionGroup = nil, nil, nil

-- 10. The arrow, on a button made with the art and one made without.
do
    local function Built(hasArt)
        local drawn = {}
        local make, has, button = _G.CreateFrame, ns.HouseKit.HasArt, Picker.button
        ns.HouseKit.HasArt = function(name) return hasArt and name == "ChevronDown" end
        _G.CreateFrame = function(...)
            local frame = make(...)
            frame.CreateTexture = function(_, _, layer)
                local t = env.Stub()
                t._layer = layer
                function t:SetTexture(path) self._tex = path end
                function t:SetColorTexture(...) self._color = { ... } end
                function t:SetVertexColor(...) self._vertex = { ... } end
                function t:SetSize(w, h) self._w, self._h = w, h end
                function t:SetPoint(...) self._at = { ... } end
                drawn[#drawn + 1] = t
                return t
            end
            return frame
        end
        Picker.button = nil
        local ok, made = pcall(Picker.BuildButton, Picker)
        _G.CreateFrame, ns.HouseKit.HasArt, Picker.button = make, has, button
        local arrow = {}
        for _, t in ipairs(ok and drawn or {}) do
            local at = rawget(t, "_at")
            if rawget(t, "_layer") == "OVERLAY" and at and at[2] == made and at[3] == "RIGHT" then
                arrow[#arrow + 1] = t
            end
        end
        return arrow, ok and made
    end
    local r, g, b = ns.Theme.Unpack("accent")
    local arrow, made = Built(true)
    local one = arrow[1] or {}
    suite.check("one gold chevron", #arrow == 1 and tostring(rawget(one, "_tex")):find("ChevronDown$") ~= nil
        and one._vertex[1] == r and one._vertex[2] == g and one._vertex[3] == b, #arrow)
    suite.check("12 across, its middle where the bars' was", one._w == 12 and one._h == 12
        and one._at[1] == "CENTER" and one._at[4] == -9.5 and one._at[5] == -0.5)
    local bars, old = Built(false)
    suite.check("without the art, the four bars", #bars == 4 and bars[1]._w == 7 and bars[4]._w == 1
        and bars[1]._at[4] == -6 and bars[1]._at[5] == 1 and rawget(bars[1], "_color") ~= nil, #bars)
    suite.check("the button is as wide either way", made and old and made:GetWidth() == old:GetWidth())
end

suite.done()
