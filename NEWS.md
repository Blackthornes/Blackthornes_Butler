# News

What each release says in the Discord server's #general channel: a few
short bullets per version, in plain words for players, saying what they'll
notice, then one line thanking, by their Discord name, everyone whose
feedback or report led to the changes (each name once; no line when nobody
asked). Each release PR writes the new version's section here next to its
CHANGELOG.md section, and after the upload `tools/post_general.py` posts it
under a line with the addon's name and version that points players to
#announcements for the full list. No link or addon card goes with it. This
is the only report that names players. A version with no section here posts
nothing in #general.
This file does not ship in the addon, but its newest sections do, without
the thanks line: `python tools/make_whatsnew.py` writes them into
Core/WhatsNewText.lua for the in-game What's New window. Run it after
writing a section; the release check refuses a tag while it is behind.

The window shows new features only. Write a section's features first, then
a "Fixes and changes:" line with the fixes and other changes under it: those
go to Discord but stay out of the window, and a section of only fixes puts
nothing in it. Say what each feature does in a few plain words, the way you'd
tell a friend: no hype, no questions to the reader, no exclamation marks
outside the thanks line, no dashes as punctuation, no "now you can". The
tool prints a note for a shipped line that reads like an advert.

## 1.46.3

Fixes and changes:
- With Blackthornes Tradeskills 1.90.3, Butler mails your disenchanter the gear you craft with DE picked on the Queue tab. Only as many copies as you picked DE for are sent.

## 1.46.2

Fixes and changes:
- With BT Gear Sets on in Blackthornes Equipment 2.21.0, Butler stops keeping a piece of gear once a better one takes its place in the set.

## 1.46.1

Fixes and changes:
- With Blackthornes Tradeskills 1.89.3, the Sell Marked and Disenchant Next buttons leave alone the crafted items Butler keeps.

## 1.46.0

- Butler Says: This line on item tooltips is teal.

## 1.45.4

Fixes and changes:
- Butler Bags opens without an error when Group By is What To Do and something is under Disenchant.
- The Disenchant button shows on that heading.

## 1.45.3

Fixes and changes:
- Food for My Level and Water for My Level keep their number in all. They kept that many of each kind before.

## 1.45.2

Fixes and changes:
- Buy Quest Items offers Search for an item sold one at a time.
- When a vendor turns down part of a buy, Butler says how many you really got.
- Selling at a vendor no longer stays at one stack a click after one slow sale.
- With Sell Common Gear Drops on, your own copies stay out of Sell when the bank covers the number you keep.
- The Writs rule covers only real writs.
- Ignore Until Next Login no longer says "that's everything here" about your own jobs.
- A stack the game won't let go of counts as left for the next mail.
- Food and drink that load late no longer stay marked as short, and the upgrade search shows upgrades that load late.
- Gold Goals shows first and last names.
- Hovers show for Fill Mail, Move to Bank, Take From Bank and the row buttons.
- With the Right Now card on, a heading folds on the first click.
- The item menu goes back to its own width after a long name.
- Window Locations: Set Default moves the arrow back, and closing the arrow closes its step box.
- A number you are typing in the Keep box is saved when you click a picker.
- Sort goes grey when a fight starts, and comes back on Butler Bags when it ends.
- The Keep Across Characters box stays where you dragged it.
- Headings in capitals put accented and Cyrillic letters in capitals too.
- In the glass look, the one window reaches the bottom of the screen with Butler in it.
- Class training no longer marks spells as not taught after a visit to a starter trainer.
- Class training reads every spell at a trainer, even with the Available filter off.
- Class training names the nearest level with a new spell.
- Find a Setting leaves out Colors: when your Window Style hides it.
- Floating panels close the gap when the step box moves off their shelf.
- What's New uses the font you picked.

## 1.45.1

**This round of updates is all about making the Blackthornes addons faster and lighter on memory.** Here is what got better, along with a few fixes.

- Mailbox: A visit uses up about 33% less memory.
- Butler's window: It does over 40% less work each time your gold changes.
- Bags: Looting with Butler Bags open takes about 20% less work.
- Memory: Butler was already small, and now uses about 5% less.

Fixes and changes:
- On the Order page, you can drop a rule anywhere in the list.
- Clicking a rule on the Order page no longer moves it.

## 1.45.0

- Boats and Skycutters: Take Me There knows more rides: Stormwind Harbor to Auberdine, Menethil Harbor to Southshore and Feathermoon Stronghold to the Forgotten Coast for the Alliance, and Steamwheedle Port to Powderfuse Port for both sides. It also knows the skycutters to Zephras Isle, from Dalaran for the Alliance and from Mulgore for the Horde.

