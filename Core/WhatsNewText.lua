-- Core/WhatsNewText.lua
-- Written by tools/make_whatsnew.py from NEWS.md. Never edit it by hand:
-- change NEWS.md and run the tool. UI/WhatsNew.lua shows it.

local _, ns = ...

ns.WHATS_NEW = {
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
    { version = "1.41.0", lines = {
        "When Butler Bags groups by What To Do, the Disenchant heading has a Disenchant button. Each click breaks the next item there.",
        "Buying back an item Butler sold no longer marks it to keep. Turn on Keep What I Buy Back on the Keep page to keep those items as before.",
    } },
}
