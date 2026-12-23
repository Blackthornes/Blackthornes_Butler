-- Core/WhatsNewText.lua
-- Written by tools/make_whatsnew.py from NEWS.md. Never edit it by hand:
-- change NEWS.md and run the tool. UI/WhatsNew.lua shows it.

local _, ns = ...

ns.WHATS_NEW = {
    { version = "1.44.0", lines = {
        "Mail Upgrades Within: Gear for an alt stays in your bags until they are close to the level it needs, then it goes under Mail. Pick 5 Levels, 10 Levels, 20 Levels or Any Level under Mail Upgrades to Alts on the Keep page in Settings. It starts on 10 Levels.",
        "Sell Common Gear Drops: Turn it on and white gear you loot goes under Sell, unless it is an upgrade, in an equipment set or worth at least 1 gold more at auction. It is under Junk and Crafting on the Errands page in Settings and starts off. It needs Blackthornes Equipment 2.16.0 or newer.",
    } },
    { version = "1.43.0", lines = {
        "Keep on This Character: What the character has in the bank counts toward the number, so fewer copies stay in your bags. Count the Bank, under Keep on Each Character on the Keep page in Settings, starts on. Turn it off to keep the whole number in your bags.",
    } },
    { version = "1.42.0", lines = {
        "Take From Bank: Butler Bank has one button that takes out everything that should leave the bank.",
        "Restock: At the bank, a Restock row has a Take button when the bank holds some of what is short.",
        "Bank Alt: You can pick a bank alt for each realm and side.",
        "Butler Bags: The search box names what it looks in on each tab, and says when nothing matches.",
        "Speed: Butler uses less memory and does less work when your bags change.",
    } },
}