Fixes and changes:
- The wait shown for a boat or zeppelin goes by how long the ship's round trip really takes.
- A trip from Orgrimmar to Undercity takes the zeppelin that goes straight there, not the one to Grom'gol.
- Take Me There keeps your trip and its steps while you are out at sea.

## 1.44.0

- Mail Upgrades Within: Gear for an alt stays in your bags until they are close to the level it needs, then it goes under Mail. Pick 5 Levels, 10 Levels, 20 Levels or Any Level under Mail Upgrades to Alts on the Keep page in Settings. It starts on 10 Levels.
- Sell Common Gear Drops: Turn it on and white gear you loot goes under Sell, unless it is an upgrade, in an equipment set or worth at least 1 gold more at auction. It is under Junk and Crafting on the Errands page in Settings and starts off. It needs Blackthornes Equipment 2.16.0 or newer.

Fixes and changes:
- Butler remembers every alt it already mailed an upgrade to, not just the last one.
- When you hold two versions of one upgrade for an alt, such as of the Bear and of the Eagle, Butler counts each on its own.

## 1.43.1

Fixes and changes:
- Class training matches the spells trainers teach now. Death Mark, Prayer of Mending, Arcane Wrath and the new ranks of Lacerate, Ferocious Bite and Mana Tide Totem are in the list.
- Class training no longer lists spells the game took out, such as Binding Heal, Lava Burst, Blessing of Light and Blessing of Salvation.
- Class training shows the right level for Mutilate, Shred, Primal Bite, Righteous Fury and other spells whose level changed.
- Ranks of Immolation Trap and Touch of Weakness you already know are no longer listed to train.
- A spell you skip stays skipped when the game changes its ranks.

## 1.43.0

- Keep on This Character: What the character has in the bank counts toward the number, so fewer copies stay in your bags. Count the Bank, under Keep on Each Character on the Keep page in Settings, starts on. Turn it off to keep the whole number in your bags.

## 1.42.0

- Take From Bank: Butler Bank has one button that takes out everything that should leave the bank.
- Restock: At the bank, a Restock row has a Take button when the bank holds some of what is short.
- Bank Alt: You can pick a bank alt for each realm and side.
- Butler Bags: The search box names what it looks in on each tab, and says when nothing matches.
- Speed: Butler uses less memory and does less work when your bags change.

Fixes and changes:
- Buy Quest Items no longer offers the same item again while the first ones are in the mail.
- The price in a Buy Quest Items row no longer sits under the Buy button.
- Buy Quest Items shows the price for all you need.
- Extra pet food stays with you when the bank alt is on another realm or side.
- A Pet Food rule of Bank or Sell leaves what this character's craft queue needs.
- Gear on the Always Bank list stays in the bank, even when it is an upgrade.
- The Right Now card follows the bank when Butler is already open.
- A restock ask ends once it is mailed, and its row names the character you asked.
- Right Now steps show a coin, a letter or a bank.
- In the glass look, Group By sits beside the search box in Butler Bags.
- Turning Butler Bank off at the banker gives back the game's bank, still open.
- The Everyone tab's hover lists each count once, always with a name.
- A filled mail you change before Send is saved for the character it went to, with what was in it.
- Bags Full says Pick Up: and Throw Away:, and fits its height to its words.
- In the glass look, notes that float at the top of the screen, like "You have mail that runs out in 1 day.", have a dark back.

## 1.41.4

Fixes and changes:
- The marks on the round window buttons (close, fold, swap) are drawn in one matching style, and read better over a bright world.
- Butler's marks on your bags are all filled shapes now, and easier to tell apart.
- Butler's own bag and bank windows use the same marks.
- Drop-down arrows, the search box, right-click menus, and lists that open and shut have new marks to match.

## 1.41.3

Fixes and changes:
- Money in Butler's chat lines shows coin pictures again.

## 1.41.2

Fixes and changes:
- The right-click menu on an item is solid now, so it is easy to read.

## 1.41.1

Fixes and changes:
- What's New: Open in Settings only opens the window. A second click no longer closes it.

## 1.41.0

- When Butler Bags groups by What To Do, the Disenchant heading has a Disenchant button. Each click breaks the next item there.
- Buying back an item Butler sold no longer marks it to keep. Turn on Keep What I Buy Back on the Keep page to keep those items as before.

## 1.40.4

Fixes and changes:
- In the glass look, words have a soft shadow.
- In the glass look, lists are a step darker, and filter and heading rows a step lighter.
- In the glass look, a soft light runs just inside the window's edge.

## 1.40.3

Fixes and changes:
- Gold Goals no longer asks a paladin or warlock with their class mount to save for Apprentice Riding. It shows Journeyman Riding next.

