-- Core/WhatsNewText.lua
-- Written by tools/make_whatsnew.py from NEWS.md. Never edit it by hand:
-- change NEWS.md and run the tool. UI/WhatsNew.lua shows it.

local _, ns = ...

ns.WHATS_NEW = {
    { version = "1.40.0", lines = {
        "Glass is the new default look: smoked glass with a thin gold rim. If you already had a look, a card asks once if you want to try it. You can switch any time with Window Style in Settings.",
        "In the glass look, money shows as coin pictures.",
        "The Butler, Bags and Bank windows show their tabs along the top in the glass look.",
    } },
    { version = "1.39.0", lines = {
        "Butler's marks now show in other bag windows that let addons add a corner mark. You can move them or turn them off in that window's corner settings.",
    } },
    { version = "1.38.0", lines = {
        "With Blackthornes UI, buttons, switches and gems take its new look.",
    } },
}
