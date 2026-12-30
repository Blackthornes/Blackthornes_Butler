# Changelog

Versions follow [semantic versioning](https://semver.org): the middle number
moves for new behaviour, the last for fixes alone. The newest version goes at
the top; a release is refused if its version has no section here.

## 1.46.3

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **Fix.** With Blackthornes Tradeskills 1.90.3, Butler mails your disenchanter the gear you craft with DE picked on the Queue tab. Only as many copies as you picked DE for are sent.

## 1.46.2

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **BT Gear Sets:** With BT Gear Sets on in Blackthornes Equipment 2.21.0, Butler stops keeping a piece of gear once a better one takes its place in the set.

## 1.46.1

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **Fix.** With Blackthornes Tradeskills 1.89.3, the Sell Marked and Disenchant Next buttons leave alone the crafted items Butler keeps.

## 1.46.0

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **Butler Says:** This line on item tooltips is teal.

## 1.45.4

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **Fix.** Butler Bags opens without an error when Group By is What To Do and something is under Disenchant.
- **Fix.** The Disenchant button shows on that heading.

## 1.45.3

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **Fix.** Food for My Level and Water for My Level keep their number in all. They kept that many of each kind before.

## 1.45.2

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **Fix.** Buy Quest Items offers Search for an item sold one at a time.
- **Fix.** When a vendor turns down part of a buy, Butler says how many you really got.
- **Fix.** Selling at a vendor no longer stays at one stack a click after one slow sale.
- **Fix.** With Sell Common Gear Drops on, your own copies stay out of Sell when the bank covers the number you keep.
- **Fix.** The Writs rule covers only real writs.
- **Fix.** Ignore Until Next Login no longer says "that's everything here" about your own jobs.
- **Fix.** A stack the game won't let go of counts as left for the next mail.
- **Fix.** Food and drink that load late no longer stay marked as short, and the upgrade search shows upgrades that load late.
- **Fix.** Gold Goals shows first and last names.
- **Fix.** Hovers show for Fill Mail, Move to Bank, Take From Bank and the row buttons.
- **Fix.** With the Right Now card on, a heading folds on the first click.
- **Fix.** The item menu goes back to its own width after a long name.
- **Fix.** Window Locations: Set Default moves the arrow back, and closing the arrow closes its step box.
- **Fix.** A number you are typing in the Keep box is saved when you click a picker.
- **Fix.** Sort goes grey when a fight starts, and comes back on Butler Bags when it ends.
- **Fix.** The Keep Across Characters box stays where you dragged it.
- **Fix.** Headings in capitals put accented and Cyrillic letters in capitals too.
- **Fix.** In the glass look, the one window reaches the bottom of the screen with Butler in it.
- **Fix.** Class training no longer marks spells as not taught after a visit to a starter trainer.
- **Fix.** Class training reads every spell at a trainer, even with the Available filter off.
- **Fix.** Class training names the nearest level with a new spell.
- **Fix.** Find a Setting leaves out Colors: when your Window Style hides it.
- **Fix.** Floating panels close the gap when the step box moves off their shelf.
- **Fix.** What's New uses the font you picked.

## 1.45.1

**This round of updates is all about making the Blackthornes addons faster and lighter on memory.** Here is what got better, along with a few fixes.

For WoW: Forever (interface 16001). Restart the game fully after updating.

- **Mailbox:** A visit uses up about 33% less memory.
- **Butler's window:** It does over 40% less work each time your gold changes.
- **Bags:** Looting with Butler Bags open takes about 20% less work.
- **Memory:** Butler was already small, and now uses about 5% less.
- **Fix.** On the Order page, you can drop a rule anywhere in the list.
- **Fix.** Clicking a rule on the Order page no longer moves it.

## 1.45.0

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **Boats and Skycutters:** Take Me There knows more rides: Stormwind Harbor to Auberdine, Menethil Harbor to Southshore and Feathermoon Stronghold to the Forgotten Coast for the Alliance, and Steamwheedle Port to Powderfuse Port for both sides. It also knows the skycutters to Zephras Isle, from Dalaran for the Alliance and from Mulgore for the Horde.
- **Fix.** The wait shown for a boat or zeppelin goes by how long the ship's round trip really takes.
- **Fix.** A trip from Orgrimmar to Undercity takes the zeppelin that goes straight there, not the one to Grom'gol.
- **Fix.** Take Me There keeps your trip and its steps while you are out at sea.

## 1.44.0

For WoW: Forever (interface 16001). Restart the game fully after updating.

- **Mail Upgrades Within:** Gear for an alt stays in your bags until they are close to the level it needs, then it goes under Mail. Pick 5 Levels, 10 Levels, 20 Levels or Any Level under Mail Upgrades to Alts on the Keep page in Settings. It starts on 10 Levels.
- **Sell Common Gear Drops:** Turn it on and white gear you loot goes under Sell, unless it is an upgrade, in an equipment set or worth at least 1 gold more at auction. It is under Junk and Crafting on the Errands page in Settings and starts off. It needs Blackthornes Equipment 2.16.0 or newer.
- **Fix.** Butler remembers every alt it already mailed an upgrade to, not just the last one.
- **Fix.** When you hold two versions of one upgrade for an alt, such as of the Bear and of the Eagle, Butler counts each on its own.

## 1.43.1

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **Fix.** Class training matches the spells trainers teach now. Death Mark, Prayer of Mending, Arcane Wrath and the new ranks of Lacerate, Ferocious Bite and Mana Tide Totem are in the list.
- **Fix.** Class training no longer lists spells the game took out, such as Binding Heal, Lava Burst, Blessing of Light and Blessing of Salvation.
- **Fix.** Class training shows the right level for Mutilate, Shred, Primal Bite, Righteous Fury and other spells whose level changed.
- **Fix.** Ranks of Immolation Trap and Touch of Weakness you already know are no longer listed to train.
- **Fix.** A spell you skip stays skipped when the game changes its ranks.

## 1.43.0

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **Keep on This Character:** What the character has in the bank counts toward the number, so fewer copies stay in your bags. Count the Bank, under Keep on Each Character on the Keep page in Settings, starts on. Turn it off to keep the whole number in your bags.

## 1.42.0

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **Take From Bank:** Butler Bank has one button that takes out everything that should leave the bank.
- **Restock:** At the bank, a Restock row has a Take button when the bank holds some of what is short.
- **Bank Alt:** You can pick a bank alt for each realm and side.
- **Butler Bags:** The search box names what it looks in on each tab, and says when nothing matches.
- **Speed:** Butler uses less memory and does less work when your bags change.
- **Fix.** Buy Quest Items no longer offers the same item again while the first ones are in the mail.
- **Fix.** The price in a Buy Quest Items row no longer sits under the Buy button.
- **Fix.** Buy Quest Items shows the price for all you need.
- **Fix.** Extra pet food stays with you when the bank alt is on another realm or side.
- **Fix.** A Pet Food rule of Bank or Sell leaves what this character's craft queue needs.
- **Fix.** Gear on the Always Bank list stays in the bank, even when it is an upgrade.
- **Fix.** The Right Now card follows the bank when Butler is already open.
- **Fix.** A restock ask ends once it is mailed, and its row names the character you asked.
- **Fix.** Right Now steps show a coin, a letter or a bank.
- **Fix.** In the glass look, Group By sits beside the search box in Butler Bags.
- **Fix.** Turning Butler Bank off at the banker gives back the game's bank, still open.
- **Fix.** The Everyone tab's hover lists each count once, always with a name.
- **Fix.** A filled mail you change before Send is saved for the character it went to, with what was in it.
- **Fix.** Bags Full says Pick Up: and Throw Away:, and fits its height to its words.
- **Fix.** In the glass look, notes that float at the top of the screen, like "You have mail that runs out in 1 day.", have a dark back.

## 1.41.4

For WoW: Forever (interface 16001). Restart the game fully after updating.

- **Look.** The marks on the round window buttons (close, fold, swap) are drawn in one matching style, and read better over a bright world.
- **Look.** Butler's marks on your bags are all filled shapes now, and easier to tell apart.
- **Look.** Butler's own bag and bank windows use the same marks.
- **Look.** Drop-down arrows, the search box, right-click menus, and lists that open and shut have new marks to match.

## 1.41.3

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **Fix.** In the glass look, money in Butler's chat lines shows coin pictures again, the same as in the other addons.

## 1.41.2

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **Fix.** In the glass look, the right-click menu on an item and the Skip a Spell menu are solid, so the window under them no longer shows through.

## 1.41.1

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **Fix.** What's New: Open in Settings only opens the window. A second click no longer closes it.

## 1.41.0

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **Disenchant on Butler Bags:** When Butler Bags groups by What To Do, a Disenchant button sits on the Disenchant heading. Each click breaks the next item in that group.
- **Keep What I Buy Back:** A new switch on the Keep page, off to start. While it is off, buying back an item Butler sold no longer marks it to keep. Turn it on to keep those items as before.

## 1.40.4

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **Fix.** In the glass look, words have a soft shadow.
- **Fix.** In the glass look, lists are a step darker, and filter and heading rows a step lighter.
- **Fix.** In the glass look, a soft light runs just inside the window's edge.

## 1.40.3

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **Fix.** Gold Goals no longer asks a paladin or warlock with their class mount to save for Apprentice Riding. It shows Journeyman Riding next.

## 1.40.2

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **Fix.** In the glass look, grey words and red numbers are easier to read.
- **Fix.** In the glass look, grey, blue and purple item names are easier to read. Shaman names take the same lighter blue.
- **Fix.** In the glass look, words on the picked row and on the row under the mouse are easier to read.

## 1.40.1

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **Fix.** Try Glass on the new look card, and the Reload buttons in Settings, reload your game again.

## 1.40.0

For WoW: Forever (interface 16001). A full restart is needed after updating.

- **Glass look:** Glass is the new default look: smoked glass with a thin gold rim and cut corners. A new save starts on it. If you already had a look, a card asks once, for all the addons, if you want to try it. Window Style in Settings has three picks: Glass, Gold Frame and Game.
- **Coins:** In the glass look, money shows as coin pictures.
- **Butler in glass:** The Butler, Bags and Bank windows show their tabs along the top, and item squares from green up get a thin edge in their color.

## 1.39.1

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **Fix.** The game's bags and bank no longer stay invisible after you close Butler's.

## 1.39.0

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **Marks on Bags:** Butler's marks also show in bag windows from other addons that let addons add a corner mark. Look for "Butler Marks" in that window's corner settings to move it or turn it off.

## 1.38.2

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **Fix.** The window no longer opens again on Butler after you leave a vendor.
- **Fix.** Forget Character also takes the character off Gold Goals and stops restock asks for it.

## 1.38.1

For WoW: Forever (interface 16001). A full restart is needed after updating.

- **Fix.** Each addon now has its own section, with its name, on the Key Bindings page.

## 1.38.0

For WoW: Forever (interface 16001). A full restart is needed after updating.

- **Blackthornes UI look:** With Blackthornes UI, buttons, switches and gems take its new look.
- **Fix.** In the Bags window with Blackthornes UI, Sort no longer covers the minimize button.
- **Fix.** With Polestar picked under Arrow:, Take Me There no longer opens a place already checked off.
- **Fix.** Class training waits for the level the trainer teaches each rank at.
- **Fix.** Each equipment set keeps its own copy of an item the sets share. Only extras can be sold.
- **Fix.** A Keep on This Character number below what Pets keeps for pet food no longer mails the food away.
- **Fix.** Set Default puts back Tooltip Lines, Sell Below and Keep at Least.
- **Fix.** Gold on its way to an alt stays counted after the alt is renamed. Gold notes go after 30 days.
- **Fix.** Forget Character in Tradeskills also clears Butler's notes for that character.

## 1.37.17

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **Fix.** Swap When Full no longer destroys an item you marked Keep while its pop-up was open.
- **Fix.** The Bags window does less work when items load and when your gold changes.
- **Fix.** Moving items to the bank stops when the bank closes.
- **Fix.** Splitting a stack for the mail checks the stack first.
- **Fix.** The game's bank takes clicks again after a fight, if Butler's bank window closed during it.
- **Fix.** Windows with buttons the game guards in a fight wait for the fight to end before they move below Blackthornes UI's bar.

## 1.37.16

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **Fix.** The game no longer closes on a Mac at login or at the bank when you have a saved gear set.

## 1.37.15

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **Fix.** With Blackthornes UI, windows stay below its bar only while the bar is along the top of the screen.

## 1.37.14

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **Fix.** Vendor prices for items the game hasn't loaded yet match the latest game update, like 50s for Golem Heart.
- **Fix.** Keep on This Character keeps its number when it sits below an alt rule on the Order page.
- **Fix.** Items going to an alt and to your bank character get their own Mail rows.
- **Fix.** A Keep Here number on the Bank Alt page saves on the list you typed it for.
- **Fix.** The trash can no longer stacks back a stack Butler just split.
- **Fix.** Set Default puts the "Arrow:" pick back.
- **Fix.** Faded game windows take no clicks.

## 1.37.13

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **Fix.** Items mailed to your disenchanter are no longer sent on to your bank character after a login or /reload.
- **Fix.** A gold top-up is no longer offered twice when you close the mailbox right after Send.
- **Fix.** Last Mailed in the name picker no longer shows a character from another realm or the other faction.
- **Fix.** With Mail Recipes to Who Can Learn Them on, spare copies of a recipe are no longer all kept.

## 1.37.12

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **Fix.** The mouse wheel no longer scrolls a window that is hidden from view.

## 1.37.11

For WoW: Forever (interface 16001). A full restart is needed after updating.

- **Small update.** Nothing changes in how you play.

## 1.37.10

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **Fix.** The Add Rule box in Settings no longer has another menu's rows drawn over it.

## 1.37.9

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **Fix.** With the Blizzard style, the picked tab no longer shows as a dark bar.
- **Fix.** Gold Goals with All Characters lists only characters on this realm and side.
- **Fix.** Characters That Get Them in Settings lists every alt on this realm and side.
- **Fix.** The Butler window keeps its border after you turn off One Window.
- **Fix.** Trips keep the right spot for where your Hearthstone lands, even after a Hearthstone into the zone you were already in.

## 1.37.8

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **Fix.** The bank window's search hint stays inside its box.
- **Fix.** With Farmer on, a middle-click on the minimap button brings back Kills & Loot, and the hover says so.

## 1.37.7

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **Fix.** With Polestar picked under Arrow:, our route lines stay off the minimap.

## 1.37.6

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **Fix.** Restock jobs no longer mail away Keep on Hand copies when some of them sit in the bank.

## 1.37.5

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **Fix.** Butler no longer mails away items that Tradeskills marks Keep on Hand on the character playing.

## 1.37.4

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **Fix.** A restock job no longer mails away what the giving character keeps.
- **Fix.** Two characters asking the same character for an item are no longer offered the same copies.
- **Fix.** Always Bank keeps an item your craft queue needs.
- **Fix.** Fill Mail checks each bag slot still holds the item before it attaches it.

## 1.37.3

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **Take Me There.** Show the Way is now Take Me There on the class trainer row and Right Now.
- **Fix.** A restock job keeps what is still owed after a short mail, instead of being dropped.
- **Fix.** A restock job no longer takes food or drink that a "Food for my level" or "Water for my level" line keeps.
- **Fix.** The Train row hover names Take Me There.

## 1.37.2

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **Fix.** The lists on the Bank Alt and Keep pages in Settings stay in place and no longer cover the settings under them.
- **Fix.** The Mail Rules list fills the width of the Bank Alt page, and its columns no longer run into each other.

## 1.37.1

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **Fix.** Recipes You Can Learn keeps one copy of a recipe and judges the spares by the usual rules.
- **Fix.** Bring Back clears a spell skipped the old way in one click.
- **Fix.** A skipped spell that is not due yet has a row to bring it back.
- **Fix.** The Show the way arrow puts itself away about 3 seconds after you arrive when TomTom or Polestar shows the way.
- **Fix.** With Polestar picked and not installed, TomTom gets the place.

## 1.37.0

For WoW: Forever (interface 16001). A full restart is needed after updating.

- **Skip a Spell.** A right-click on a Train row skips every rank of that spell, now and later. To bring one back: 1. Open Butler. 2. Click Settings. 3. Open the Gold page and find Skipped Spells:. 4. Click Bring Back on the spell.
- **Polestar.** Butler can hand its arrow to Polestar. To turn it on: 1. Open Butler. 2. Click Settings. 3. Open All Addons, then Every Arrow. 4. Pick Polestar in Arrow:. The row shows only when Polestar is installed.
- **Arrow.** The Show the way arrow shows "You're there" for about 3 seconds after you arrive, then puts itself away with its map marker.

## 1.36.2

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **Fix.** On a controller, the mailbox no longer stops jump and interact after Butler sends mail.
- **Fix.** The lists in Settings scroll all the way down.

## 1.36.1

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **Fix.** Butler keeps a recipe that you or a character on your realm and side can learn, even while the skill is too low, instead of telling you to sell it.

## 1.36.0

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **Quest Items on the Order page.** Quest Items is a rule you can drag up or down like the others. To move it: 1. Open Butler. 2. Click Settings. 3. Open the Order page. 4. Drag Quest Items.

## 1.35.0

For WoW: Forever (interface 16001). A full restart is needed after updating.

- **One Settings window.** Settings for all five Blackthornes addons open in one window. To open it: 1. Open Butler. 2. Click Settings. All Addons and Butler are in the left column. Butler's pages are Errands, Keep, Order, Bank Alt, Gold and Panels.
- **Bronze Plate buttons.** Buttons are dark metal plates with gold words. The main button is bronze.
- **Butler Beside Item Name.** Butler's answer can sit on the first line of an item tooltip, beside the item's name. It starts off. To turn it on: 1. Open Butler. 2. Click Settings. 3. Open the Tooltips page. 4. Switch on Butler Beside Item Name:.
- **Keep lock.** Items you marked Keep wear a small gold lock on the bags when Marks on Bags is on.
- **See-through step box.** The grey lines in the step box are light parchment.
- **Plainer screens.** Bags, Bank, Right Now, Set Up Butler, Keep in Your Bags, the mail picker and Rule Order show fewer extra lines.
- **What's New and About.** Both windows have a cleaner top, and Show After Updates and Motion are switches.
- **Fix.** Items mailed to your disenchanter stay under Disenchant there. Butler no longer tells you to mail them on to the bank alt.
- **Fix.** Long character names no longer cover the professions on Characters That Get Them and Mail Upgrades to Alts.
## 1.34.0

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **Clear a job.** Right-click a job to take a craft off the queue, forget a mail or clear another character's queue. The first click arms a red Confirm and the second does it. It needs the new Tradeskills.
- **Fix.** Gold goals show your Cooking and First Aid ranks.
- **Fix.** The job menu offers Forget This Mail and Clear Their Queue only when there is something to clear.

## 1.33.3

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **Fix.** On the Send Mail page, the Pick button covers the whole word Postage: and not half of it.

## 1.33.2

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **Off Spec gear.** Pieces of your Off Spec outfit no longer show as Look at It. Butler keeps them.

## 1.33.1

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **Windows.** Windows no longer have the pointed name plate on top. The name sits in the top left corner.

## 1.33.0

For WoW: Forever (interface 16001). A full restart is needed after updating.

- **Steady routes.** The arrow keeps the way you are on unless a new way saves a tenth of the trip or 30 seconds.
- **Tram.** Trips take the Deeprun Tram between Stormwind and Ironforge once you have ridden it. The step says Take the tram to NAME and Get on at the NAME station.
- **Teleports.** Trips can start with a Mage or Druid teleport you know, when you carry its rune and it is ready. The step says Cast SPELL.
- **Walk Around Danger.** Walks go around zones far above your level and the other side's towns. The step says Goes around ZONE.
- **Lead Me to My Body.** When you die, the arrow points to your body and shows how far.
- **Trail on Minimap.** Gold dots on the minimap show the walk ahead.
- **Boat and zeppelin waits.** After your first ride on a boat or zeppelin, the step says when the next one leaves. Trips pick the one that comes soonest.
- **Learned paths.** Walks over a zone line follow the roads and tunnels you have walked. The step says Along the road to NAME or Through the tunnel at NAME.
- **To change them.** 1. Open Butler. 2. Click Settings. 3. Open the Gold page. 4. Find Use Teleports:, Walk Around Danger:, Trail on Minimap: and Lead Me to My Body: next to Guide Me:. All four start on.
- **Fix.** The one window stays on screen when a page makes it taller, and after a change of screen size or UI scale.

## 1.32.1

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **Fix.** Take from bank brings enough when your own queued craft and another character's job want the same item.
- **Fix.** Set Default no longer turns Keep Kept Items Out of Crafts back on.

## 1.32.0

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **Keep Kept Items Out of Crafts.** Take from bank leaves the items you keep on a character in the bank, so your crafts skip them. To turn it on: 1. Open Butler. 2. Click Settings. 3. Open the Keep page. 4. Under Keep on Each Character, switch on Keep Kept Items Out of Crafts:. It starts off.
- **Waiting words.** The Wait tag on a Sell row reads "Auction usually X, now Y".

## 1.31.2

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **Fix.** TomTom clearing Butler's waypoint as you reach the trainer no longer brings up Butler's dial in its place.
- **Fix.** Clearing Butler's waypoint from TomTom's arrow puts the arrow away for good, even after a reload or a dungeon.
- **Fix.** Opening the trainer the arrow points at puts the arrow away wherever you stand.
- **Fix.** A newer Blackthornes arrow puts Butler's arrow away for good once it has shown.

## 1.31.1

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **Fix.** Taking Butler's Show Me the Way waypoint off TomTom puts the arrow away for good. It no longer comes back as the dial.
- **Fix.** Closing the arrow with the red X also takes off the gold map marker.

## 1.31.0

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **Take from bank.** Take from bank now brings the items you keep for your own crafts.
- **Settings switches.** Every check box on the Settings pages is now a switch, and short lists show each choice side by side. Click anywhere on a row to flip its switch. Your settings stay as they were.

## 1.30.0

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **Blue colors.** The Colors row on the All Addons page has a third pick, Blue, the cool blue look from before. To turn it on: 1. Open the addon. 2. Click Settings. 3. Open the All Addons page. 4. Click Colors until it reads Blue. 5. Type `/reload`. To go back, pick Warm or Darker the same way.

## 1.29.1

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **Fix.** A bind-on-equip piece you wore and put back no longer keeps saying Mail or Auction after it turns soulbound.
- **Fix.** Fill Mail takes the version of an item Butler said to mail, not the version you keep.
- **Fix.** Mail rules no longer send to your characters on another realm or side.
- **Fix.** Alt + right-click opens Butler's menu in the Butler Bank.
- **Fix.** Take from bank leaves what you keep on this character.
- **Fix.** A fold gem on a window set to a round button no longer reads "Expand this window" at the wrong time.
- **Fix.** The vendor window sits under the stack split pop-up and other buy pop-ups.

## 1.29.0

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **Sort button on the bank.** The Butler Bank has a Sort button at the top right of its window. It sorts your bank, and does nothing in a fight. To turn it on: 1. Open Butler. 2. Click Settings. 3. On the General page, under Bags, tick Butler Bank:. 4. At a banker, set Group By: to One Grid. Butler Bank is off unless ticked.
- **Backup set pieces stay.** Butler keeps the pieces of Equipment's backup weapon set. It no longer suggests selling, auctioning, disenchanting or mailing them, and a piece wears blue crossed swords in your bags. To turn it on: 1. Open Equipment. 2. Click Settings. 3. On the Gear page, tick Backup Weapon Set:. It is off unless ticked.

## 1.28.0

For WoW: Forever (interface 16001). `/reload` is enough after updating. Tradeskills needs a full restart, so restart the game once for both.

- **Send Level Up Materials to Alts.** Fill Mail sends each alt what its Road to 300 still needs, minus what it already has. The mail says what it is for. A stack past the need sells as usual. To turn it on: 1. Open Butler. 2. Click Settings. 3. On the Keep page, tick Send Level Up Materials to Alts:. It is off unless ticked.
- **Mail Recipes to Who Can Learn Them.** A recipe nobody on your account knows goes to the alt with that profession, one copy only. To turn it on: 1. Open Butler. 2. Click Settings. 3. On the Errands page, under Mail and Bank, tick Mail Recipes to Who Can Learn Them:. It is off unless ticked.
- **Characters That Get Them.** One tick list of your characters on this realm and side. Untick a character to leave them out of both mails above. To use it: 1. Open Butler. 2. Click Settings. 3. On the Keep page, untick a character under Characters That Get Them:.
- **Upgrade mail list.** One tick list replaces the Character: drop-down, the Mail Them Upgrades: box and the Items Held Back: button. Untick a character to mail them no upgrades, or click Undo to bring back one held item. To use it: 1. Open Butler. 2. Click Settings. 3. On the Keep page, find Upgrades for Your Characters.

## 1.27.1

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **Quest items.** Butler knows the items for 33 more quests, most of them Forever's own, so it can find them on the auction house.

## 1.27.0

For WoW: Forever (interface 16001). A full restart is needed after updating.

- **Right Now.** A card at the top of the Butler window shows what to do next.
- **Calmer rows.** Each row is one line, greys are folded and sold rows slide out.
- **Butler Bank.** At a banker the bank opens in the Butler Bags style with a search, Group By and Take for Crafts. Turn it on with Butler Bank under Bags on the General page. It is off unless ticked and needs Use Butler Bags.
- **Restock list.** It lists your bank, other characters, crafts and the auction house, and keeps items in your bags topped up at a vendor.
- **Search.** All Characters, Your Bags and the Bags window take words such as gear, boe, quest, food, grey, upgrade, worn, on auction, over 1g and level 30 to 40.
- **Quick marks.** Mark a bag item in one click or one key. Keep For Now keeps an item until logout. The marks bar shows from the Quick Marks Bar key, which has no key until you set one.
- **Set Up Butler.** New accounts see a card with three choices: bank alt, disenchanter and where Butler shows up.
- **Quest Items.** A Quest Items group, one rule for a kind of item and a Bags button.
- **Auction Only If It Pays.** A drop-down on the Selling page sets how much more than the vendor the auction house must pay before Butler says Auction. It starts at 0.
- **Look.** The All Addons page has Font, Colors and Fold Gem rows, picked once for all five addons.
- **Tooltips.** Lines that show only while Shift is held go at the bottom of the block.
- **Fix.** The game no longer hangs when the mouse rests on a row with its reason open.
- **Fix.** The mailbox name picker no longer lags.
- **Fix.** A spare copy of gear is judged on its own while the equipment set's copy is worn.
- **Fix.** Rows show an item's name when its bag link comes with none.
- **Fix.** The minimap button stays where a button drawer puts it.

## 1.26.6

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- Various bug fixes for Butler.

## 1.26.5

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- Various bug fixes for Butler.

## 1.26.4

For WoW: Forever (interface 16001). A full restart is needed after updating.

- The guide arrow is now a slim bar that takes less room.
- Opening containers like clams no longer stutters while Butler Bags is open.

## 1.26.3

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **Wait.** Butler Says Wait uses the new price after a scan.
- **Characters.** Characters from another server are not listed with yours.

## 1.26.2

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- Various bug fixes for Butler.

## 1.26.1

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- Various bug fixes for Butler.

## 1.26.0

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **Restore Defaults.** The All Addons page in Settings has a Set Default button under Window Locations. After you click Confirm, it puts this addon's settings back to how they started.

## 1.25.3

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **Swap When Full.** It no longer offers loot that is locked, and it no longer misses quest items.
- **Mailbox.** Inbox tooltips are no longer blank.

## 1.25.2

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **Item marks.** Marks like Always mail, Store in bank and Always auction are kept for each character. A mark on one character no longer changes the mark on another.


## 1.25.1

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **Bags window.** Bag names show again, and the tabs no longer overlap in a fight.

## 1.25.0

For WoW: Forever (interface 16001). A full restart is needed after updating.

- **Round button.** The gold gem on a window's title bar folds the window into a round button with the Butler badge, on the window's top right corner. Click it to open the window. Drag it where you like. It stays a button after `/reload`.
- **Mail without Tradeskills.** Butler fills mail for your bank alts and lists your characters when Tradeskills is not loaded.
- **One Window.** Folding the One Window no longer shuts it for good. It opens full from its button.

## 1.24.0

For WoW: Forever (interface 16001). A full restart is needed after updating.

- **Warm look.** Panels and rows are warm brown-black, with yellow column headings.
- **Window key.** Key Bindings has a new "Open or close the window" line for Butler.
- **Item rows.** Shift-click an item row to link it in an open chat box. Ctrl-click tries gear on.
- **Tooltips.** Item tooltip lines sit in one tidy block.

## 1.23.0

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **Butler Bar.** A gold Buy button sits left of Sell when the vendor sells what the craft queue needs. It shows with the Butler Bar: box on the Errands page of Settings.
- **Bags.** The rarity glow and item level grow with Item Size, and Butler Bags open full in a fight.

## 1.22.1

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **Saved realm.** Each character keeps its own saved realm.

## 1.22.0

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **Pet food.** When Food to Keep is on in Pets, Butler mails the extra pet food to your bank alt.

## 1.21.1

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **Trip line.** The trip line and stop dots now draw on the world map.
- **Jobs.** Jobs puts the craft that frees the most bag space first.
- **Reset.** Reset confirm also clears Always auction and Always disenchant.

## 1.21.0

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **One Window switch.** Every Blackthornes window has a gold gem on its title bar. It swaps between the one window and each addon's own windows.

## 1.20.0

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **Who Has It.** When only you have an item, the tooltip says "You have" and the count.
- **Vendor Price.** Tooltips show what vendors pay for one, and for the whole stack when you hold Shift. Find it in Settings > Tooltips.

## 1.19.2

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **Window height.** Butler no longer grows past the bottom of the screen with long lists.

## 1.19.1

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **Settings pages.** The Keep Across Characters list is back on the Keep page, and the page names no longer run over each other.
- **Window width.** Butler no longer makes the one window wider than it needs.

## 1.19.0

For WoW: Forever (interface 16001). `/reload` is not enough: files were added and the key list changed, so close the game fully and start it again after updating.

- **Butler Bags key.** A new Butler Bags key on the game's Key Bindings page opens and closes Butler's bag window. It works whether Use Butler Bags is on or off.
- **Keep Level Up Materials.** A new Keep Level Up Materials: box on the Keep page of Settings keeps the materials your Level Up list still uses under Keep, in every profession. It starts off.
- **Store in Bank.** A new Store in Bank: row on the Bank Alt page of Settings puts the kinds you tick away on your bank alt. It starts off.
- **Recipe wishlist.** At a vendor or trainer that teaches a recipe you starred on your wishlist, Butler shows a row for it with Buy or Learn.
- **Blackthornes button for addon bars.** If you already use an addon bar, Blackthornes now puts one button on it. Left-click opens the menu and right-click opens the All Addons page of Settings.
- **Settings pages in one order.** Every Blackthornes addon now lists its Settings pages the same way. Tooltips is on its own page.
- **Butler at a vendor.** At a vendor the one window opens on Butler, then goes back to the addon you had open when you leave.
- Various bug fixes for Butler.

## 1.18.1

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **Window spot.** The one window stays where you drag it.

## 1.18.0

For WoW: Forever (interface 16001). `/reload` is not enough: files were added, so close the game fully and start it again after updating.

- **Butler Bar.** A new Butler Bar: box on the Errands page of Settings (also `/bbutler bar`) puts a slim bar under the vendor, mailbox and bank windows with the Sell, Fill Mail and bank buttons. Open brings up the Butler window. It starts off.
- **Marks on Bags.** A new Marks on Bags box beside Bag Helpers on the General page of Settings paints Butler's marks on the game's own bag squares. It starts off.
- **Keep page.** Settings has a Keep page, and one Open Butler At row.
- **Small boxes.** Buy More, Bags Full and Keep Across Characters line up. Each can be dragged and keeps its spot, and one that would open on top of another opens beside it.
- **All Addons page.** The settings every Blackthornes addon shares (Window Style, Text Size, Effects, Mute All Sounds, Combine Addon Buttons, One Window, Window Spots, Sister Addons and What's New) now sit on one All Addons page, behind the gear on the one window's rail. The two What's New boxes became one After Updates: drop-down. Nothing was renamed and your choices carry over.
- **One window docks in more places.** It sits on the free side of the game's window, shrinks only a little when there is no room, and lets you resize it by hand with the grip. Each addon keeps its own height when you switch between them.
- **Shared shelves.** Small pieces you never dragged, such as arrows, bars and cards, line up on a top or right shelf instead of starting on one spot.
- **More docking places.** The one window also docks at the bank, stable, character sheet and profession window.
- **Fixes.** Fixed the item menu checking its typing on every frame. Butler gives window height back when the gold goals shrink.

## 1.17.1

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **Fixes.** The Butler window stays on the screen, and the gold goals scroll when the window is tall.

## 1.17.0

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **Reset This Item.** The right-click menu has a new Reset This Item line on every item. Click it, then click Confirm, and Butler forgets every choice you made for that item and decides for it again. Other items and your settings stay as they are.
- **Bags in a fight.** Butler Bags now opens and closes in combat.
- **Fixes.** The Tradeskills lists box on the Lists page reads your lists fresh each time.

## 1.16.1

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **Keyring with Butler Bags.** The keyring now opens and shows when Butler Bags is on.

## 1.16.0

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **Why an item waits.** A row Butler says to wait on now shows why, in amber, such as "Costs more to make" or "Usually 5g, now 3g". Hover it for the costs and prices. A new Sell Anyway button, also first in the right-click menu, sells it when you disagree.
- **Craft Details.** A new Craft Details box under Tooltips on the General page (starts off) names the product and the materials on a Craft row's tooltip.
- **Mail reason.** The tooltip now says why an item is going to be mailed, under Butler's mail line.
- **Fixes.** Show the way skips class trainers that don't teach your level. Swap When Full has a hover in Settings that says nothing goes until you click Swap.

## 1.15.1

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **Right-click menu.** The right-click menu now grows to fit every row.

## 1.15.0

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **Window Spots.** Windows now remember where you drag them, and the one window remembers its spot beside each game window it docks to (the auction house, mailbox, vendor and trainer). Every window stays on screen. A new Window Spots: Set Default row on the General page (or `/bbutler windows reset`) puts every Blackthornes window back where it started. Sizes, settings and data stay as they are.

## 1.14.0

For WoW: Forever (interface 16001). A full restart is needed after updating, because a file was added.

- **Always Auction.** The right-click menu has a new Always Auction choice, under Always Sell. An item on that list goes under Auction even when a vendor pays more. The list is on the Order page of Settings.
- **Mail to anyone.** Always Mail To now takes any name. Pick from your characters, Other Players (names you typed before) or Type a Name.
- **Mail Rules.** The Bank Alt page of Settings has a Mail Rules list of every mail rule. Click one to change who gets it, or right-click to change or remove it. Add Rule makes a new one.
- **Mute All Sounds.** A new Mute All Sounds: row under Effects on the General page (or `/bbutler mute on|off`) quiets every sound from every Blackthornes addon at once. It starts off.
- **Deutsch.** The new words are in Deutsch, and in Simplified Chinese, French, Spanish and Russian.

## 1.13.0

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **Alt + right-click in the Bags window.** Alt + right-click an item square to open Butler's item menu, the same one a row opens in the Butler window. A small hint at the bottom of the window says how. Turn the window on with "Use Butler Bags:" on the General page of Settings.
- **Auction rows show what you get.** An Auction row now shows the real auction price, and today's price when it is higher, then about what you get after the auction cut and the deposit.
- **Confirm buttons say Confirm.** The second click on a two-click button now reads Confirm.
- **Deutsch.** The new words are in Deutsch, and in Simplified Chinese, French, Spanish and Russian.


## 1.12.0

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **Clear Items on the jobs menu.** Right-click a character's jobs line and pick Clear Items to forget that character's saved bags, bank, mail and gold, so old counts stop sending you there. It asks you to click again first. Gold notes also drop once the gold is taken.
- **Full Stacks Only for all mail.** With Full Stacks Only: ticked, a short stack on your Always mail list, or one Butler learned to mail, waits in your bags until it is a full stack, whoever it goes to.

## 1.11.1

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **Name Picker and Mail Contents start off.** Name Picker: and Mail Contents: on the Errands page now start unticked, like Mail Running Out. Tick them there to use them. If you already ticked one, it stays on.

## 1.11.0

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **Bank tab remembers your bank.** The Bags window's Bank tab now keeps a copy of each character's bank while the bank is open, and shows it after you walk away. With Tradeskills, it uses whichever copy is newer.
- **Quest items that trade.** A quest item no open quest needs, that you can sell or mail, now follows your lists, the bank alt, mail and auction like any other item. Quest items you still need, bound ones and ones that start a quest stay kept.
- **Skill point greens.** Butler now breaks a green for a sure Enchanting point only while selling it pays at most twice what breaking it gives. Past that, it goes to its best price. Always Disenchant still lifts the limit.

## 1.10.0

For WoW: Forever (interface 16001). Files were added and the TOC changed, so quit the game and start it again after updating.

- **Mail Running Out.** A new Mail Running Out: row under MAILBOX on the Errands page (or the Errands page's tick box). Ticked, Butler warns when a character's mail will run out in 3 days or less, puts that character first in your jobs, and says so at login. It starts unticked.
- **Name Picker.** A small Pick button sits beside the To box on the Send Mail page. It lists the last name you mailed and your own characters, and a click fills the box. Name Picker: under MAIL AND BANK on the Errands page. It starts on.
- **Mail Contents.** Hover a mail in your inbox to see what is in it: the items, the gold, what they are worth and when it runs out. Mail Contents: under MAILBOX on the Errands page. It starts on.
- **Soulbound gear your class can never wear.** Butler now puts it under Sell when a vendor pays more than breaking it would, instead of leaving it under Look at it. Needs Equipment and Tradeskills.

## 1.9.0

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **Each kind to its own character.** On the Bank Alt page, under WHAT GOES THERE, a drop-down beside each kind sends it to the bank alt, one of your characters, or a name you type. The row then says who it goes to, like Ore, bars and stone, for NAME.
- **Auction Items to the bank alt.** Cheap stacks now go too. Postage is paid once a mail, so each stack only needs to be worth its share, about 3c.
- **Shift tooltips.** Holding Shift over a tooltip no longer throws a Lua error.

## 1.8.0

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **By Bag in the Bags window.** Group By has a fourth choice, By Bag. It shows one section for each bag, with the bag's name and how many slots are free, and every slot in order.

## 1.7.2

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **Always Mail and Full Stacks Only.** Items on your Always Mail list now wait for a full stack when the bank alt has Full Stacks Only ticked. Keep lines now say so.

## 1.7.1

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **Swap When Full.** With full bags and two stacks that fit in one slot, the swap popup no longer offers to destroy your cheapest item. Stack them first and nothing is lost. Once there is nothing left to stack, it works as before.

## 1.7.0

For WoW: Forever (interface 16001). A full restart is needed after updating (the game has to load new files).

- **Keep Across Characters.** Keep a number of an item across all your characters on this realm and side, bank included. Right-click an item and pick Keep Across Characters, or use Settings, Errands, under KEEP ACROSS CHARACTERS. Anything past that number follows the usual rules.

## 1.6.1

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **Throw Away button.** The Throw Away button is gone. Butler never throws anything away on its own now.
- **Swap When Full.** When the game marks loot as a quest item, Butler always offers to swap for it, even if other loot is worth more. It swaps out the cheapest thing it can.
- **Swap When Full.** Swap never throws away a quest item.

## 1.6.0

For WoW: Forever (interface 16001). A full restart is needed after updating, because files were added.

- **Throw Away button.** When your bags are full, a gold button under your bags names the item worth the least. Click it, then Click Again, and that item is thrown away. Green or better items are only picked up, and the game asks first. Turn it on in Settings, on the General page, under BUTLER: Throw Away Button:. It starts off.

## 1.5.4

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **Realms.** Characters on your second account now count as this realm in All Characters and class training.

## 1.5.3

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **Bags window.** The box that asks how many to split now shows over it.

## 1.5.2

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **One Window.** It keeps its size when it docks while folded.

## 1.5.1

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **Full Stacks Only.** It no longer mails short stacks to your bank alt.

## 1.5.0

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **Full Stacks Only.** A new tick box on the Bank Alt page, under WHAT GOES THERE. Ticked, Butler only mails full stacks to your bank alt and leaves smaller ones in your bags. Off unless ticked. Deutsch, French, Spanish, Russian and Simplified Chinese included.

## 1.4.3

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- Various bug fixes for Butler.

## 1.4.2

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **Bags window:** The Bags window always shows your empty slots, so the Empty Slots tick box is gone.
- **Bug fixes:** Various bug fixes for Butler.

## 1.4.1

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **Settings:** Settings in the one window now fit all their text, also with descriptions turned on.

## 1.4.0

For WoW: Forever (interface 16001). Files were added, so restart the game fully after updating (`/reload` is not enough).

- **One Window:** Stays beside the auction house, and Settings drop-down lists stay on top. Turn it off with One Window on the General page.
- **Item marks:** Verdict marks sit on the group headings, and item icons get a soft ring for their quality and a count in the corner.
- **Bug fixes:** Various bug fixes for Butler.

## 1.3.0

For WoW: Forever (interface 16001). Files were added, so restart the game fully after updating (`/reload` is not enough).

- **One Window:** All your Blackthornes addons share one window. A strip down the left has a button for each addon you have, and the tabs of the one you pick sit beside it. At the auction house, mailbox, vendor and trainer it sits next to the game's window, and it goes back when you close that one. Turn it off with One Window on the General page.
- **Bug fixes:** Various bug fixes for Butler.

## 1.2.0

For WoW: Forever (interface 16001). Files were added, so restart the game fully after updating (`/reload` is not enough).

- **Settings:** The General page now holds how the windows look. Effects is new there.
- **Bags window:** The Bags, Bank and Everyone tabs hang below the window, like the other Blackthornes windows.
- **Bug fixes:** Various bug fixes for Butler.

## 1.1.0

For WoW: Forever (interface 16001). Files were added, so restart the game fully after updating (`/reload` is not enough).

- **Minimap button:** One minimap button now covers every Blackthornes addon you have. Click it to pick one. Turn it off with Combine Addon Buttons on the General page.
- **Swap When Full:** Swap When Full offers to swap your cheapest item for better loot when your bags are full. It is off until you tick Swap When Full on the General page.
- **Bug fixes:** several bug fixes for rows that cut off long notes.

## 1.0.1

For WoW: Forever (interface 16001). Files were added and the TOC changed, so
restart the game fully after updating (`/reload` is not enough).

- **Tabs:** the window has tabs for Your Bags, All Characters and Settings. Settings is the last tab, at the bottom right.
- **UI:** various UI improvements.

## 1.0.0

For WoW: Forever (interface 16001). Files were added and the TOC changed, so
restart the game fully after updating (`/reload` is not enough).

- **Characters:** Butler counts only characters on your realm and side.
- **Bags window:** the foot shows this character's gold beside everyone's.
- **Arrow Size:** pick 50%, 75% or 100% for the guide arrow.
- **Fold gem:** a small gem beside the close button folds a window down to its title and opens it again.
- **Settings:** word choices are drop-downs.

## 0.18.0

For WoW: Forever (interface 16001). Files were added and the TOC changed, so
restart the game fully after updating (`/reload` is not enough).

- **Profession Leveling:** a group under Jobs shows the next skill point for each profession. Turn it on with Cheapest Skill-Up on the Gold page of Settings.
- **Gold Goals:** each profession gets its own goal. A goal names its recipes, and a click shows the way to the trainer.
- **Bank Alt:** Auction Items sends what would go to the auction house to your bank alt. It's on the Bank Alt page.
- **Vendor Price:** an item's tooltip says what a vendor charges for it. It's on the General page.
- **Class training:** spells you skip leave the plan.
- **Bug fixes:** Disenchant Greens Here leaves greens that sell for more, Sell checks batch selling by itself, and several bug fixes for the Gold page.

## 0.17.0

For WoW: Forever (interface 16001). No files were added, so `/reload` is enough after updating.

- **Butler Bags:** a new Empty Slots box sits next to Sort. Each way of grouping remembers its own choice. The free space count is bigger too, on the window and on the backpack button.

## 0.16.0

For WoW: Forever (interface 16001). Files were added and the TOC changed, so
restart the game fully after updating (`/reload` is not enough).

- **Butler Bags:** a new replacement bag feature, off by default. Turn it on under Bags on the General page of Settings. Group by what to do, by item type or as one grid, search, and sort. Special bags sit on their own rows with One Grid.
- **Craft When It Pays More:** puts a craft that earns more than selling under Craft, with a Queue button. It's on the Selling page.
- **Cheapest Skill-Up:** shows your next skill point in Jobs, with a Queue button. It's on the Gold page.
- **Your Tradeskills lists:** each list can mail to a character and keep a number on each one. It's on the Lists page.
- **Bug fixes:** several bug fixes for class training and Jobs order.

## 0.15.0

For WoW: Forever (interface 16001). Files were added and the TOC changed, so
restart the game fully after updating (`/reload` is not enough).

- **Tooltips:** Who Has It and Butler on Tooltips can each be Off, Shift or Always. The choices are on the General page.
- **Jobs:** right-click a character's jobs to ignore them until that character next logs in.
- **Bug fixes:** class training lists only characters on your realm and side.

## 0.14.0

For WoW: Forever (interface 16001). Files were added and the TOC changed, so
restart the game fully after updating (`/reload` is not enough).

- **Languages:** on a Simplified Chinese, French, Spanish or Russian client, Butler's own words are in that language.
- **Always mail:** an item you set to always mail follows the usual rules once it is on the character it is mailed to.

## 0.13.0

For WoW: Forever (interface 16001). Files were added and the TOC changed, so
restart the game fully after updating (`/reload` is not enough).

- **Keep on each character:** right-click an item to keep a number of it on the
  character you are playing, or Keep All. Settings, Errands page, lists them.
- **Quest items:** Buy Quest Items on the Selling page adds a Buy row at the
  auction house for what your open quests need. Off until you tick it.
- **Vendors:** a Buy row shows at any vendor that has something your craft
  queue needs.
- **Upgrades:** only as many copies as a character can wear are kept. The spares
  go to the auction house.
- **Rarity colors:** item names use their rarity color in jobs, lists and
  tooltips.

## 0.12.1

For WoW: Forever (interface 16001). `/reload` is enough after updating.


## 0.12.0

For WoW: Forever (interface 16001). A file was added and the TOC changed, so
restart the game fully after updating (`/reload` is not enough).

- **Order:** Settings has an ORDER page that lists every rule Butler asks, in
  order. Drag a rule to a new place or turn it off. Set Default and Undo Move
  put things back.
- **Always mail:** an item on an Always mail list stays with you when it is an
  upgrade you can wear now.

## 0.11.0

For WoW: Forever (interface 16001). `/reload` is enough after updating.

- **Bank alt:** type the name of a character on your other account.
- **Disenchanting:** a green goes to your disenchanter, or to levelling
  Enchanting, only when breaking it pays at least what selling would.
  "Always Disenchant:" (Selling page, off until ticked) sends it anyway.
- **Trash can:** two short stacks of one item that fit in one slot come
  first, and a click joins them. A trade good counts as 1.5 times its worth,
  so close calls go to junk.

## 0.10.0

For WoW: Forever (interface 16001). `/reload` is enough.

- **Craft:** the Craft button opens the profession window first when it is
  closed, and the next click crafts.
- **Bag space:** crafts that free the most bag space come first, when
  Tradeskills' option for it is on.
- **Random suffixes:** your copy of suffix gear is priced by its own suffix.

## 0.9.0

For WoW: Forever (interface 16001). Files were added and the TOC changed, so
restart the game fully after updating (`/reload` is not enough).

- **Buy more:** Shift-click an item at a vendor and a box comes up beside
  the vendor window. Type how many, up to 9999, and it shows the price and
  says when your bags, gold or the vendor's stock allow fewer. Nothing is
  spent until you click Buy. It buys a stack at a time, with a Stop button,
  and stops if your bags fill, your gold runs out, the vendor sells out or a
  fight starts. "Buy more" in Settings, on unless unticked, and
  `/bbutler buy 200 water`.
- **Disenchant greens here:** with this ticked, every green the character
  set as your disenchanter can break goes under Disenchant, whatever it
  would sell for. Off unless ticked. Selling page, DISENCHANTING, and
  `/bbutler greens`. Needs the Tradeskills update.
- **Alt crafts:** materials another character's queued crafts need now go
  under Mail first, even when they are on your Always sell list, kept by a
  habit Butler learned, or something no vendor buys.
- Several bug fixes for the Disenchant button, Butler's buttons in front of
  the window and gold top-ups.

## 0.8.0

For WoW: Forever (interface 16001). A file was added and the TOC changed, so
restart the game fully after updating (`/reload` is not enough).

- **Bank alt:** pick one of your characters and tick the kinds of items to
  send it: cloth, leather, ore and stone, herbs, meat, elemental, enchanting
  materials, other trade goods, and green or better gear that binds when
  worn. With Tradeskills, everything on one of your shopping lists can go
  too. You choose where it sits in Butler's order: before selling, before a
  vendor, or only for what is left. The items show under Mail, so Fill mail
  sends them. A BANK ALT page in Settings and `/bbutler bankalt`.

## 0.7.0

For WoW: Forever (interface 16001). Files were added, so restart the game
fully after updating (`/reload` is not enough).

- **Items for your quests:** every item an open quest collects is kept, even
  on the Always sell list. Jobs leads with a "For your quests" line naming
  what is still to find and trade. At the auction house, with Tradeskills
  loaded, it has a Search button that looks them all up. "Items for your
  quests" on the Selling page and `/bbutler quests [on|off]`.
- **Buy from a vendor:** at a vendor the step says what it has for your
  crafts and what that costs, with a Buy button.
- **Always mail:** it holds back what your own queued crafts need and mails
  only the rest.
- **Always sell:** it keeps what a Farmer goal or your craft queue still
  needs.
- **Mail lines:** a mail of materials says what they are for.
- **Bug fixes:** several fixes for Jobs, Train all, gold goals, gold top-ups,
  the trash can, the tooltip line, bag search and `/bbutler goals`.

## 0.6.0

For WoW: Forever (interface 16001). Files were added, so restart fully
after updating; `/reload` is not enough.

- **Class spells to train:** the Jobs list leads with "Train N new spells".
  At a class trainer, Train all learns what your gold pays for, one spell
  at a time; anywhere else, Show the way points to the trainer (through
  TomTom when it is installed). Spells for the next level, and the other
  characters' training, wait in a Later group near the bottom. The window
  comes up by itself at a class trainer when something can be trained, and
  the gold fund keeps back what your spells cost. Turn it off with "Class
  training" on the Gold page or `/bbutler training off`.
- **Gold goals:** at the bottom of the window, your gold is split across
  class spells, profession training and riding, with a bar for each: ready,
  saving, or levels away. All characters shows the same for every
  character. Turn it off with "Gold goals" on the Gold page or `/bbutler
  goals off`.
- **Trash can:** when your bags are full, a small gold can sits on the
  item worth the least among the things Butler would sell, auction or
  disenchant. A click picks the item up; drop it outside your bags, where
  the game asks first. Butler never deletes anything. Turn it off with
  "Trash can when full" on the General page or `/bbutler trash`.
- **Butler on item tooltips:** the last line of the tooltip of an item in
  your bags says what Butler would do with it, such as "Butler: Sell", with
  what one is worth on the right. Turn it off with "Butler on tooltips" on
  the General page or `/bbutler tooltip`.
- **Free bag space:** the number on the backpack now shows when the game's
  own number there is something else, such as a hunter's ammo count. The
  ammo bag shows its ammo count.
- **Jobs in a better order:** mail waiting for a character goes first on its
  line. After that come the materials to buy from a vendor, then those to
  buy at the auction house or gather, then parts that other crafts need,
  then the crafts. A craft in a druid's form or a shaman's Ghost Wolf
  shows a Leave form button first.
- **Level Enchanting with your own greens:** a green you didn't craft that
  breaks into a material your Enchanting still lacks goes under
  Disenchant, with the recipe that needs it, until you have enough.
- **Bank upgrades:** at the bank, Take from bank also brings out gear
  Equipment calls an upgrade for you.
- **Wait for a better price:** items to auction fold away into a Wait group
  while the auction house pays well under their usual price, or while
  Tradeskills would refuse to list them at a loss.
- **Mail overflow:** what didn't fit in one mail (12 stacks) is filled into
  the next mail to the same character, cheap materials first.
- **Always sell and upgrades:** an item on your Always sell list that is
  an upgrade you can wear now shows under Look at it instead, and goes back
  to Sell once it is no upgrade.
- **About page:** Settings has an About page with the version, the Discord
  invite, how to report a bug and the other Blackthornes addons. Addons can
  also show one-time cards in What's New.

## 0.5.0

For WoW: Forever (interface 16001). No files were added, so `/reload` is
enough after updating.

- **Search Your bags:** the same search box as All characters. Typing
  shows only the items whose name or item ID matches, under their group
  headings, even folded ones.
- **Equipment sets are kept:** anything in one of your equipment sets
  shows under Keep ("In your Tank equipment set") before any other rule,
  so nothing sells, mails or breaks it.
- **Mailing upgrades to your characters is off unless ticked:** tick "Mail
  upgrades to your characters" under Upgrades for your characters on the
  Selling page, or type `/bbutler altupgrades`, to have that gear go under
  Mail again.
- **Fill mail:** puts in every item a Jobs mail line names, and an alt's
  queued craft now beats a Farmer goal here, so herbs it needs get mailed.
  Items bought to disenchant are never offered as upgrades for an alt.
- **Scroll bar:** dragging it now moves the list the same way, and a click
  above or below the thumb jumps there.
- **Settings:** the Window style box on the General page fits its words,
  and its Reload button sits under it.

## 0.4.0

For WoW: Forever (interface 16001). No files were added, so `/reload` is
enough after updating.

- **Buttons on their lines:** at a mailbox each character gets a Fill mail
  button on the first line that mails them (a Jobs mail step, a gold
  top-up or a Mail row), with the row's worth on its tooltip so the note
  keeps its full width. Sell, Disenchant, Move to bank and Take from bank
  sit on their group's heading. A button whose line is scrolled away waits
  at the window's foot until it comes back.
- **Mail and gold:** gold top-ups and alts' upgrades are written down only
  when Butler's own mail goes, so taking gold from the inbox or sending a
  mail by hand no longer hides or fakes a send. Gold that rides with items
  leaves room for their postage, and a character whose items didn't all
  fit in one mail is offered again.
- **Selling:** every slot is judged again right before it sells, and a sell
  or ammo run stops when the vendor closes. Using the Disenchant button at
  a vendor is no longer learned as selling by hand.
- **Soulbound copies:** a soulbound copy and an unbound copy of the same
  gear are judged apart, so the bound one is never offered to an alt.
- **Bank:** the reagent bag is never taken for a bank bag, so Take from
  bank can't put its items away.
- **Looting:** the window always redraws after the bags change, even when
  it was reading them at the time.
- **All characters:** the character you're on is listed once, the list is
  built once, who has an item shows once on its tooltip, and the open item
  is marked in dark gold.
- **What's New:** closing the window while holding its scroll bar lets go
  of it.

## 0.3.0

For WoW: Forever (interface 16001). Files were added, so restart the game
fully after updating (`/reload` is not enough).

- **What's New window:** the first time the game loads after an update,
  one window shows what changed in every Blackthornes addon that was
  updated, with dark glass cards and a little motion. "Motion" in Settings
  turns the movement off, "Show after updates" turns the window off (off
  in one addon is off in all of them), and the `whatsnew` command or a
  Settings button opens it any time.
- **Ready cooldowns as jobs:** when Tradeskills says a transmute,
  Mooncloth or Salt Shaker is ready, the Jobs list shows it as a step, with
  a Craft button on the character you're playing, or as the next character
  to log in to.
- **Forever vendor prices and bags:** Butler knows what a vendor pays for
  about 11,500 items, and which bags are quivers, ammo pouches and
  profession bags, from the Forever client's own data, so fewer items wait
  on "price still loading". The live game still wins.

## 0.2.0

For WoW: Forever (interface 16001). Butler now does more of the running
around for you: mail, gold, jobs on your other characters and ammo.

- **Deutsch:** on a Deutsch (German) client Butler speaks German, in a
  friendly butler's voice. English stays the same.
- **Fill the next mail:** after each Send, Butler fills the mail for the
  next character straight away, and says when that's all the mail for now.
  You still check each one and press Send. "Fill the next mail" in Settings
  turns it off.
- **Mail what your alts need:** an alt's share of the materials its queued
  crafts use goes under Mail ("Mail 80 to Ana for their crafts, keep 20 for
  yours"), and Fill mail sends just that many, even from your Always keep
  list. It asks Tradeskills again before it fills, so a stack you just made
  goes in whole.
- **Upgrades for your other characters:** gear Equipment calls an upgrade
  for another character on your realm and side goes under Mail, one copy a
  slot (two for rings and trinkets), and Butler remembers what it sent.
  Right-click to hold one back ("Don't mail this to NAME", or every upgrade
  for that character); Settings > Selling lists and undoes them.
- **Your disenchanter:** gear Tradeskills sends to your disenchanter goes
  under Mail to them. Items bought to disenchant come first under
  Disenchant, and a new Disenchant button beside Sell breaks the next one a
  click (never in combat). Right-click marks or unmarks an item as bought
  to disenchant.
- **Gold fund:** a Gold page in Settings sets how much each character
  keeps. At a mailbox, Gold rows offer a top-up to anyone below their
  amount, from what this character can spare, postage counted.
- **Jobs on your other characters:** a Jobs list shows what this character
  has to craft or mail for the queue, with a Craft button when the
  materials are in your bags, and who's next. It says when something has to
  come out of the bank first, puts first the character who can get on with
  it, and a Log out button sits on that character's line.
- **Who has it:** item tooltips show how many your characters have and
  where ("21 (20 bags, 1 mail)"). "Who has it" in Settings turns it off.
- **Ammo for hunters:** at a vendor with ammo for your bow, crossbow or
  gun, an Ammo row offers the best you can use, enough to fill your quiver
  or pouch, with a Fill button. Nothing is bought without that click.
- **Learns from you:** buy back something Butler sold and it's kept from
  then on; sell or mail an item by hand twice and Butler offers to do it
  next time. Your right-click choices always win, and "Learn from what you
  do" in Settings turns it off.
- **Free bag space** on the backpack button, amber when you're getting
  full and red when you're nearly out.
- **Butler's voice:** opening the window yourself gets "You rang?" from
  Karazhan's butler, and closing it his goodbye. "Butler's voice" in
  Settings turns it off.
- **Sister addons:** one line after login, once, names any Blackthornes
  addons you don't have yet.
- **Fixes:** Butler never offers a mail, a gold top-up or a Log out for the
  character you're on, under any old name. Ammo is read right on clients in
  other languages. A copy played from a checkout shows its real version
  instead of "dev build".

## 0.1.0

The first release. For WoW: Forever (interface 16001).

- **One answer for every bag item:** `/bbutler` or the minimap button opens
  a window that sorts your bags into Sell, Auction, Disenchant, Mail, Bank,
  Look at it and Keep, with what each stack is worth and the reason. Hover
  a row for the whole reason; click a heading to fold it.
- **Safe selling:** the window comes up at every vendor with a Sell button
  that sells what is under Sell, one stack a click (12 a click once Test
  selling has passed). Nothing leaves your bags without your click, and the
  vendor's Buyback tab holds the last 12.
- **Sell below:** set an amount in Settings (or `/bbutler sellbelow 50s`)
  and anything worth less joins Sell. Off until you set it; quest items,
  upgrades and anything you keep are never touched.
- **Asks the other Blackthornes addons:** Tradeskills for auction prices,
  how fast things sell, disenchant values and what your craft queue and
  alts need; Equipment for upgrades and gathering tools; Farmer for
  gathering goals; Pets for pet food. Each is optional.
- **Your own lists:** right-click an item to Always keep, Always sell,
  Always bank or Always mail it to one of your characters. `/bbutler lists`
  shows them all.
- **All characters:** one searchable list of every item on every
  character, with what is in each one's bags, bank and mail (needs
  Tradeskills).
- **Mailbox and bank:** Fill mail fills the Send Mail page with what one of
  your alts needs, and you press Send. Move to bank and Take from bank do
  the same at the banker. Nothing is ever mailed to the character you are
  playing.
- **Window:** long reasons wrap instead of being cut off, and the corner
  grip makes the window bigger or smaller (right-click it for normal size).
  Titanforged and Blizzard window styles, Text size, and a Settings button
  for every command.
