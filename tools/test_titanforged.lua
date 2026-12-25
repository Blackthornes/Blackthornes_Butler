-- The Titanforged window frame (picked 2026-10-04), outside WoW.
-- Ported from Tradeskills' test of the same name.
--
-- What must hold:
--   1. A dressed window gets its rim, four corner gems turned to their
--      corners, the name in plain words inside the top left corner (never a
--      plate across the top edge, 2026-12-02), the portrait with
--      the emblem, and a close gem that closes.
--   2. Its art comes from this addon's own Media\Frame folder.
--   3. The light round the portrait runs once as the window opens and goes
--      out; with the effects off it never shows.
--   4. The glint runs along the top edge and comes round again while the
--      window shows, never with effects Subtle or Off, and stops when the
--      window hides.
--   5. Every kind of button keeps its label readable on its own face, at
--      rest and under the mouse. Tradeskills' first bug with this look was
--      dark lettering on a dark face: buttons that read as empty boxes.

local ns = {}

-- Tests share one Lua state, so the globals replaced here are put back.
local saved = { CreateFrame = CreateFrame, UIParent = UIParent, CreateColor = CreateColor,
    GameTooltip = GameTooltip }

local Region = dofile(lfs_cwd .. "/tools/fakeframe.lua").Region

-- Frames remember their children, so a test can find the ones a widget keeps
-- to itself (a menu's entries).
CreateFrame = function(_, _, parent)
    local frame = Region(parent)
    if type(parent) == "table" and rawget(parent, "children") then
        parent.children[#parent.children + 1] = frame
    end
    return frame
end
UIParent = Region()
CreateColor = function(r, g, b, a) return { r = r, g = g, b = b, a = a } end
GameTooltip = Region()

local function Load(path)
    local chunk = assert(loadfile(lfs_cwd .. path))
    chunk("Blackthornes_Butler", ns)
end

Load("/UI/Theme.lua")
Load("/UI/Widgets.lua")
Load("/UI/Titanforged.lua")

local Theme, Widgets, Motion, Titanforged = ns.Theme, ns.Widgets, ns.Motion, ns.Titanforged

local fullLevel = Motion.Level
local function SetLevel(level)
    Motion.Level = level and function() return level end or fullLevel
end

local passed, failed = 0, 0

local function check(label, got, want)
    local ok = got == want
    if ok then passed = passed + 1 else failed = failed + 1 end
    print(string.format("  %-58s %-10s %s", label, tostring(got), ok and "ok" or
        ("WRONG, wanted " .. tostring(want))))
end

print("")
print("dressing a window")

local window = Region()
window:SetSize(520, 360)
local closed = false
local trim = Titanforged:Dress(window, {
    title = "Blackthornes Butler", portrait = true,
    close = function() closed = true end,
})

check("the trim is kept on the window", window.titan, trim)
check("four corner gems", #trim.corners, 4)
check("from this addon's art", trim.corners[1].texture, [[Interface\AddOns\Blackthornes_Butler\Media\Frame\Corner]])
check("the top left one unturned", trim.corners[1].coords[1] == 0 and trim.corners[1].coords[2] == 1, true)
check("the top right one turned to face it", trim.corners[2].coords[1] == 1 and trim.corners[2].coords[2] == 0, true)
check("the bottom right one upside down too", trim.corners[3].coords[3] == 1 and trim.corners[3].coords[4] == 0, true)
check("the name is kept for the folded bar", trim.plate.label.text, "Blackthornes Butler")
check("but unseen, where the portrait sits", trim.plate.shown, false)
check("a portrait", trim.portrait ~= nil, true)
check("its light starts out", trim.portrait.sweep.alpha, 0)
check("drawn added, as light", trim.portrait.sweep.blend, "ADD")
check("the trim sits above the window's contents", trim.level, 21)


trim.closeButton.scripts.OnClick(trim.closeButton)
check("the close gem closes", closed, true)
trim.closeButton.scripts.OnEnter(trim.closeButton)
Motion:Step(1)
check("and glows red under the mouse", trim.closeButton.glow.alpha > 0.7, true)
trim.closeButton.scripts.OnLeave(trim.closeButton)
Motion:Step(1)

local left, right, top = Titanforged.Reach(trim)
check("it reaches out past the top left for the portrait", left == 20 and top == 20, true)
check("and a little past the right for the gem", right > 3, true)

local plated = Titanforged:Dress(Region(), { title = "Blackthornes Butler", close = function() end })
check("a window can have the plate without the portrait", plated.portrait == nil and plated.plate ~= nil, true)
local _, _, platedTop = Titanforged.Reach(plated)
check("and then reaches up only by its corners", platedTop, 3)

local plain = Titanforged:Dress(Region())
check("a bare frame gets no plate", plain.plate, nil)

-- No title plate across the top edge (the owner, 2026-12-02): the name is
-- plain words inside the top left corner.
local named = Titanforged:Dress(Region(), { title = "Test Window", close = function() end })
check("a name shows inside the top left corner", named.plate.shown and named.plate.points[1][1] == "TOPLEFT"
    and named.plate.points[1][3] == "TOPLEFT" and named.plate.points[1][5] < 0, true)
check("so the window reaches up only by its corners", select(3, Titanforged.Reach(named)), 3)
named.plate:SetTitle("Another Name")
check("and it can be renamed", named.plate.label.text, "Another Name")
local unnamed = Titanforged:Dress(Region(), { title = "Test Window", unnamed = true }).plate
check("a window whose contents fill the top keeps its name unseen", unnamed.shown, false)
check("for the folded bar", unnamed.label.text, "Test Window")
local frameSource = assert(io.open(lfs_cwd .. "/UI/Titanforged.lua")):read("*a")
check("the frame never asks for the title plate's art", frameSource:find("TitlePlate", 1, true), nil)
check("or portrait", plain.portrait, nil)
local pl, _, pt = Titanforged.Reach(plain)
check("so it reaches out only by its corners", pl == 3 and pt == 3, true)

print("")
print("opening")

Titanforged:Opened(window)
Motion:Step(0.1)
check("the light runs round the portrait", trim.portrait.sweep.alpha > 0, true)
check("turning as it goes", trim.portrait.sweep.rotation < 0, true)
Motion:Step(2)
check("and goes out when it has been round", trim.portrait.sweep.alpha, 0)

SetLevel("off")
Titanforged:Opened(window)
check("with effects off it never shows", trim.portrait.sweep.alpha, 0)
check("and nothing is left running", Motion:Running(trim.portrait.sweep), false)
SetLevel(nil)

print("")
print("the glint")

window.shown = true
Titanforged:StartGlint(window, 0)
Motion:Step(0.8)
check("it runs along the top edge", trim.glint.alpha > 0.5, true)
local _, _, _, x = trim.glint:GetPoint(1)
check("about halfway along at halfway", x > 150 and x < 400, true)
Motion:Step(1)
check("then it is gone", trim.glint.alpha, 0)
check("and another is on its way", Motion:Running(trim.glint, "glint"), true)

Titanforged:StopGlint(window)
check("hidden, the window stops it", Motion:Running(trim.glint, "glint"), false)

SetLevel("subtle")
Titanforged:StartGlint(window, 0)
check("with effects subtle there is none", Motion:Running(trim.glint, "glint"), false)
SetLevel(nil)

Titanforged:StartGlint(window, 0)
window.shown = false
Motion:Step(2)
check("one finishing on a hidden window sends no other", Motion:Running(trim.glint, "glint"), false)

print("")
print("buttons stay readable")

local function Same(color, key)
    local want = type(key) == "table" and key or Theme.colors[key]
    if not (color and want) then return false end
    for i = 1, 3 do
        if math.abs(color[i] - want[i]) > 0.01 then return false end
    end
    return true
end

local function Luminance(c)
    local function lin(v) v = v or 0; return v <= 0.03928 and v / 12.92 or ((v + 0.055) / 1.055) ^ 2.4 end
    return 0.2126 * lin(c[1]) + 0.7152 * lin(c[2]) + 0.0722 * lin(c[3])
end
local function Contrast(a, b)
    local la, lb = Luminance(a), Luminance(b)
    if la < lb then la, lb = lb, la end
    return (la + 0.05) / (lb + 0.05)
end

-- A Bronze Plate face is a gradient; its lighter top is what is checked.
local function Face(button)
    return rawget(button.background, "plateTop") or button.background.color
end

local kinds = {
    { "a plain button", {}, 4.5 },
    { "a primary button", { primary = true }, 4.5 },
    -- Red on dark metal reads as a warning first; it only needs to stand out.
    { "a danger button", { danger = true }, 3.5 },
}
for _, kind in ipairs(kinds) do
    local b = Widgets.CreateButton(Region(), "Feed", nil, kind[2])
    check(kind[1] .. " is readable at rest",
        Contrast(b.label.textColor, Face(b)) >= kind[3], true)
    b.scripts.OnEnter(b)
    Motion:Step(1)
    check(kind[1] .. " is readable under the mouse",
        Contrast(b.label.textColor, Face(b)) >= kind[3], true)
    b.scripts.OnLeave(b)
    Motion:Step(1)
end

local primary = Widgets.CreateButton(Region(), "Feed", nil, { primary = true })
check("a primary button is bronze", Same(Face(primary), "bronzeTop")
    and Same(rawget(primary.background, "plateBottom"), "bronzeBottom"), true)
check("with bright gold words", Same(primary.label.textColor, "accentHi"), true)
check("in a metal edge with a gold top edge", Same(primary.borderTextures[2].color, "metal")
    and Same(primary.borderTextures[1].color, "accent"), true)
check("and no glow", rawget(primary, "haloTextures"), nil)
primary.scripts.OnEnter(primary)
Motion:Step(1)
check("it lights up under the mouse", Same(Face(primary), "bronzeLitTop")
    and Same(primary.borderTextures[1].color, "accentHi"), true)
primary.scripts.OnLeave(primary)
Motion:Step(1)
check("and goes back to rest", Same(Face(primary), "bronzeTop"), true)

local plainButton = Widgets.CreateButton(Region(), "Settings", nil, {})
check("a plain button is a dark plate", Same(Face(plainButton), "plateTop"), true)
check("with gold words", Same(plainButton.label.textColor, "accent"), true)
check("in a border edge", Same(plainButton.borderTextures[1].color, "border"), true)
plainButton.scripts.OnEnter(plainButton)
Motion:Step(1)
check("its edge lights gold under the mouse", Same(plainButton.borderTextures[1].color, "accent"), true)
check("and its words brighten", Same(plainButton.label.textColor, "accentHi"), true)
local restTop = Face(plainButton)[1]
plainButton.scripts.OnMouseDown(plainButton)
check("held, its face drops a step darker", Face(plainButton)[1] < restTop, true)
plainButton.scripts.OnMouseUp(plainButton)
check("and comes back on release", Face(plainButton)[1], restTop)
plainButton:SetLabelColor("good")
check("a label given a colour keeps it under the mouse", Same(plainButton.label.textColor, "good"), true)
plainButton.scripts.OnLeave(plainButton)
Motion:Step(1)
plainButton:SetLabelColor(nil)
check("and no colour puts the gold back", Same(plainButton.label.textColor, "accent"), true)

local stepper = Widgets.CreateStepper(Region(), { min = 1, max = 3, value = 1 })
check("a stepper at its lowest dims its minus", Same(stepper.minus.label.textColor, "dim"), true)
check("and leaves its plus gold", Same(stepper.plus.label.textColor, "accent"), true)
stepper.minus.scripts.OnEnter(stepper.minus)
Motion:Step(1)
check("the dim minus stays dim under the mouse", Same(stepper.minus.label.textColor, "dim"), true)
stepper.minus.scripts.OnLeave(stepper.minus)
Motion:Step(1)
stepper.plus.scripts.OnClick(stepper.plus)
check("a step up still counts", stepper:GetValue(), 2)
check("and lights the minus again", Same(stepper.minus.label.textColor, "accent"), true)

local box = Widgets.CreateCheckbox(Region(), "Show it", nil, false)
local boxFrame = box.children[1]
check("a checkbox rests in dim metal", Same(boxFrame.borderTextures[1].color, "metal"), true)
box.scripts.OnClick(box)
check("ticked, its edge lights gold", Same(boxFrame.borderTextures[1].color, "accentHi"), true)
check("and it glows", boxFrame.haloTextures[1].shown, true)

Motion:FinishAll()

for key, value in pairs(saved) do _G[key] = value end

print("")
print(("%d passed, %d failed"):format(passed, failed))
assert(failed == 0, "titanforged checks failed")
