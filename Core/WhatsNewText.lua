-- Core/WhatsNewText.lua
-- Written by tools/make_whatsnew.py from NEWS.md. Never edit it by hand:
-- change NEWS.md and run the tool. UI/WhatsNew.lua shows it.

local _, ns = ...

ns.WHATS_NEW = {
    { version = "1.33.0", lines = {
        "The arrow keeps the way you are on unless a new one is clearly quicker, takes the Deeprun Tram, starts with a Mage or Druid teleport you know, and goes around zones far above your level and the other side's towns.",
        "Boat and zeppelin steps tell you when the next one leaves, after your first ride. Walks over a zone line follow the roads and tunnels you have walked.",
        "When you die, the arrow points to your body, and gold dots on the minimap show the walk ahead.",
        "To change any of these: 1. Open Butler. 2. Click Settings. 3. Open the Gold page. 4. Find Use Teleports:, Walk Around Danger:, Trail on Minimap: and Lead Me to My Body: next to Guide Me:.",
    } },
    { version = "1.32.0", lines = {
        "Take from bank can leave the items you keep on a character in the bank, so your crafts skip them. To turn it on: 1. Open Butler. 2. Click Settings. 3. Open the Keep page. 4. Switch on Keep Kept Items Out of Crafts:.",
        "The Wait tag on a Sell row reads \"Auction usually X, now Y\".",
    } },
    { version = "1.31.0", lines = {
        "Take from bank now brings the items you keep for your own crafts.",
        "Settings use switches in place of check boxes, and short lists show each choice side by side. Click anywhere on a row to flip its switch.",
    } },
}