## 1.40.2

Fixes and changes:
- In the glass look, grey words and red numbers are easier to read.
- In the glass look, grey, blue and purple item names are easier to read. Shaman names take the same lighter blue.
- In the glass look, words on the picked row and on the row under the mouse are easier to read.

## 1.40.1

Fixes and changes:
- Try Glass on the new look card, and the Reload buttons in Settings, reload your game again.

## 1.40.0

- Glass is the new default look: smoked glass with a thin gold rim. If you already had a look, a card asks once if you want to try it. You can switch any time with Window Style in Settings.
- In the glass look, money shows as coin pictures.
- The Butler, Bags and Bank windows show their tabs along the top in the glass look.

## 1.39.1

Fixes and changes:
- The game's bags and bank no longer stay invisible after you close Butler's.

## 1.39.0

- Butler's marks now show in other bag windows that let addons add a corner mark. You can move them or turn them off in that window's corner settings.

## 1.38.2

Fixes and changes:
- The window no longer opens again on Butler after you leave a vendor.
- Forget Character also takes the character off Gold Goals and stops restock asks for it.

## 1.38.1

Fixes and changes:
- Each addon now has its own section, with its name, on the Key Bindings page.

## 1.38.0

- With Blackthornes UI, buttons, switches and gems take its new look.

Fixes and changes:
- In the Bags window with Blackthornes UI, Sort no longer covers the minimize button.
- With Polestar picked under Arrow:, Take Me There no longer opens a place already checked off.
- Class training waits for the level the trainer teaches each rank at.
- Each equipment set keeps its own copy of an item the sets share. Only extras can be sold.
- A Keep on This Character number below what Pets keeps for pet food no longer mails the food away.
- Set Default puts back Tooltip Lines, Sell Below and Keep at Least.
- Gold on its way to an alt stays counted after the alt is renamed. Gold notes go after 30 days.
- Forget Character in Tradeskills also clears Butler's notes for that character.

## 1.37.17

Fixes and changes:
- Swap When Full no longer destroys an item you marked Keep while its pop-up was open.
- The Bags window does less work when items load and when your gold changes.
- Moving items to the bank stops when the bank closes.
- Splitting a stack for the mail checks the stack first.
- The game's bank takes clicks again after a fight, if Butler's bank window closed during it.
- Windows with buttons the game guards in a fight wait for the fight to end before they move below Blackthornes UI's bar.

## 1.37.16

Fixes and changes:
- The game no longer closes on a Mac at login or at the bank when you have a saved gear set.

## 1.37.15

Fixes and changes:
- With Blackthornes UI, windows stay below its bar only while the bar is along the top of the screen.

## 1.37.14

Fixes and changes:
- Vendor prices for items the game hasn't loaded yet match the latest game update, like 50s for Golem Heart.
- Keep on This Character keeps its number when it sits below an alt rule on the Order page.
- Items going to an alt and to your bank character get their own Mail rows.
- A Keep Here number on the Bank Alt page saves on the list you typed it for.
- The trash can no longer stacks back a stack Butler just split.
- Set Default puts the "Arrow:" pick back.
- Faded game windows take no clicks.

## 1.37.13

Fixes and changes:
- Items mailed to your disenchanter are no longer sent on to your bank character after a login or /reload.
- A gold top-up is no longer offered twice when you close the mailbox right after Send.
- Last Mailed in the name picker no longer shows a character from another realm or the other faction.
- With Mail Recipes to Who Can Learn Them on, spare copies of a recipe are no longer all kept.

## 1.37.12

Fixes and changes:
- The mouse wheel no longer scrolls a window that is hidden from view.

## 1.37.11

Fixes and changes:
- A small update. Nothing changes in how you play.

## 1.37.10

Fixes and changes:
- The Add Rule box in Settings no longer has another menu's rows drawn over it.

## 1.37.9

Fixes and changes:
- With the Blizzard style, the picked tab no longer shows as a dark bar.
- Gold Goals with All Characters lists only characters on this realm and side.
- Characters That Get Them in Settings lists every alt on this realm and side.
- The Butler window keeps its border after you turn off One Window.
- Trips keep the right spot for where your Hearthstone lands.

## 1.37.8

Fixes and changes:
- The bank window's search hint stays inside its box.
- With Farmer on, middle-click the minimap button to bring back Kills & Loot.

## 1.37.7

Fixes and changes:
- With Polestar picked under Arrow:, our route lines stay off the minimap.

## 1.37.6

Fixes and changes:
- Restock jobs no longer mail away Keep on Hand copies when some sit in the bank.

## 1.37.5

