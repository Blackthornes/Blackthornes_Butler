-- Core/WhatsNewText.lua
-- Written by tools/make_whatsnew.py from NEWS.md. Never edit it by hand:
-- change NEWS.md and run the tool. UI/WhatsNew.lua shows it.

local _, ns = ...

ns.WHATS_NEW = {
    { version = "1.32.0", lines = {
        "Take from bank can leave the items you keep on a character in the bank, so your crafts skip them. To turn it on: 1. Open Butler. 2. Click Settings. 3. Open the Keep page. 4. Switch on Keep Kept Items Out of Crafts:.",
        "The Wait tag on a Sell row reads \"Auction usually X, now Y\".",
    } },
    { version = "1.31.0", lines = {
        "Take from bank now brings the items you keep for your own crafts.",
        "Settings use switches in place of check boxes, and short lists show each choice side by side. Click anywhere on a row to flip its switch.",
    } },
    { version = "1.30.0", lines = {
        "Colors has a third pick, Blue, the cool blue look from before. To turn it on: 1. Open the addon. 2. Click Settings. 3. Open the All Addons page. 4. Click Colors until it reads Blue. 5. Type /reload.",
    } },
}
