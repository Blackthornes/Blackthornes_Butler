-- Core/WhatsNewText.lua
-- Written by tools/make_whatsnew.py from NEWS.md. Never edit it by hand:
-- change NEWS.md and run the tool. UI/WhatsNew.lua shows it.

local _, ns = ...

ns.WHATS_NEW = {
    { version = "1.30.0", lines = {
        "Colors has a third pick, Blue, the cool blue look from before. To turn it on: 1. Open the addon. 2. Click Settings. 3. Open the All Addons page. 4. Click Colors until it reads Blue. 5. Type /reload.",
    } },
    { version = "1.29.0", lines = {
        "The Butler Bank has a Sort button when Group By is One Grid. Butler Bank is off unless ticked.",
        "Butler keeps the pieces of Equipment's backup weapon set and marks them with blue swords.",
    } },
    { version = "1.28.0", lines = {
        "Butler can mail your alts the materials for their Road to 300. It is off unless ticked.",
        "Butler can mail a recipe to the alt who can learn it. It is off unless ticked.",
        "A tick list lets you leave an alt out of both mails.",
        "Upgrade mail has one tick list of characters.",
    } },
}