Fixes and changes:
- Butler no longer mails away items that Tradeskills marks Keep on Hand on the character playing.

## 1.37.4

Fixes and changes:
- A restock job no longer mails away what the giving character keeps.
- Two characters asking the same character for an item are no longer offered the same copies.
- Always Bank keeps an item your craft queue needs.
- Fill Mail checks each bag slot still holds the item before it attaches it.

## 1.37.3

Fixes and changes:
- Buttons that start an arrow say Take Me There.
- A restock job keeps what is still owed after a short mail.
- A restock job no longer takes food or drink kept for your level.
- The Train row hover names Take Me There.

## 1.37.2

Fixes and changes:
- The lists on the Bank Alt and Keep pages in Settings stay in place and no longer cover the settings under them.
- The Mail Rules list fills the width of the Bank Alt page, and its columns no longer run into each other.

## 1.37.1

Fixes and changes:
- Recipes You Can Learn keeps one copy of a recipe and judges the spares by the usual rules.
- Bring Back clears a spell skipped the old way in one click.
- A skipped spell that is not due yet has a row to bring it back.
- The Show the way arrow puts itself away about 3 seconds after you arrive when TomTom or Polestar shows the way.
- With Polestar picked and not installed, TomTom gets the place.

## 1.37.0

- A right-click on a Train row skips every rank of that spell, now and later. To bring one back: 1. Open Butler. 2. Click Settings. 3. Open the Gold page and find Skipped Spells:. 4. Click Bring Back on the spell.
- Butler can hand its arrow to Polestar. To turn it on: 1. Open Butler. 2. Click Settings. 3. Open All Addons, then Every Arrow. 4. Pick Polestar in Arrow:. The row shows only when Polestar is installed.
- The Show the way arrow shows "You're there" for about 3 seconds after you arrive, then puts itself away.

## 1.36.2

Fixes and changes:
- On a controller, the mailbox no longer stops jump and interact after Butler sends mail.
- The lists in Settings scroll all the way down.

## 1.36.1

Fixes and changes:
- Butler keeps a recipe that you or a character on your realm and side can learn, even while the skill is too low, instead of telling you to sell it.

## 1.36.0

- Quest Items is a rule you can drag up or down on the Order page. To move it: 1. Open Butler. 2. Click Settings. 3. Open the Order page. 4. Drag Quest Items.

## 1.35.0

- Settings for all five addons open in one window. To open it: 1. Open Butler. 2. Click Settings.
- Buttons are dark metal plates with gold words, and the main button is bronze.
- Butler's answer can sit beside the item's name on a tooltip. To turn it on: 1. Open Butler. 2. Click Settings. 3. Open the Tooltips page. 4. Switch on Butler Beside Item Name:.
- Items you marked Keep wear a small gold lock on your bags when Marks on Bags is on.
- Bags, Bank, Right Now, Set Up Butler and Rule Order show fewer extra lines.

Fixes and changes:
- Items mailed to your disenchanter stay under Disenchant there. Butler no longer tells you to mail them on to the bank alt.
- Long character names no longer cover the professions on Characters That Get Them and Mail Upgrades to Alts.

## 1.34.0

- Right-click a job to take a craft off the queue, forget a mail or clear another character's queue. The first click arms a red Confirm and the second does it. It needs the new Tradeskills.

Fixes and changes:
- Gold goals show your Cooking and First Aid ranks.
- The job menu offers Forget This Mail and Clear Their Queue only when there is something to clear.

## 1.33.3

Fixes and changes:
- On the Send Mail page, the Pick button covers the whole word Postage: and not half of it.

## 1.33.2

Fixes and changes:
- Pieces of your Off Spec outfit no longer show as Look at It.

## 1.33.1

Fixes and changes:
- Windows no longer have the pointed name plate on top. The name sits in the top left corner.

## 1.33.0

- The arrow keeps the way you are on unless a new one is clearly quicker, takes the Deeprun Tram, starts with a Mage or Druid teleport you know, and goes around zones far above your level and the other side's towns.
- Boat and zeppelin steps tell you when the next one leaves, after your first ride. Walks over a zone line follow the roads and tunnels you have walked.
- When you die, the arrow points to your body, and gold dots on the minimap show the walk ahead.
- To change any of these: 1. Open Butler. 2. Click Settings. 3. Open the Gold page. 4. Find Use Teleports:, Walk Around Danger:, Trail on Minimap: and Lead Me to My Body: next to Guide Me:.

Fixes and changes:
- The one window stays on screen when a page makes it taller, and after a change of screen size or UI scale.

## 1.32.1

