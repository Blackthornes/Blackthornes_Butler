-- Blackthornes Butler -- UI/ButlerGlass.lua
-- Butler's own pieces of the glass look (2026-12-17), the shared
-- UI/GlassLook.lua does the frame, the gems, the buttons and the tabs.
-- Here: group headings in Title Case one size up with a gold chevron, the
-- 1 px edge inside every bag and bank square, the Bags filter buttons as
-- Bronze Plate, the size grip inside the window's corner, and the glass
-- body on the pieces out in the world (the step box and the arrow's pill).
--
-- Every function does nothing unless glass is drawn (Glass.On()), so the
-- house frame and the game's style look exactly as before.

local _, ns = ...

local ButlerGlass = {}
ns.ButlerGlass = ButlerGlass

-- The fold chevrons are Butler's own art (tools/make_chevron_art.py).
ButlerGlass.MEDIA = [[Interface\AddOns\Blackthornes_Butler\Media\Frame\]]
ButlerGlass.CHEVRON = 10
-- How far in from the window's corner the grip's middle sits.
ButlerGlass.GRIP_IN = 4

--- True while the glass look is drawn.
function ButlerGlass.On()
    local Glass = ns.GlassLook
    return Glass ~= nil and type(Glass.On) == "function" and Glass.On() == true
end

local function Color(key)
    local Glass = ns.GlassLook
    local c = Glass and type(Glass.COLORS) == "table" and Glass.COLORS[key]
    if type(c) == "table" then return c[1], c[2], c[3], c[4] or 1 end
    return ns.Theme.Unpack(key)
end

local function Quiet(texture)
    local Glass = ns.GlassLook
    if Glass and type(Glass.Quiet) == "function" then
        Glass.Quiet(texture)
    elseif type(texture) == "table" and type(texture.Hide) == "function" then
        texture:Hide()
    end
end

local function Pixel(region)
    local Glass = ns.GlassLook
    if Glass and type(Glass.Pixel) == "function" then
        local ok, px = pcall(Glass.Pixel, region)
        if ok and type(px) == "number" and px > 0 then return px end
    end
    return 1
end

--------------------------------------------------------------------------------
-- Headings
--------------------------------------------------------------------------------

--- A heading's words: as written (Title Case) in glass, in capitals in the
--- house frame and the game's style, as always.
function ButlerGlass.HeadWords(text)
    text = text or ""
    if ButlerGlass.On() then return text end
    return text:upper()
end

--- A heading's label one size up in glass. The label's own font is kept, so
--- PlainRow can put it back on a row reused for an item.
function ButlerGlass.HeadingSize(label)
    if type(label) ~= "table" or not ButlerGlass.On() then return end
    if rawget(label, "glassFont") == nil then
        local ok, path, height, flags = pcall(label.GetFont, label)
        label.glassFont = ok and { path, height, flags } or false
    end
    local base = rawget(label, "glassFont")
    local Theme = ns.Theme
    local height = (base and base[2]) or (Theme.sizes and Theme.sizes.small) or 11
    pcall(label.SetFont, label, Theme.Font(), height + 1, "")
end

--- The gold chevron in place of the "-" and "+" a heading folds with:
--- down while open, right while folded. `fold` is the label that held the
--- mark, `parent` the frame it sits on. Returns true when it drew one.
function ButlerGlass.Chevron(fold, folded, parent)
    if type(fold) ~= "table" or not ButlerGlass.On() then return false end
    fold:SetText("")
    local chevron = rawget(fold, "glassChevron")
    if not chevron then
        if type(parent) ~= "table" and type(fold.GetParent) == "function" then
            local ok, found = pcall(fold.GetParent, fold)
            parent = ok and found or nil
        end
        if type(parent) ~= "table" then return false end
        chevron = parent:CreateTexture(nil, "ARTWORK")
        chevron:SetSize(ButlerGlass.CHEVRON, ButlerGlass.CHEVRON)
        chevron:SetPoint("CENTER", fold, "CENTER", 0, 0)
        fold.glassChevron = chevron
    end
    chevron:SetTexture(ButlerGlass.MEDIA .. (folded and "chevron_right" or "chevron_down"))
    chevron:SetVertexColor(Color("accent"))
    chevron:Show()
    return true
end

--- A reused row that is not a heading now: no chevron, its words back to
--- their own size.
function ButlerGlass.PlainRow(fold, label)
    local chevron = type(fold) == "table" and rawget(fold, "glassChevron")
    if chevron then chevron:Hide() end
    local base = type(label) == "table" and rawget(label, "glassFont")
    if base then pcall(label.SetFont, label, base[1], base[2], base[3] or "") end
end

--------------------------------------------------------------------------------
-- Bag and bank squares
--------------------------------------------------------------------------------

--- The 1 px edge of a bag or bank square in glass: four lines just inside
--- the square, over the icon's outer pixel, so a list's clip can't cut a
--- side off. The rarity color for green and up, the `border` grey for the
--- rest and for an empty square. The house edge behind the icon is put out.
function ButlerGlass.SlotEdge(button, quality)
    if type(button) ~= "table" or not ButlerGlass.On() then return end
    local edges = rawget(button, "glassEdges")
    if not edges then
        local host = rawget(button, "bfrOver") or button
        local px = Pixel(button)
        edges = {}
        for i, side in ipairs({ "TOP", "BOTTOM", "LEFT", "RIGHT" }) do
            local line = host:CreateTexture(nil, "OVERLAY", nil, 7)
            if side == "TOP" or side == "BOTTOM" then
                line:SetPoint(side .. "LEFT", button, side .. "LEFT", 0, 0)
                line:SetPoint(side .. "RIGHT", button, side .. "RIGHT", 0, 0)
                line:SetHeight(px)
            else
                line:SetPoint("TOP" .. side, button, "TOP" .. side, 0, -px)
                line:SetPoint("BOTTOM" .. side, button, "BOTTOM" .. side, 0, px)
                line:SetWidth(px)
            end
            edges[i] = line
        end
        button.glassEdges = edges
        Quiet(rawget(button, "bfrBack"))
    end
    local q = tonumber(quality)
    local r, g, b, a
    if q and q >= 2 and ns.Items and ns.Items.QualityRGB then
        r, g, b = ns.Items.QualityRGB(q)
        local Glass = ns.GlassLook
        if r and Glass and Glass.QualityColor then r, g, b = Glass.QualityColor(q, r, g, b) end
        a = 0.95
    end
    if not r then r, g, b, a = ns.Theme.Unpack("border") end
    for _, line in ipairs(edges) do
        line:SetColorTexture(r, g, b, a)
        line:Show()
    end
end

--------------------------------------------------------------------------------
-- Filter buttons
--------------------------------------------------------------------------------

--- A filter chip in glass is a small Bronze Plate: a dark metal face in a
--- 1 px gold edge with gold words, bronze with light words while lit. Its
--- click and what it filters stay the chip's own.
function ButlerGlass.Chip(chip)
    if type(chip) ~= "table" or rawget(chip, "glassChip") or not ButlerGlass.On() then return chip end
    chip.glassChip = true
    local Theme = ns.Theme
    local fill, label = rawget(chip, "fill"), rawget(chip, "label")
    Quiet(rawget(chip, "under"))
    for _, edge in ipairs(rawget(chip, "borderTextures") or {}) do Quiet(edge) end
    local px = Pixel(chip)
    local edges = {}
    for _, side in ipairs({ { "TOPLEFT", "TOPRIGHT", nil, px }, { "BOTTOMLEFT", "BOTTOMRIGHT", nil, px },
        { "TOPLEFT", "BOTTOMLEFT", px, nil }, { "TOPRIGHT", "BOTTOMRIGHT", px, nil } }) do
        local edge = chip:CreateTexture(nil, "BORDER", nil, 2)
        edge:SetPoint(side[1])
        edge:SetPoint(side[2])
        if side[3] then edge:SetWidth(side[3]) else edge:SetHeight(side[4]) end
        edges[#edges + 1] = edge
    end
    chip.glassChipEdges = edges
    local function Paint(hover)
        local on = rawget(chip, "selectedOn") and true or false
        if type(fill) == "table" and Theme.PaintPlate then
            pcall(Theme.PaintPlate, fill, on, hover and 1 or 0, false)
        end
        local key = on and "bronzeEdge" or (hover and "plateEdgeLit" or "plateEdge")
        for _, edge in ipairs(edges) do edge:SetColorTexture(Color(key)) end
        if type(label) == "table" then
            if on then label:SetTextColor(Color("accentHi")) else label:SetTextColor(Color("accent")) end
        end
    end
    chip.glassPaint = Paint
    local select = chip.SetSelected
    chip.SetSelected = function(self, on)
        select(self, on)
        Paint(false)
    end
    chip:SetScript("OnEnter", function() Paint(true) end)
    chip:SetScript("OnLeave", function() Paint(false) end)
    Paint(false)
    return chip
end

--- In glass a list's scroll bar is a thin dark bar: half as wide, on
--- the well's own dark, not a lighter track.
ButlerGlass.BAR = 4
function ButlerGlass.ThinBar(bar, track, thumb)
    if type(bar) ~= "table" or not ButlerGlass.On() then return false end
    bar:SetWidth(ButlerGlass.BAR)
    if type(thumb) == "table" then thumb:SetWidth(ButlerGlass.BAR) end
    if type(track) == "table" then track:SetColorTexture(Color("well")) end
    bar.glassThin = true
    return true
end

--------------------------------------------------------------------------------
-- The size grip
--------------------------------------------------------------------------------

--- The size grip in glass sits inside the window's bottom right corner,
--- its gold dots alone on the glass, so nothing hangs below the window now
--- that the tabs are in the top row. Returns true when it moved it.
function ButlerGlass.InnerGrip(grip, frame)
    if type(grip) ~= "table" or type(frame) ~= "table" or not ButlerGlass.On() then return false end
    grip:ClearAllPoints()
    grip:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -ButlerGlass.GRIP_IN, ButlerGlass.GRIP_IN)
    -- Everything drawn so far (its fill, glass body, edges and sheen) goes;
    -- the dots, drawn after, stay.
    local body = rawget(grip, "background")
    if type(body) == "table" and type(body.SetAlpha) == "function" then pcall(body.SetAlpha, body, 0) end
    Quiet(body)
    for _, edge in ipairs(rawget(grip, "borderTextures") or {}) do Quiet(edge) end
    Quiet(rawget(grip, "topSheen"))
    Quiet(rawget(grip, "sheen"))
    if type(grip.GetRegions) == "function" then
        for _, region in ipairs({ grip:GetRegions() }) do Quiet(region) end
    end
    if type(grip.GetChildren) == "function" then
        for _, child in ipairs({ grip:GetChildren() }) do
            if type(child.SetAlpha) == "function" then child:SetAlpha(0) end
        end
    end
    grip.glassInside = true
    return true
end

--- What a window's foot keeps clear at its right for the grip inside the
--- corner: 0 outside glass.
ButlerGlass.FOOT_ROOM = 14
function ButlerGlass.FootRoom()
    return ButlerGlass.On() and ButlerGlass.FOOT_ROOM or 0
end

--------------------------------------------------------------------------------
-- Pieces out in the world
--------------------------------------------------------------------------------

--- The step box and the arrow's pill in glass: the glass body, a little
--- lighter than a window, with a soft shadow sized to the piece. Their own
--- flat fill and edge (any textures passed) are put out. Returns the body,
--- or nil outside glass.
function ButlerGlass.WorldBody(frame, ...)
    local Glass = ns.GlassLook
    if type(frame) ~= "table" or not ButlerGlass.On() or not (Glass and Glass.Body) then return nil end
    if rawget(frame, "glassBody") then return frame.glassBody end
    for i = 1, select("#", ...) do
        local piece = select(i, ...)
        if type(piece) == "table" and type(piece.GetObjectType) ~= "function" then
            for _, tex in ipairs(piece) do Quiet(tex) end
        else
            Quiet(piece)
        end
    end
    local ok, body = pcall(Glass.Body, frame, { alpha = 0.92, midAlpha = 0.9 })
    if not ok or type(body) ~= "table" then return nil end
    if Glass.Shadow then
        local okShadow, shadow = pcall(Glass.Shadow, frame, 16 / 2.456, 14 / 2.456)
        if okShadow then body.shadow = shadow end
    end
    frame.glassBody = body
    return body
end

--- Tint a world piece's glass edge, so the pill can still say "arrived" or
--- "faint copy" with its rim once the body covers its own edge.
function ButlerGlass.TintEdge(frame, r, g, b, a)
    local body = type(frame) == "table" and rawget(frame, "glassBody")
    if type(body) ~= "table" then return false end
    for _, edge in ipairs(rawget(body, "edges") or {}) do
        if type(edge.SetVertexColor) == "function" then edge:SetVertexColor(r, g, b, a or 1) end
    end
    for _, corner in ipairs(rawget(body, "corners") or {}) do
        local tex = type(corner) == "table" and (rawget(corner, "edge") or corner)
        if type(tex) == "table" and type(tex.SetVertexColor) == "function" and rawget(corner, "edge") then
            tex:SetVertexColor(r, g, b, a or 1)
        end
    end
    return true
end
