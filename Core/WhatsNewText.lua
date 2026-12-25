-- Core/WhatsNewText.lua
-- Written by tools/make_whatsnew.py from NEWS.md. Never edit it by hand:
-- change NEWS.md and run the tool. UI/WhatsNew.lua shows it.

local _, ns = ...

ns.WHATS_NEW = {
    { version = "1.45.1", lines = {
        "Mailbox: A visit uses up about 33% less memory.",
        "Butler's window: It does over 40% less work each time your gold changes.",
        "Bags: Looting with Butler Bags open takes about 20% less work.",
        "Memory: Butler was already small, and now uses about 5% less.",
    } },
    { version = "1.45.0", lines = {
        "Boats and Skycutters: Take Me There knows more rides: Stormwind Harbor to Auberdine, Menethil Harbor to Southshore and Feathermoon Stronghold to the Forgotten Coast for the Alliance, and Steamwheedle Port to Powderfuse Port for both sides. It also knows the skycutters to Zephras Isle, from Dalaran for the Alliance and from Mulgore for the Horde.",
    } },
    { version = "1.44.0", lines = {
        "Mail Upgrades Within: Gear for an alt stays in your bags until they are close to the level it needs, then it goes under Mail. Pick 5 Levels, 10 Levels, 20 Levels or Any Level under Mail Upgrades to Alts on the Keep page in Settings. It starts on 10 Levels.",
        "Sell Common Gear Drops: Turn it on and white gear you loot goes under Sell, unless it is an upgrade, in an equipment set or worth at least 1 gold more at auction. It is under Junk and Crafting on the Errands page in Settings and starts off. It needs Blackthornes Equipment 2.16.0 or newer.",
    } },
}