Fixes and changes:
- Take from bank brings enough when your own queued craft and another character's job want the same item.
- Set Default no longer turns Keep Kept Items Out of Crafts back on.

## 1.32.0

- Take from bank can leave the items you keep on a character in the bank, so your crafts skip them. To turn it on: 1. Open Butler. 2. Click Settings. 3. Open the Keep page. 4. Switch on Keep Kept Items Out of Crafts:.
- The Wait tag on a Sell row reads "Auction usually X, now Y".

## 1.31.2

Fixes and changes:
- TomTom clearing Butler's waypoint as you reach the trainer no longer brings up Butler's dial in its place.
- Clearing Butler's waypoint from TomTom's arrow puts the arrow away for good, even after a reload or a dungeon.
- Opening the trainer the arrow points at puts the arrow away wherever you stand.
- A newer Blackthornes arrow puts Butler's arrow away for good once it has shown.

## 1.31.1

Fixes and changes:
- Taking Butler's Show Me the Way waypoint off TomTom puts the arrow away for good. It no longer comes back as the dial.
- Closing the arrow with the red X also takes off the gold map marker.

## 1.31.0

- Take from bank now brings the items you keep for your own crafts.
- Settings use switches in place of check boxes, and short lists show each choice side by side. Click anywhere on a row to flip its switch.

## 1.30.0

- Colors has a third pick, Blue, the cool blue look from before. To turn it on: 1. Open the addon. 2. Click Settings. 3. Open the All Addons page. 4. Click Colors until it reads Blue. 5. Type /reload.

## 1.29.1

Fixes and changes:
- A bind-on-equip piece you wore and put back no longer keeps saying Mail or Auction after it turns soulbound.
- Fill Mail takes the version of an item Butler said to mail, not the version you keep.
- Mail rules no longer send to your characters on another realm or side.
- Alt + right-click opens Butler's menu in the Butler Bank.
- Take from bank leaves what you keep on this character.
- A fold gem on a window set to a round button no longer reads "Expand this window" at the wrong time.
- The vendor window sits under the stack split pop-up and other buy pop-ups.

## 1.29.0

- The Butler Bank has a Sort button when Group By is One Grid. Butler Bank is off unless ticked.
- Butler keeps the pieces of Equipment's backup weapon set and marks them with blue swords.

## 1.28.0

- Butler can mail your alts the materials for their Road to 300. It is off unless ticked.
- Butler can mail a recipe to the alt who can learn it. It is off unless ticked.
- A tick list lets you leave an alt out of both mails.
- Upgrade mail has one tick list of characters.

## 1.27.1

Fixes and changes:
- Butler knows the items for 33 more quests and can find them on the auction house.

## 1.27.0

- A Right Now card sits at the top of the Butler window.
- Rows are calmer: one line each, greys folded.
- Butler Bank opens the bank in the Butler Bags style. It is off unless ticked.
- The Restock list tops items up from your bank, other characters and vendors.
- Search takes words such as gear, boe, quest and over 1g.
- Quick marks mark an item in one click or one key.

Fixes and changes:
- The game no longer hangs when the mouse rests on a row with its reason open.
- The mailbox name picker no longer lags.
- A spare copy of gear is judged on its own while the equipment set's copy is worn.
- Rows show an item's name when its bag link comes with none.
- The minimap button stays where a button drawer puts it.
- Shift tooltip lines sit at the bottom of the tooltip.

## 1.26.6

Fixes and changes:
- Various bug fixes for Butler.

## 1.26.5

Fixes and changes:
- Various bug fixes for Butler.

## 1.26.4

Fixes and changes:
- The guide arrow is now a slim bar that takes less room.
- Opening containers like clams no longer stutters while Butler Bags is open.

## 1.26.3

Fixes and changes:
- Butler Says Wait uses the new price after a scan.
- Characters from another server are not listed with yours.

## 1.26.2

Fixes and changes:
- Various bug fixes.

## 1.26.1

Fixes and changes:
- Various bug fixes.

## 1.26.0

- The All Addons page in Settings has a Set Default button. Click Confirm and this addon's settings go back to how they started.

## 1.25.3

Fixes and changes:
- Swap When Full no longer offers locked loot or misses quest items.
- Inbox tooltips are no longer blank.

## 1.25.2

Fixes and changes:
- Item marks stay with the character that made them.

## 1.25.1

Fixes and changes:
- The Bags window shows bag names again, and its tabs no longer overlap in a fight.

## 1.25.0

- Windows fold into a round button with the Butler badge.
- Butler fills mail for your bank alts without Tradeskills.

Fixes and changes:
- Folding the One Window no longer shuts it for good.

## 1.24.0

- Panels and rows have a warm brown-black look.
- Item rows link in chat and try on gear.
- Butler has its own key in Key Bindings.

