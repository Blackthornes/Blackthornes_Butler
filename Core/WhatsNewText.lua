-- Core/WhatsNewText.lua
-- Written by tools/make_whatsnew.py from NEWS.md. Never edit it by hand:
-- change NEWS.md and run the tool. UI/WhatsNew.lua shows it.

local _, ns = ...

ns.WHATS_NEW = {
    { version = "1.31.0", lines = {
        "Take from bank now brings the items you keep for your own crafts.",
        "Settings use switches in place of check boxes, and short lists show each choice side by side. Click anywhere on a row to flip its switch.",
    } },
    { version = "1.30.0", lines = {
        "Colors has a third pick, Blue, the cool blue look from before. To turn it on: 1. Open the addon. 2. Click Settings. 3. Open the All Addons page. 4. Click Colors until it reads Blue. 5. Type /reload.",
    } },
    { version = "1.29.0", lines = {
        "The Butler Bank has a Sort button when Group By is One Grid. Butler Bank is off unless ticked.",
        "Butler keeps the pieces of Equipment's backup weapon set and marks them with blue swords.",
    } },
}
