-- Core/WhatsNewText.lua
-- Written by tools/make_whatsnew.py from NEWS.md. Never edit it by hand:
-- change NEWS.md and run the tool. UI/WhatsNew.lua shows it.

local _, ns = ...

ns.WHATS_NEW = {
    { version = "1.39.0", lines = {
        "Butler's marks now show in other bag windows that let addons add a corner mark. You can move them or turn them off in that window's corner settings.",
    } },
    { version = "1.38.0", lines = {
        "With Blackthornes UI, buttons, switches and gems take its new look.",
    } },
    { version = "1.37.0", lines = {
        "A right-click on a Train row skips every rank of that spell, now and later. To bring one back: 1. Open Butler. 2. Click Settings. 3. Open the Gold page and find Skipped Spells:. 4. Click Bring Back on the spell.",
        "Butler can hand its arrow to Polestar. To turn it on: 1. Open Butler. 2. Click Settings. 3. Open All Addons, then Every Arrow. 4. Pick Polestar in Arrow:. The row shows only when Polestar is installed.",
        "The Show the way arrow shows \"You're there\" for about 3 seconds after you arrive, then puts itself away.",
    } },
}