## 1.23.0

- The Butler Bar has a Buy button at vendors that sell what the craft queue needs.

Fixes and changes:
- The rarity glow and item level in Butler Bags grow with Item Size.
- Butler Bags open full in a fight.

## 1.22.1

Fixes and changes:
- Each character keeps its own saved realm.

## 1.22.0

- Butler mails extra pet food to your bank alt when Food to Keep is on in Pets.

## 1.21.1

Fixes and changes:
- The trip line and stop dots now draw on the world map.
- Jobs puts the craft that frees the most bag space first.
- Reset confirm also clears Always auction and Always disenchant.

## 1.21.0

- Every window has a gold gem on its title bar. Click it to switch between the one window and separate windows.

## 1.20.0

- Item tooltips say "You have" and the count when only you have the item.
- Tooltips show what vendors pay for an item, and for the whole stack when you hold Shift.

## 1.19.2

Fixes and changes:
- Butler stays on the screen when your lists are long.

## 1.19.1

- The Settings pages no longer overlap, and Butler no longer makes the window wider than it needs.

## 1.19.0

- A new key opens and closes Butler's bag window.
- Butler can keep the materials your leveling still needs.
- Butler can put things away on your bank alt for you.
- Starred recipes show up at vendors and trainers with Buy or Learn.
- Various bug fixes for Butler.

## 1.18.1

Fixes and changes:
- The window stays where you drag it.

## 1.18.0

- A slim Butler Bar can sit under the vendor, mailbox and bank windows.
- Butler can mark the game's bag squares.
- Settings has a Keep page and an All Addons page.
- The window docks at more places, including the bank and the profession window.
Fixes and changes:
- The item menu is lighter on your game.
- The window gives height back when gold goals shrink.

## 1.17.1

Fixes and changes:
- The Butler window stays on your screen.
- Gold goals scroll when there are a lot of them.

## 1.17.0

- A new Reset This Item line is in the right-click menu of every item. It clears every choice you made for that item.
- Butler Bags now opens in a fight.
Fixes and changes:
- The Tradeskills lists box on the Lists page shows your latest lists.

## 1.16.1

Fixes and changes:
- The keyring opens again when you use Butler Bags.

## 1.16.0

- Butler tells you why an item should wait, and Sell Anyway sells it when you disagree.
- A new Craft Details box on the General page adds what a craft makes and needs to the tooltip. It starts off.
Fixes and changes:
- The tooltip says why an item is going to be mailed.
- Show the way skips class trainers that don't teach your level.
- Swap When Full has a hover that says nothing goes until you click Swap.

## 1.15.1

Fixes and changes:
- The right-click menu now fits all of its rows.

## 1.15.0

- Windows now remember where you drag them, so they come back in the same spot.
- A new button on the General page puts every window back where it started.

## 1.14.0

- You can mark an item Always Auction, so it goes up for auction even when a vendor pays more.
- You can mail items to anyone, not just your own characters.
- A new Mail Rules list shows every mail rule in one place.
- A new box mutes every sound from all the Blackthornes addons at once. It starts off.

## 1.13.0

- Alt + right-click an item in the Bags window to open Butler's item menu.
- Auction rows now show about what you get after the auction cut.
- Buttons that ask for a second click now say Confirm.

Fixes and changes:
- Several bug fixes for the Bags window and auction prices.

## 1.12.0

- Right-click a character on the jobs list to clear what it was carrying. That way you stop getting sent to log in on it.
- Full Stacks Only now works for every mail. Short stacks wait until they are full.

## 1.11.1

Fixes and changes:

- The Pick button by the To box and the mail hover now start off. Turn them on in Settings if you want them.

## 1.11.0

- The Bank tab in your Bags window now remembers your bank after you leave it.
- Quest items you don't need anymore can now be sold, mailed or put on the auction house.
- Butler won't break a green for a skill point when selling it pays a lot more.

## 1.10.0

- See what is inside a mail just by hovering over it in your inbox.
- A little Pick button next to the To box lists your characters and the last name you mailed.
- Butler can warn you when mail is about to run out, so nothing gets sent back.
- Gear your class can never wear now goes under Sell.

## 1.9.0

- Send each kind of item to its own character from the Bank Alt page.

Fixes and changes:

- Cheap auction items now go to your bank alt too, not just pricey ones.
- Holding Shift over a tooltip no longer causes an error.

## 1.8.0

New:

- The Bags window has a new Group By choice called By Bag. Each bag gets its own section, with its name and how many slots are free.

## 1.7.2

Fixes and changes:
- Items you always mail now wait for a full stack when your bank alt only takes full stacks.

