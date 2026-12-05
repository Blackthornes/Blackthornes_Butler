-- Core/WhatsNewText.lua
-- Written by tools/make_whatsnew.py from NEWS.md. Never edit it by hand:
-- change NEWS.md and run the tool. UI/WhatsNew.lua shows it.

local _, ns = ...

ns.WHATS_NEW = {
    { version = "1.36.0", lines = {
        "Quest Items is a rule you can drag up or down on the Order page. To move it: 1. Open Butler. 2. Click Settings. 3. Open the Order page. 4. Drag Quest Items.",
    } },
    { version = "1.35.0", lines = {
        "Settings for all five addons open in one window. To open it: 1. Open Butler. 2. Click Settings.",
        "Buttons are dark metal plates with gold words, and the main button is bronze.",
        "Butler's answer can sit beside the item's name on a tooltip. To turn it on: 1. Open Butler. 2. Click Settings. 3. Open the Tooltips page. 4. Switch on Butler Beside Item Name:.",
        "Items you marked Keep wear a small gold lock on your bags when Marks on Bags is on.",
        "Bags, Bank, Right Now, Set Up Butler and Rule Order show fewer extra lines.",
    } },
    { version = "1.34.0", lines = {
        "Right-click a job to take a craft off the queue, forget a mail or clear another character's queue. The first click arms a red Confirm and the second does it. It needs the new Tradeskills.",
    } },
}
