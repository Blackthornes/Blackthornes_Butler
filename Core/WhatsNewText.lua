-- Core/WhatsNewText.lua
-- Written by tools/make_whatsnew.py from NEWS.md. Never edit it by hand:
-- change NEWS.md and run the tool. UI/WhatsNew.lua shows it.

local _, ns = ...

ns.WHATS_NEW = {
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
    { version = "1.33.0", lines = {
        "The arrow keeps the way you are on unless a new one is clearly quicker, takes the Deeprun Tram, starts with a Mage or Druid teleport you know, and goes around zones far above your level and the other side's towns.",
        "Boat and zeppelin steps tell you when the next one leaves, after your first ride. Walks over a zone line follow the roads and tunnels you have walked.",
        "When you die, the arrow points to your body, and gold dots on the minimap show the walk ahead.",
        "To change any of these: 1. Open Butler. 2. Click Settings. 3. Open the Gold page. 4. Find Use Teleports:, Walk Around Danger:, Trail on Minimap: and Lead Me to My Body: next to Guide Me:.",
    } },
}