## 1.7.1

Fixes and changes:

- When two stacks can fit in one slot, Butler no longer offers to destroy an item to make room. Stacking them does it with nothing lost.

## 1.7.0

- Butler can keep a number of an item across all your characters, bank too. Right-click an item to set it, or find it in Settings on the Errands page. Anything over that number is handled as usual.

## 1.6.1

Fixes and changes:

- The Throw Away button is gone.
- Swap When Full always offers to swap for quest loot, using the cheapest thing in your bags.
- Swap When Full never throws away a quest item.

## 1.6.0

- When your bags are full, a Throw Away button under your bags clears out the item worth the least. It starts off. Turn it on in Settings, on the General page.

## 1.5.4

Fixes and changes:

- Characters on your second account now count as this realm.

## 1.5.3

Fixes and changes:

- The box that asks how many to split now shows over the Bags window.

## 1.5.2

Fixes and changes:

- One Window keeps its size when it docks while folded.

## 1.5.1

Fixes and changes:

- Full Stacks Only no longer mails short stacks to your bank alt.

## 1.5.0

- Butler can now send only full stacks to your bank alt. Smaller stacks stay in your bags until they fill up.

## 1.4.3

Fixes and changes:

- Various bug fixes for Butler.

## 1.4.2

- The Bags window always shows your empty slots, so the Empty Slots tick box is gone.

Fixes and changes:

- Various bug fixes for Butler.

## 1.4.1

Fixes and changes:

- Settings in the one window now fit all their text.

## 1.4.0

- The one window now stays next to the auction house.
- Settings drop-down lists stay on top so you can always see them.
- Group headings show a small mark for what Butler says to do.
- Item icons get a soft ring for their quality and a count in the corner.

Fixes and changes:

- Various bug fixes for Butler.

## 1.3.0

- All your Blackthornes addons share one window. A strip down the left has a button for each addon you have, and the tabs of the one you pick sit beside it. At the auction house, mailbox, vendor and trainer it sits next to the game's window, and it goes back when you close that one. Turn it off with One Window on the General page.

Fixes and changes:

- Various bug fixes for Butler.

## 1.2.0

- The General page now holds how the windows look. Effects is new there.
- The Bags, Bank and Everyone tabs hang below the window, like the other Blackthornes windows.

Fixes and changes:

- Various bug fixes for Butler.

## 1.1.0

- One minimap button now covers every Blackthornes addon you have. Click it to pick one. Turn it off with Combine Addon Buttons on the General page.
- Swap When Full offers to swap your cheapest item for better loot when your bags are full. It is off until you tick Swap When Full on the General page.

Fixes and changes:

- Several bug fixes for rows that cut off long notes.

## 1.0.1

- The window has tabs: Your Bags, All Characters and Settings. Settings is the last tab, at the bottom right.

Fixes and changes:

- Various UI improvements.

## 1.0.0

- Butler counts only the characters on your realm and side.
- The Bags window foot shows this character's gold beside everyone's.
- Arrow Size picks 50%, 75% or 100% for the guide arrow.
- A small gem beside the close button folds a window down to its title.

Fixes and changes:

- Word choices in Settings are now drop-downs.

## 0.18.0

- Jobs has a Profession Leveling group with the next skill point for each profession. You turn it on with Cheapest Skill-Up on the Gold page of Settings.
- Each profession gets its own goal under Gold Goals, and a click shows the way to the trainer.
- Bank Alt can take the items that would go to the auction house. You pick it on the Bank Alt page.
- An item's tooltip can say what a vendor charges for it. You pick it on the General page.

Fixes and changes:

- Spells you skip leave the class training plan.
- Disenchant Greens Here leaves greens that sell for more.

## 0.17.0

- Butler Bags has an Empty Slots box next to Sort, and the free space count is bigger.

## 0.16.0

- Butler Bags is a new replacement bag feature, off by default. Turn it on under Bags on the General page of Settings. Group by what to do, by item type or as one grid, search, and sort. Special bags sit on their own rows with One Grid.
- Craft When It Pays More puts a craft that earns more than selling under Craft, with a Queue button. It's on the Selling page.
- Cheapest Skill-Up shows your next skill point in Jobs, with a Queue button. It's on the Gold page.
- Your Tradeskills lists can mail to a character and keep a number on each one. It's on the Lists page.

Fixes and changes:

- Several bug fixes for class training and Jobs order.

## 0.15.0

- Who Has It and Butler on Tooltips can each be Off, Shift or Always. You pick on the General page of Settings.
- Right-click a character's jobs to ignore them until that character next logs in.

Fixes and changes:

- Class training lists only characters on your realm and side.

## 0.14.0

- Butler speaks Simplified Chinese, French, Spanish and Russian now if your game is in one of those.

Fixes and changes:

- Items you always mail to another character follow the usual rules once they're on that character.

## 0.13.0

- You can keep a number of an item on each character. Right-click an item, or use Keep on Each Character on the Errands page of Settings.
- Buy Quest Items on the Selling page adds a Buy row at the auction house for what your open quests need. It's off until you tick it.
- A Buy row shows at any vendor that has something your craft queue needs.

Fixes and changes:

- Only as many copies of an upgrade as a character can wear are kept. The spares go to the auction house.
- Item names use their rarity color in jobs, lists and tooltips.

## 0.12.1

Fixes and changes:

- Various fixes to Butler.

## 0.12.0

- Settings has a new page where you drag Butler's rules into the order you want, or turn them off.

Fixes and changes:

- An item on your Always mail list stays with you when it's an upgrade you can wear now.

## 0.11.0

- Type the name of a character on your other account as your bank alt.
- Greens go to your disenchanter only when breaking them pays at least what selling would. A new option sends them anyway.
- When your bags are full, the trash can points at two short stacks you can join first, so nothing gets thrown away.

Fixes and changes:

- Various fixes to Butler.

## 0.10.0

- The Craft button opens the profession window first when it's closed.

Fixes and changes:

- Crafts that free the most bag space come first.
- Gear with a random suffix is priced by its own suffix.

## 0.9.0

- Shift-click an item at a vendor and type how many you want. Butler buys them all for you.
- A new option has Butler send every green to Disenchant on your disenchanter.

Fixes and changes:

- Materials for another character's crafts go to Mail before they get sold.
- Several bug fixes for the Disenchant button, Butler's buttons and gold top-ups.

## 0.8.0

- Pick a character as your bank alt, and Butler mails it whole kinds of items, like all your cloth or herbs.

## 0.7.0

- Butler keeps the items your open quests need and can search the auction house for the ones you still lack.
- At a vendor, Butler shows what it has for your crafts and can buy it.

Fixes and changes:

- Always mail keeps what your queued crafts need and mails only the rest.
- Always sell holds back what a goal or your craft queue still needs.
- A mail of materials says what they are for.
- Several bug fixes for Train all, gold goals and the trash can.

## 0.6.0

- This is the largest AddOn update so far across the whole suite of Blackthornes addons.
- Butler tells you which class spells you can train, and has a Train all button at the trainer.
- Gold goals at the bottom show how close you are to your spells, trainers and riding.
- A little trash can shows on the cheapest item when your bags are full.
- The last line on an item's tooltip says what Butler would do with it.
- Your Jobs list puts mail, buying and parts first, so crafts come in the right order.

Fixes and changes:

- Greens that help level Enchanting go under Disenchant.
- Bank upgrades come out when you open the bank.
- Items wait for a better price when the auction house pays low.
- Mail that didn't fit goes in the next mail to the same alt.
- Always sell leaves out an upgrade you can wear.
- The backpack shows free slots even when the game shows another number.

## 0.5.0

- Your bags has a search box.
- Gear in your equipment sets is always kept.

Fixes and changes:

- Mailing upgrades to your other characters is off until you turn it on.
- Fill mail sends everything a job needs, herbs too.
- The scroll bar moves the right way.

## 0.4.0

Fixes and changes:

- Fill mail, Sell and the bank buttons sit on the line they work on.
- Gold top-ups and mailed upgrades only count once the mail goes.
- Fixes for selling, soulbound gear and the All characters list.

## 0.3.0

- Ready transmutes and other cooldowns show in your Jobs list.
- Butler knows what vendors pay for most items from the start, so fewer items say "price still loading".

## 0.2.0

- Butler is in Deutsch on a German client.
- After you send a mail, Fill mail fills the next one.
- Butler mails your alts the materials their queued crafts need.
- Set how much gold each character keeps, and Butler offers a top-up at the mailbox.
- A Jobs list shows what to craft or mail on each character, and who to log in next.
- Item tooltips show which of your characters have it.
- Hunters get a Fill button for ammo at the vendor.
- Butler learns from what you sell and mail by hand, shows your free bag space on the backpack, and says "You rang?" when you open it.

## 0.1.0

- Meet Butler! It looks at every item in your bags and tells you what to do with it: sell it, post it, disenchant it, mail it to an alt, bank it or keep it.
- Open it at any vendor and press Sell to clear out the junk. Nothing gets sold unless you click.
- Pick an amount, and anything worth less goes on the sell list.
- See every item on all your characters in one list.
- At the mailbox, it fills in a letter with what your alts need.

