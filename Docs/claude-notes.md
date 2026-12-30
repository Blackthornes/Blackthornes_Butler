# Long notes moved out of CLAUDE.md

Moved word for word, nothing deleted. CLAUDE.md lists each heading; grep it here with `grep -n '^## ' Docs/claude-notes.md`, then read about 150 lines at a time. Add new feature notes here, not in CLAUDE.md.

## What this addon is for

The owner picked it (2026-10-10) from ten ideas for a new addon, and named
it **Blackthornes Butler**. It answers one question for every item in the
bags: what should I do with this? Keep it (for a quest, to wear, for a
Farmer goal, for a craft in Tradeskills' queue, as pet food), sell it, post
it on the auction house, disenchant it, mail it to the alt who needs it, bank
it, or look at it yourself. The full plan, with the order the verdicts are
decided in and the four phases, is `ideas/bag-butler-plan.md` in the
project's files.

**Equipment sets** (a player asked, the owner said check and fix,
2026-10-13): anything in one of the player's equipment sets is Keep,
"In your NAME equipment set", before every other rule, so no list or
sister can sell, mail or break it (`Verdicts:InSet`, before every rule;
`C_EquipmentSet` read in a pcall, else the classic set calls, else no
sets; read again on `EQUIPMENT_SETS_CHANGED` and each time the window
opens). Matched by item ID, so a spare copy of a set piece is kept too.
Tested in `tools/test_digestbugs.lua`.
Since 2026-11-27 a spare is judged like any item (`Verdicts.SetCopyHere`).
Copies worn and carried are kept up to the sets' total, each set counting
its own (the owner's rule, 2026-12-15, after two sets with their own copy
of one weapon lost the bag copy); the last ones in bag order past that
can go. Never ask the game where set pieces are (a Mac crash, 2026-12-14).
Tested in `tools/test_setcopy.lua`.
Equipment can keep game sets of its own ("BT - Fury", 2026-12-30). For each
piece of a set Butler asks `_G.BlackthornesEquipment.GearSets:LetsGo(setID,
itemID)`, read only, inside a pcall: true means the set is Equipment's and a
better piece has taken the item's place, so that set no longer keeps it.
Equipment calls `Verdicts:SetsChanged()` when its answers change. Keep both
names stable; a change goes in both repos.

Phase 1 is built and seen in game (2026-10-10): Butler on its own.
`Logic/Bags.lua` reads the bags only while the window is up or a vendor is
open, 0.2 s after a burst of bag events, 40 slots a frame, and looks further
only at slots whose key (link, count, locked) changed (`Bags.version`).
`Logic/Verdicts.lua` judges each item in order (Always keep, quest item or
quest starter, no vendor value, Always sell, price still loading, grey,
else Look at it) and groups them Sell, Look at it, Keep (`Verdicts:Groups`,
kept until `Bags.version` or `Verdicts.version` moves). `Logic/Selling.lua`
is the Sell button (see the findings file for why it is secure).
There is no Test Selling row (the owner, 2026-10-23): untested, the
first click's sale is followed by one from addon code
(`Selling:QuietTest`), kept in `sellTest` with `quiet`, which says whether
later clicks sell up to 12; `/bbutler selltest` is typed only.
Every button sits by the line it acts on (the owner, 2026-10-12): Sell on
the Sell group's heading, Disenchant on Disenchant's, Move to bank on
Bank's, Take from bank on the Jobs heading, Fill mail on each character's
mail line, Log out on the next character's line, Craft and Fill on their
rows. A heading's button ends `UI.LINE_BUTTON_RIGHT` in from the right, so
the group's worth stays in sight; every button is anchored to its line
(`UI.PlaceOnLine` for the secure ones, `UI:PlaceErrands` for the others),
all again whenever the list draws or scrolls (`UI:PlaceButtons`). The
secure ones (Sell, Disenchant, Log out, Leave form) live inside the window
out of combat (`UI:Dock`, above `UI:InnerTop`), and as a fight starts
(`PLAYER_REGEN_DISABLED`, `UI:Undock`, `UI.fighting`) they are hidden and
handed back to UIParent, so the window can still move and close in
combat. The game brings a window to the front when it shows or is clicked
and draws it over every frame outside it in its layer, whatever their
level, so a secure button kept outside sat under the window and could not
be seen (2026-10-15), and one in a layer of its own showed through
Farmer's window (2026-10-14). Never put them back outside the window. One
whose line is out of sight waits at the window's
foot. A new button goes by its line too.
`UI/MainWindow.lua` draws the groups with `Widgets.CreateRowList` (Farmer's,
with the dark glass rows) and Butler's own right-click menu. The list's scroll bar is drawn and dragged by hand (`CreateScrollbar` in `UI/Widgets.lua`, the thumb following the cursor), not the game's Slider, which ran backwards on Forever (the owner, 2026-10-13); tested in `tools/test_scrollbar.lua`. Rows are two lines tall so a long reason or name wraps rather than
ending in "..." (the owner's rule). The window has the house size grip
below its bottom right corner (Tradeskills' window and Equipment's upgrade
quest panel have the same; asked 2026-10-11): drag to scale it 60% to 150%,
right-click for the normal size, saved as `windowScale` (account wide,
never rename it). The Sell button, a secure button outside the window, is
drawn at the window's scale. Saved and never
renamed: `alwaysKeep`, `alwaysSell`, `alwaysBank` (`[itemID] = true`),
`alwaysMail` (`[itemID]` = a character's short name), `sellTest`,
`sellBelow` (copper, nil when off),
`openAtVendor`, `openAtMailbox`, `openAtBank` (account), `folded` (per character).

Rules from the plan that hold from the first feature on:

- **Nothing leaves the bags without the player's click.** No auto-sell, not
  even greys, unless a setting (off by default) says so. Sell all goes 12 at
  a time, what the vendor's Buyback tab holds, so every sale can be bought
  back. Quest items, upgrades, goal and queue materials, pet food under the
  limit and anything not yet judged ("Look at it") are never sold.
- **Mail only fills the game's own Send Mail form; the player presses
  Send.** Never hook or move the mail frame (Tradeskills v0.38.0 broke Send
  Mail that way).
- **Never touch a Blizzard frame:** no Hide, Show, HideUIPanel or field
  writes on the game's windows. The Butler window is its own frame, placed
  beside the bags by screen position, not parented to them.
- **Grey items are worth vendor only;** everything else is the best of
  vendor, auction (after the cut and deposit) and disenchant.

## How Butler talks to the other four

Phase 2 (2026-10-10, the owner said start): each sister has one call made
for Butler, so Butler never reaches into their insides. `Logic/Sisters.lua`
reads them, read only, inside a pcall, with no TOC dependency; a sister
that is not loaded, raises or answers something other than a table is
skipped, and a field of the wrong type counts as not given.

Butler keeps each answer until `Verdicts.version` moves, so a sister whose
answer moves calls `_G.BlackthornesButler.Verdicts:Changed()` (in a
pcall). Tradeskills does when its craft queue changes (`Queue:Notify`,
once per burst, since 2026-12-06: the open bag window kept a queued
craft's materials under Auction until Sort), when the alts' roads move
and when a craft is ignored. `Verdicts:Changed()` redraws the open bag
window (`tools/test_bagwindow.lua`, part 10). Keep the name.

```lua
_G.BlackthornesTS.Butler:Advise(itemID)
  -- { auction (net copper each after the cut and deposit; nil for greys
  --   and bind on pickup), auctionNow (the same at today's cheapest
  --   listing by someone else, from a fresh scan only), belowCost (what
  --   one costs to make, when Tradeskills won't list it at its price),
  --   fast (true, false, or nil for middling),
  --   disenchant, canDisenchant, enchanter, need, mailTo, mailCount,
  --   bought (how many the account bought to disenchant), disenchanter
  --   (the disenchanter typed in its Settings, when its Mail page sends
  --   this gear there), youDisenchant (the character playing is that
  --   disenchanter), crafted (a green some recipe makes, asked only then) }
  -- Asked with the bag copy's link when its Butler.TAKES_LINK is true
  --   (2026-10-15), so a random suffix ("of the Monkey") is priced as it sells
_G.BlackthornesTS.Butler:SetBoughtToDisenchant(itemID, on, count)
  -- true, or false and why: the right-click menu's mark
_G.BlackthornesTS.Butler:FillMail(name, items, money)
  -- fills the Send Mail page; money (copper) is the gold fund's top-up.
  --   Each item may carry `link` (since 2026-11-28): only that version goes
  --   ("of the Bear", never the kept "of the Monkey"). A link the bags no
  --   longer hold matches only when one version is there (`OnlyLink` in
  --   Butler's MailFill and Tradeskills' QueueMail, kept the same)
_G.BlackthornesTS.Butler:Jobs()
  -- each character's steps for the craft queue (see "Jobs on other
  --   characters")
_G.BlackthornesTS.Butler:Craft(recipeID)
  -- true and "crafting" or "opened", or false and why
_G.BlackthornesTS.Butler:SearchAuctions(items)
  -- { { itemID, count } }: true and "all" or "one", or false and why
  --   (see "Items for your quests")
_G.BlackthornesTS.Butler:Lists()
  -- { { name, id, items = { [itemID] = want } } } and its version: the
  --   player's shopping lists, for the bank alt and "Your Tradeskills
  --   lists"; id stays the same through a rename
_G.BlackthornesTS.Butler:WishlistHere()
  -- { { recipeID, name, itemID, price, needs, short, kind = "vendor" or
  --   "trainer", index } }, or nil: the starred recipes the open vendor or
  --   trainer teaches (see "Recipes on the wishlist")
_G.BlackthornesTS.Butler:Disenchanter()
  -- the disenchanter typed on its Mail page, or nil (see "Set Up Butler")
_G.BlackthornesTS.Butler:SetDisenchanter(name)
  -- types it there; true, or false (the one playing is refused)
_G.BlackthornesEquipment.Butler:Advise(link, bag, slot)
  -- { upgrade = "now" | "later" | nil, gain, sell (its bag coin), tool,
  --   alt = { key (a GUID), gain, level, have (that character's level when
  --   last played, since 2026-12-23) } when it is an upgrade for
  --   another character instead: a Mail row to the name
  --   Errands:NameOf(key) reads from Tradeskills' Holdings }
  -- noUse (since 2026-12-23, when Butler.SAYS_NO_USE is true): judged and
  --   no use here, whatever Sell Coins is set to. Missing means useful or
  --   not judged (see "Sell Common Gear Drops")
  -- nil for anything that is not gear; bag and slot let it see soulbound
_G.BlackthornesFarmer.Butler:Advise(itemID)
  -- { goal, have, target, need }: the character playing's own goals
_G.BlackthornesEquipment.Butler:Worn()
  -- { { key (GUID), worn = { [itemID] = count }, at } }: each character's
  --   worn gear, for All Characters (see "Search that knows words")
_G.BlackthornesPets.Butler:Advise(itemID)
  -- { eats, buff, hours, count }: hours is for all the food carried and
  -- only a rough guess, so Butler shows it and never sells food on it
  -- With Pets' Food to Keep ticked, also keepAll (the number kept), keep
  --   (how many of this item stay) and extra (the rest): see "Food to Keep"
```

The restock list (2026-11-26, `Logic/Restock.lua`) also reads
`_G.BlackthornesTS.Butler:MakersOf(itemID)` (who on the account can craft
it: `{ recipeID, name, per, makers = { { key, name, short, playing } } }`)
and `_G.BlackthornesTS_API.GetPrice(itemID)`, inside a pcall, read only.

Each sister's `CLAUDE.md` lists its call under "What Butler calls here".
If one changes, change `Logic/Sisters.lua` and `Logic/Verdicts.lua` here
in the same breath. `Verdicts:Judge` keeps each item's verdict until
`Verdicts.version` moves, and `UI:Show` moves it (`Verdicts:Forget`), so the
sisters are asked once per item each time the window opens, never on a
redraw. How many of the item the bags hold (`Bags:Carried`) is part of the
kept key, since the sisters' answers move with it (an alt's `mailCount`, a
goal's `have`): only an item whose own count changed is asked again (eight
Medium Leather crafted one at a time were mailed as one, 2026-10-11). Fill
mail calls `Verdicts:Changed(true)` first, so the click sends what the alt's
queue wants then (`tools/test_mailcount.lua`). The verdicts they feed, in order, are at the top of
`Logic/Verdicts.lua`. Soulbound green or better gear is never put under
Sell: Disenchant, or Look at it. `/bbutler probe` says which sisters are
loaded and which answer Butler.


Butler judges again when Tradeskills' prices move (2026-11-25, a player's
report): `Verdicts:PricesMoved`, at the top of `Judge` and `Groups`, reads
`_G.BlackthornesTS.Prices.changes` (a number Tradeskills bumps on every
price it writes, read with rawget, no call) and bumps `Verdicts.version`
when it changed. Before, Wait kept the prices from before a scan while the
tooltip line asked again, so the two showed different numbers. Tested in
`tools/test_waitprice.lua`. If Tradeskills renames `Prices.changes`,
change this too.

## Bought to disenchant

The owner asked (2026-10-11) for items bought on the auction house to
disenchant to be marked, easy to break, and followed by Butler.
Tradeskills keeps the marks, account wide (its `Logic/DisenchantBuys.lua`:
a buy after a search from its Disenchanting tab, or marked by hand), so
mail and the bank keep them. Butler reads `bought` from Advise
(`Verdicts:Bought`, rule `bought`, after the sisters' Keep; an item marked
bought is never an alt's upgrade, 2026-10-13): Disenchant whatever
else it would fetch, Mail to the enchanter when this character can't, else
Look at it. Bought rows head their group, their reason in violet; the
right-click menu's "Bought to disenchant" marks or unmarks through
`Sisters:MarkBought` (shown only with Tradeskills).

The Disenchant button (`Logic/Disenchanting.lua`) is a secure button like
Sell, inside the window out of combat (`UI:Dock`) on the Disenchant
heading, or at the foot left of the Sell or errand buttons when that is out
of sight (`UI:FootRoom` calls `Disenchanting:Update(room)`). It shows
on Your bags while something is under Disenchant (only Tradeskills puts
it there, for a character that can break it; Forever's spell checks can
say no for one that can, 2026-10-15), casts the spell by its client name
(`Disenchanting:SpellName`), and `/bbutler probe`'s "disenchant" line says
why it shows or not, and casts once a click: its PreClick aims the spell at the next
slot (bought first) through `target-bag`/`target-slot`, re-reading the slot
and its verdict first, never a "/use" macro (that equips when the cast does
not start). Hidden, its aim emptied, in combat.

## Upgrades kept: one copy

Gear Equipment calls an upgrade for the character playing ("now" or
"later") is kept only as many copies as it wears: one, two rings or
trinkets (`Verdicts.Wears`). `KeptUpgrade` hands `{ wear }` to
`Verdicts:Groups`, which judges the rest again past it
(`Judge(entry, nil, pastKeep, true)`, `pastWear`), so they go to the
auction house, a vendor or wherever they belong (a player's five robes
were all kept, 2026-10-18). Counted by link, so two random suffixes are
each kept; soulbound copies are kept first. Tradeskills' Sell list holds
the same number (its `SisterKeeps`). Tested in
`tools/test_upgradecopies.lua`.

## Does Butler keep this copy (2026-12-29)

`Verdicts:KeepsCopy(itemID, bag, slot)` answers Tradeskills' Sell Marked and
Disenchant Next for one bag slot: true, false, or nil when it can't say.
Keep the name and the answers stable. It goes by the same verdicts the
window shows (`Groups`), so a new rule that says Keep or Bank is left alone
there with no change in Tradeskills.

- An alt's share that goes in the mail while the rest stays carries
  `keepsRest` on its `extra` and its row, and is true here. A new rule that
  mails some and keeps the rest sets it too.
- "Vendors won't buy it" is false: nobody asked to keep it.
- Butler's window is often shut when it is asked, so `Bags:ReadNow` reads the
  bags once after each change. The next `Bags:Scan` still redraws.

Tested in `tools/test_keepscopy.lua`.

## Quest items that trade

A player's report (2026-11-10, the owner said build it): a quest item that
can go on the auction house was kept as "Quest item" and never followed
Always mail or Auction. Now `STEPS.quests` keeps a quest item only while an
open quest needs it (`Quests:Reason`), it is bound (`entry.bound`), or it
binds on pickup or as a quest item (`Verdicts.QuestItemTrades`, bind type
1 or 4; nil until the client loads it, which keeps it). Anything else
falls through to the usual rules: the lists, the bank alt, mail, auction,
sell or Look at it. An item that starts a quest is always kept. The trash
can, Swap When Full and selling still guard quest items as before. Tested
in `tools/test_tradequestitems.lua`.

## Always sell and upgrades

The owner asked (2026-10-13) that an item on the Always sell list that is
gear Equipment calls an upgrade to wear now (`upgrade == "now"`) is not
sold: `Verdicts:Decide` shows it as Look at it, "On your Always sell list,
but it's an upgrade for you", and the list keeps it. Back to Sell once it is
no upgrade. It keeps what a Farmer goal or this character's craft queue
still needs too (the owner, 2026-10-14), "On your Always sell list, but
your goal needs N more" or "... your craft queue needs N", and sells
again once nothing does. Tested in `tools/test_sellupgrade.lua`.
Another character's queued craft gets its share first (`Verdicts:AltCraftShare`,
Tradeskills' `mailTo`/`mailCount`), from the Always sell list, a learned
keep and an item no vendor buys alike (a player's alchemist was never sent
its materials, 2026-10-14); soulbound and the character playing never.
Tested in `tools/test_altcraftfirst.lua`.

## Equipment's backup weapon set is kept

The owner said build it from `equipment-backup-set-shown` (2026-11-27),
after Butler said Disenchant for the off hand of his Equipment backup set.
Equipment's Advise answers `backup = true` for a piece of that set
(`Backup:InSet`, with "Backup Weapon Set:" ticked in Equipment, or the set
beating what is worn). `STEPS.sets` (always first) then says Keep, "Kept
for your backup set.", unless the player marked it on an Always list
(`Choice`), so it is never sold, auctioned, broken or mailed. Its square
wears a `backup` mark (`BagView:Marks`, after `upgrade` in
`BagWindow.MARK_ORDER`): crossed swords tinted blue (`BagWindow.SWORDS`,
`SWORDS_COLOR`), like Equipment's own bag mark; `ShowMark` puts the colour
back for every other mark. Tested in `tools/test_backupset.lua`.

Equipment's Off Spec gear is kept the same way (2026-12-02, a Discord
report on Equipment 2.5.0: Off Spec boots taken as a quest reward went
under Look at it). Equipment's Advise answers `offSpec = true` for a piece
of the Off Spec's outfit; `STEPS.sets` says Keep, "Kept for your Off Spec
gear.", unless an Always mark wins. No bag mark. Tested in
`tools/test_offspecset.lua`.

## Soulbound gear your class can never wear

A player asked (2026-11-10, the owner said build it): soulbound green or
better gear went to Look at it even when nothing was left to weigh. Now
`Verdicts:Best` says Sell when Equipment's Advise says `never` (this class
can never wear it; never for mail or plate learned later, Best Armor Only
or a hidden untrained weapon), Tradeskills answered, a vendor pays for it,
and the disenchant value is known and lower (else Disenchant wins) or this
character can't disenchant. With Tradeskills missing or the disenchant
value not known yet, it stays Look at it. Selling is still the Sell button.
Tested in `tools/test_sisters.lua`.

## Wait for a better price

The owner asked (2026-10-13) for items to auction to be folded away while
the auction house pays well under their usual price. In `Verdicts:Best`,
an Auction verdict becomes `wait` ("Wait for a better price") when
Tradeskills' `auctionNow` is under `Verdicts.LOW_NOW` (0.85) of `auction`;
the row keeps its usual worth. The group sits after Look at it and starts
folded on every character (`UI.FOLDED_AT_FIRST`, `UI.IsFolded`): an
opened one is saved as `folded.wait = false`. Nothing is sold or deleted.
It waits too when Tradeskills' Sell list would refuse it as a loss
(`belowCost`, what one costs to make, set only while "Recommend selling at
a loss" is off there; a player saw Butler say Auction for a craft
Tradeskills called a loss, 2026-10-13). A better way (disenchant) still
wins. Tested in `tools/test_waitprice.lua`.

Why it waits and Sell Anyway (the owner said build it from a mockup,
2026-11-14): the wait verdict's extra carries `wait = { short, cost, now,
usual, auction }`. The row shows `short` ("Costs more to make" or
"Usually X, now Y") in amber with a Sell Anyway button, its hover lists
Costs to Make:, Sells for Now: and Usual Price: (`UI.WaitLines`), and
Sell Anyway leads the right-click menu. `Verdicts:SellAnyway(itemID)` moves
it to Auction until `AUCTION_HOUSE_CLOSED` (`Verdicts.sellAnyway`, memory
only, `SoldAnyway`, `ClearSellAnyway`). Tradeskills' auction house drawer
reads, in a pcall, read only, `_G.BlackthornesButler.Verdicts:Waiting(itemID,
bag, slot)` (`{ short, reason, cost, now, usual }` or nil) and calls
`SellAnyway` and `SoldAnyway`; keep them stable, or change Tradeskills'
`UI/PostPanel.lua` too.

## Levelling Enchanting with your own greens

The owner asked (2026-10-13): a green that isn't crafted and breaks into a
material the character's own Enchanting still lacks for a guaranteed skill
point goes under Disenchant. Tradeskills works it out (its Advise's
`forEnchanting`: `{ recipe, material, materialName, short, yield }`,
the orange recipes known, cheapest first, less what the character owns in
bags, bank and mailbox) and `Verdicts:ForEnchanting`, rule `levelEnch` after the
sisters' Keep and Bought to disenchant, says Disenchant, "To level
Enchanting: RECIPE needs MATERIAL", whatever a vendor or the auction house
pays. Only while this character can break it, only greens. Once the
greens picked so far should give `short` (`yield` each), `Verdicts:Groups`
judges the rest again without it (`Judge(entry, true)`), so it stops at
enough. It wins even when the auction house pays more (the owner,
2026-10-17: a skill point beats a better sale), but only up to twice as
much (the owner, 2026-11-10, a player's green worth 20s at a vendor was
broken for 4s of essence): when a vendor or the auction house pays more
than `Verdicts.SKILL_LOSS` (2) times the disenchant value
(`SellsForMore(entry, said, unit, times)`, asked in `STEPS.levelEnch`),
the green goes on to its best price. "Always Disenchant" lifts the limit. The player still clicks
Disenchant. Tested in `tools/test_levelenchanting.lua`.

## Always disenchant

The owner asked (2026-10-17): a green that sells for more than it breaks
into goes to Auction (the best price does that already), unless it gives
a skill point (above), and the player can say to break it anyway. The
right-click menu's "Always disenchant" (green or better only) puts it on
the player's Always disenchant list (`alwaysDisenchant`, `[itemID] =
true`, account wide, never rename it; `Verdicts:Choice` "disenchant").
Rule `disenchantList`, after the Always sell list: Disenchant when this
character can break it, else Mail to the enchanter Tradeskills names,
else Look at it; an upgrade to wear now is Look at it. Tested in
`tools/test_alwaysdisenchant.lua`.

## Always auction

A player asked for an auction choice, the owner said build it
(2026-11-12): the right-click menu's "Always Auction" (under Always Sell,
hidden for a soulbound item not on the list) puts an item on the
player's Always auction list (`alwaysAuction`, `[itemID] = true`,
account wide, never rename it; `Verdicts:Choice` "auction"). Rule
`auctionList`, after the Always sell list ("Always Auction List:" on the
Order page): Auction, at Tradeskills' auction price when it has one,
even when a vendor pays more. An upgrade to wear now and a soulbound
copy are Look at it; another character's queued craft takes its share
first; a Farmer goal or this character's craft queue keeps it. Posting
is still done by hand or with Tradeskills; there is no post button yet.
Tested in `tools/test_alwaysauction.lua`.

## Reset This Item

The owner asked (2026-11-15): one right-click line clears every choice the
player made for an item. The item menu's old "Let Butler Decide" row is
now **Reset This Item** (`menu.decide`), shown on every item (the
owner, 2026-11-15); with nothing to reset
(`Verdicts:HasOwnChoices(itemID)` false) it is dim and a click does
nothing (`menu.decide.empty`). The first click
arms it to a red "Confirm" for `UI.CLEAR_ARMED` seconds (`UI.ArmClear`,
which reads `idleText`), the second calls `Verdicts:ResetItem(itemID)`
and chat says "Butler will decide for NAME again." It clears, for that
item only: the Always keep, sell, auction, bank, disenchant and mail
lists, what Butler learned, this character's Keep on This Character,
Keep Across Characters, `noUpgradeMail[itemID]` and Sell Anyway. Global
settings, other items, other characters' keep numbers, list rules,
`noUpgradesFor`, `upgradeMailed` and Tradeskills' Bought to disenchant
mark stay. No new saved key. Tested in `tools/test_resetitem.lua`.

## Craft When It Pays More

A player asked, the owner said build it (2026-10-19, from a mockup, words
approved): Butler says when a craft the character knows earns more than
selling. Off unless ticked: "Craft When It Pays More:" under CRAFTING on
the Selling page (`craftPays`, account wide, never rename it) and `/bbutler
craft on|off` (typed only, set straight in `ns.commands`, so it is not in
the help line). In `Verdicts:Best`, after the best price is worked out,
`Verdicts:CraftPays` asks Tradeskills, inside a pcall, read only:

```lua
_G.BlackthornesTS.Butler:CraftFor(itemID, carried)
  -- { recipeID, name, itemID, per, crafts, perItem, needs = { { itemID, count } } }, or nil
_G.BlackthornesTS.Butler:QueueCraft(recipeID, crafts)   -- true, or false and why
```

An item goes under Craft, the first group, only when one made into it is
worth `Verdicts.CRAFT_MARGIN` (1.1) times the best price and the stack
gains at least `CRAFT_LEAST` (200) copper: "Make NAME, about X more than
selling it", or "(needs 2 Maple Seed)" for materials the bags lack. The
row's worth is that gain (`row.craft.gain`). Everything kept before the
best price still wins. The Craft heading's **Queue** button
(`UI:QueueCrafts`) calls `QueueCraft` once a recipe, for the most any row
makes, and says "Added N crafts to your Tradeskills queue." Nothing is
made, sold or moved by it. Tested in `tools/test_craftpays.lua`. If
Tradeskills changes either call, change `Sisters:CraftFor` and
`Sisters:QueueCraft` too.

Craft Details (the owner said build it from a mockup, 2026-11-14): with
"Craft Details:" ticked under TOOLTIPS on the General page
(`craftDetails`, account wide, off unless ticked, never rename it;
`/bbutler craftdetails [on|off]`, typed only), Butler's tooltip line for a
Craft row reads "Butler: Craft PRODUCT" and a grey line under it says
"With NAME." (the craft's other materials carried, from Tradeskills'
`others`), "Needs N NAME." (its `needs`) and "About X more than selling
it." (`VerdictTip.CraftWhy`). Direct crafts only. `CraftFor` gives
`others = { { itemID, count } }` since that day; without it the "With"
part is left out. Tested in `tools/test_craftdetails.lua`.


## Disenchant greens here

The owner asked (2026-10-14) for an option, off unless ticked, that on the
character set as the disenchanter says Disenchant for every green,
whatever it is worth. `Verdicts:GreensHere`, rule `greensHere` after Bought to
disenchant and Levelling Enchanting: with "Disenchant greens here" ticked
(Selling page, DISENCHANTING; `disenchantGreens`, account wide, never
rename it; `/bbutler greens [on|off]`), a green this character can break
goes under Disenchant when Tradeskills' Advise says `youDisenchant` (the
character playing is the one its Mail page names, typed or picked) and
not `crafted`. Everything kept before it (sets, lists, quest items,
upgrades and tools, goals, the craft queue, an alt's craft, pet food)
still wins; other characters keep the usual verdicts. A green that a
vendor or the auction house pays more for goes on to its best price, as
for Tradeskills' disenchanter (`BreakIt`, `SellsForMore`), unless "Always
Disenchant" is ticked (2026-10-20: a green worth 4s at auction was broken
for 1s 35c). Tested in `tools/test_disenchantgreens.lua`.

## Tradeskills' disenchanter

The owner asked (2026-10-11) for Butler to follow Tradeskills' disenchanter
setting (its Settings, Mail page: "Disenchanter" and "Mail gear up to").
Advise's `disenchanter` names that character when Tradeskills' own Mail
page would send the item there (its `QueueMail:GoesToDisenchanter`: green
up to the quality picked, can be disenchanted, never bind on pickup or an
upgrade for the character playing, and crafted gear only when its craft queue
marked it Disenchant). For crafted gear Advise also gives `disenchanterCount`,
how many were marked (2026-12-30): `Verdicts:Groups` mails that many and
judges the rest with `pastMark`. Marked crafts skip `BreakIt`. `Verdicts:ForDisenchanter`, rule `disenchanter`
after the sisters' Keep and Bought to disenchant, puts it under Mail to
that character, whatever the auction house or a vendor pays; a soulbound
copy and the character playing never get it. With nobody typed there,
Tradeskills picks the alt with the most Enchanting (more than the
character playing; its "Pick one for me", 2026-10-11), so Advise names
that one; with that unticked too, nothing changes. Since 2026-10-16 (a player asked) this takes an item only when breaking it pays at least what
a vendor or the auction house would (`Verdicts:SellsForMore`, the auction
counted as `Best` counts it), unless "Always Disenchant" on the Selling page
is ticked (`disenchantAnyPrice`, account wide, off unless ticked, never
rename it). Levelling Enchanting no longer waits on it (2026-10-17) unless a sale pays more than twice as much (2026-11-10). Disenchant greens here still takes every green. Tested in `tools/test_disenchantermail.lua`.

## The bank alt

A player asked, the owner said build it (2026-10-14): whole kinds of items
mailed to one of the player's characters, to sort out later.
`Logic/BankAlt.lua`: the player picks the character (`bankAlt`, full name,
nil off; one for each realm and side since 2026-12-22, below) and ticks kinds read from the game's own item types
(`GetItemInfoInstant` class 7 and its subclass: cloth, leather, ore and
stone, herbs, meat, elemental, enchanting, other trade goods; and green
or better gear that binds when worn, `bindType` 2), kept in
`bankAltKinds[kind] = false` for each one unticked. With Tradeskills,
everything on one shopping list goes too (`bankAltList`, its name;
Tradeskills' `Butler:Lists()`, read once per `Verdicts.version`).
`bankAltWhen` is where it sits: "first" (Before Everything: whatever
`best` or `look` says), "vendor" (Before a vendor: only Sell and Look at it) or
"leftovers" (only Look at it). `Verdicts:Decide` asks `BankAlt:Verdict`
after `Best`, so the player's lists, sets, quest items, the sisters'
Keep, an alt's queued crafts and every other mail come first; greys
still sell, soulbound stays, and nothing goes to the character playing.
The rows are Mail to the bank alt, so Fill mail sends them. A character on the player's other account can be typed (2026-10-16:
"Type a Name:" on the page, or `/bbutler bankalt Full Name`;
`BankAlt:TypeName` wants first and last unless it is one of this
account's characters, and `BankAlt:IsKnown` turns the Send To name amber
when it is not). Auction Items (a player asked, the owner said build
it, 2026-10-22): with "Auction Items:" ticked under WHAT GOES THERE
(`bankAltAuctions`, off unless ticked), whatever Butler's final word is
Auction goes to the bank alt too, whatever its kind and in any When;
Wait, Sell and the rest stay, and a stack worth less than its share of
a mail's postage stays (`BankAlt.StackPostage`: `Funds.POSTAGE` over the
12 stacks a mail holds, about 3c; the owner, 2026-11-09, after a player's
cheap stacks all stayed; `BankAlt:Verdict`'s `worth`, `MayTake`). Full Stacks Only (a player asked, the owner said build it,
2026-11-02): with "Full Stacks Only:" ticked under WHAT GOES THERE
(`bankAltFullStacks`, off unless ticked), `MayTake` lets only full
stacks go (`BankAlt:FullStack`: the count reaches the item's stack size;
an item that doesn't stack, or one the client can't size yet, goes), so
smaller stacks stay in the bags. It covers every Always mail item too,
whoever it goes to (2026-11-07 for the bank alt, 2026-11-11 for anyone,
players' reports): a short stack is Keep, "On your Always mail list,
waiting for a full stack" (`STEPS.mailList`), and so is a mail Butler
learned, "You usually mail this to NAME, waiting for a full stack"
(`STEPS.mailHabit`; both ask `Short` in `Logic/Verdicts.lua`). Queued
crafts' shares, upgrades and the disenchanter still go as they are. All account
wide, never rename them. A BANK ALT page in Settings and `/bbutler
bankalt [Full Name|off|first|vendor|leftovers]`. Tested in
`tools/test_bankalt.lua`.

Each kind to its own character (a player asked, the owner said build it
from a mockup, 2026-11-09): beside each kind's tick box under WHAT GOES
THERE a drop-down picks Bank Alt (the usual), one of the player's
characters on this realm and side (`Errands:Characters`) or Type a
Name... (`BankAlt:TypeKindTo`, the same whole-name rule as `TypeName`).
Kept account wide in `bankAltKindTo[kind] = full name` (nil is the bank
alt, the table made only when one is picked; never rename it).
`BankAlt:Takes` sends a ticked kind with its own character there
(`OwnTarget`, `MayTakeFor`), even with no bank alt set (`BankAlt:Active`
keeps the rule on), under the same When, Full Stacks Only, bound, grey
and `IsMe` rules; the row reads "Cloth, for NAME". On the character a
kind points to (`BankAlt:Stays`) the bank alt rule passes the item by,
so the usual rules decide it there. The shopping list and Auction Items
still go to the bank alt. `/bbutler bankalt` lists the kinds with their
own character. Tested in `tools/test_bankalt.lua`.

One bank alt for each realm and side (the owner's pick, 2026-12-22): a
pick is saved in `bankAltHere["<server>:<side>"]` (the server from the
playing character's GUID; the full name, or false for Nobody; never rename
it). `bankAlt` is now read only: `BankAlt:Name` falls back to it where no
pick was made, unless it names one of the player's own on another realm or
side (`Errands:Elsewhere`). Always ask `BankAlt:Name()`, never `db.bankAlt`.
Each character's own save keeps its "server:side" (`bankAltPlace`), written
at login, so the pick still counts after a reload in a dungeon, where the
GUID can't be read. Without either, `SetName` keeps nothing and says so. The kinds' own characters are still one for the account. Tested in
`tools/test_bankaltplace.lua`.

Store in Bank (a player asked, the owner said build it 2026-11-17, from a
mockup; he picked the label "Store in Bank:" over "Put Away in the
Bank:"): the last row under WHAT GOES THERE, off unless ticked, saved
account wide as `bankAltStore` (never rename). Ticked, on the bank alt
itself, and on a kind's own character for that kind, each ticked kind
gets Bank (`BankAlt:StoreHere`, first in `BankAlt:Verdict`), so Move to
bank puts it away; the row reads "Herbs, for the bank". Same When as
mailing; greys, soulbound and the player's own lists still win; the
shopping list and Auction Items are not stored. Other characters mail as
before. Tested in `tools/test_bankalt.lua` (11).

## All characters

A player asked for an account-wide inventory and the owner said build it
as the next phase (2026-10-10). The window's second view (`UI.view =
"all"`, the header's All characters button, `/bbutler all`, a Settings
button) lists every character's items with a search box: who has each,
how many in all, and a click opens a line per character with bags, bank
and mail and how old that read is. `Logic/Everyone.lua` builds it from one
call to Tradeskills, which already saves every character's bags, bank and
mail, inside a pcall, read only:

```lua
_G.BlackthornesTS.Butler:Holdings()
  -- { { key, name, short, realm, faction, isCurrent, linked,
  --     bags, bank, mail ([itemID] = count copies), bagsAt, bankAt, mailAt } }
```

Only characters on the realm and side of the one playing are listed
(the owner, 2026-10-26): `Everyone.SameSide(entry, me)` is the one test
All characters (`Everyone:Read`), Who has it (`WhoHas.Build`), the Bags
window's gold (`BagView.Gold`), the Always mail picker
(`Errands:Characters`), Equipment's alt names (`Errands:NameOf`) and the
gold fund (`Funds:Characters`) ask. The one playing, under any of its
records, always passes and counts once; a realm or side Tradeskills does
not give (nil or "?") is not held against a record, except that one
account's characters on another server (the server part of the GUID
key) are another realm, so a character made since Forever 1.60.1 blanked
the realm name is not listed with another realm's (2026-11-25; a linked
account's characters, `linked`, are not judged by server). Tradeskills
puts right saved realms it guessed from another server
(`Config:MendGuessedRealms`). Nothing saved changes. Tested in
`tools/test_samerealm.lua`.
The playing character's bags are Butler's own read (`Bags.slots`), the
freshest there is. Without Tradeskills (or when it raises) the view shows
only those bags and says so. Butler saves nothing for this view. Smooth
play: built only while shown, again when `Bags.version` moves or the window
opens, 300 counts and 40 new names a frame (`Everyone.BUDGET`,
`NAME_BUDGET`); a name the client has not loaded shows as "Item N", sorts
last and is filled in by `Everyone:NamesArrived` after `Items:Loaded`'s
burst. Search filters the built list. Your bags has its own box in the same
place (the owner said yes, 2026-10-13; `UI.bagSearch`, `UI:BagSearch`,
`UI.RowMatches`): by name or item ID, matches under their groups even when
folded, the ammo, jobs and gold lines left out while it has words, and
each view keeps its own words. Tested in `tools/test_bagsearch.lua`. The Sell button stays off in this
view, and a vendor opens the window on Your bags. Tradeskills'
`CLAUDE.md` lists `Holdings` under "What Butler calls here"; if it
changes, change `Logic/Everyone.lua` too.

## Search that knows words

The owner said build it, 2026-11-26, from the mockup (improvement 5).
Every search box (All Characters, Your Bags, the Bags window) reads words
as well as names through `Logic/SearchWords.lua`: `SearchWords.Parse(text,
characters)` reads what was typed once a redraw, `SearchWords.Match(query,
item)` asks of each item. Kinds: gear, boe, bound, quest, materials,
food, grey, upgrade, worn, on auction; money with over and under ("over
1g", "under 50s", "1g50s", "2 gold", a bare number is gold); "level 30 to
40" (required level, else item level); a character's first or whole name
(what they hold, All Characters and the Bags window's Everyone tab only).
Words left over must all be in the item's name, any order. A kind's own
word in a name still finds that item ("quest" finds Sealed Quest Note), so
no name search finds less than before. Each line of words is a locale key
with commas (`L["gear, armor, weapon, weapons"]`), and the English always
works too. `SearchWords.Fold` lowers Latin accents and Cyrillic capitals,
which string.lower does not, and a number touching another script is
parted from it, so "超过1金" reads.

Hovering a search box lists the words ("Words Butler Knows:",
`SearchWords.AttachTip`). All Characters has chips over its list
(`SearchWords.CHIPS`: Gear, Binds When Worn, Materials, Quest, Food,
Upgrades, Worth Over 1g, On Auction); several can be lit and an item must
pass all of them and the words; Clear Search lets them go
(`UI.chipsOn`, session only, nothing saved). The footer says "N of M
items" while it filters.

Two more places per character in All Characters (`Everyone.PLACES` now
`bags, bank, mail, worn, auction`), each in the total and the holder line:
worn gear from `_G.BlackthornesEquipment.Butler:Worn()` (`{ { key, worn,
at } }`, matched by key, the one playing by `UnitGUID` too;
`Everyone.ReadWorn`) and items on auction from Tradeskills' `Holdings()`
`auctions` and `auctionsAt` (listings not yet ended). Both read only, in a
pcall, once a build; nothing without that addon. Worth is a vendor's price
for greys, else the best of a vendor and `BlackthornesTS_API.GetPrice`;
worth and upgrade answers are kept until `Verdicts.version` moves, item
facts for the session. Tested in `tools/test_searchwords.lua`.

## At the mailbox and the bank

The plan's next phase (the owner said start, 2026-10-11).
`Logic/Errands.lua` watches `MAIL_SHOW`/`MAIL_CLOSED` and
`BANKFRAME_OPENED`/`BANKFRAME_CLOSED`, and the window comes up on Your bags
at every mailbox, and at the bank when there is something to do there
("Open at a mailbox" `openAtMailbox`, "Open at the bank" `openAtBank`,
account wide, on by default; `/bbutler mailbox` and `/bbutler bank` toggle
them), going when it closes. A window already up when a mailbox opens
belongs to the mailbox too, and walking away is also heard as
`PLAYER_INTERACTION_MANAGER_FRAME_HIDE` (mail or banker), in case the
client says that without `MAIL_CLOSED` (a player found the window left up,
2026-10-11).

Butler takes over the mailbox from Tradeskills' mail panel (the owner
picked it, 2026-10-11): while Butler's window is up at a mailbox,
`Errands:TellTradeskills` calls, inside a pcall and only when it changes,

```lua
_G.BlackthornesTS.Butler:Mailbox(covered)   -- true: its mail panel steps aside; false: it comes back
```

so closing Butler's window brings Tradeskills' panel back. Keep it stable;
Tradeskills' `UI/QueueMailPanel.lua` reads it.

- **Fill mail** fills the game's Send Mail page with the Mail group for one
  character a click (most items first; `Errands.filled` per visit), through
  `_G.BlackthornesTS.Butler:FillMail(name, items)` (Tradeskills'
  `QueueMail:Fill`). Mail rows carry `mailTo` and `mailCount`
  (`Verdicts:Decide`'s fifth return), and `Errands:Recipients` adds every
  item a Jobs mail step for this character names, so the mail holds what
  that line says (two herbs a Farmer goal kept were left out, 2026-10-13).
  An alt's queued craft also comes before a Farmer goal in
  `Verdicts:Kept`. A mail holds 12 stacks, so Fill mail puts the items taking the
  fewest stacks first (`Errands.FewestStacksFirst`; cheap vials were
  always last and left out, 2026-10-13), and once that mail goes,
  `Errands:Sent` fills what did not fit into the next one to the same
  character (`OnSendMail` counts what went). Tested in
  `tools/test_mailoverflow.lua`. The button sits on the first line
  that mails each character (the owner asked 2026-10-12, as Log out sits on
  the next character's line): a Jobs mail step, a gold top-up or a Mail
  row, set by `UI:PlaceMail` each time the lines are built (`UI.fillRows`,
  the row's own `row.action`, `Errands:FillMail(to)`). Only a character
  whose lines are all folded away keeps it at the window's foot. The
  player presses Send; Butler never
  sends, hooks or moves the mail frame. There are no mailbox Take buttons
  (the owner had them removed from Tradeskills; never add them unasked).
  Nothing is ever mailed to the character playing (a player found Fill
  mail addressed to themselves, 2026-10-11): `Errands:IsMe` (through
  `Verdicts:IsMe`) knows every name of it, from each `Holdings()` entry
  marked `isCurrent` or `playing`, and an Always mail entry, a `mailTo`,
  an `enchanter` or a gold top-up naming it is kept instead; Fill mail
  asks it once more last.
  Tradeskills' `FillMail` refuses it too, and its third return, the full
  name filled in, is what the chat line says.
  A character on the player's other account can be named too (the owner,
  2026-11-07, a player with three accounts): with Tradeskills' Share
  Craft Queue ticked on both accounts, its `mailTo` and a mail step in
  `Jobs()` can name a linked character (same realm and side) whose own
  queue needs the item. Butler takes the full name as for any alt; a
  linked character never gets a line of its own (no Log out). Tested in
  `tools/test_linkedmail.lua`.
  An item both this character's queue and an alt's want is a Mail row
  (2026-10-11, the owner: Butler handles queued crafts made on another
  character): `mailCount` is what Tradeskills spares once this
  character's crafts are kept back, so Fill mail sends that and the rest
  stays; with nothing to spare it is Keep. The Always keep list gives way
  to it the same way (`Verdicts:ForAltCraft`): the alt's share is a Mail
  row and the list keeps the rest. The Always bank list does not.
- **An alt's upgrade** (Equipment's `alt`, the owner asked 2026-10-11)
  is offered only while "Mail upgrades to your characters" is ticked
  (`altUpgrades`, account wide, off by default, never rename it;
  `Verdicts:AltUpgradesOn`, `/bbutler altupgrades`, Settings > Selling;
  the owner, 2026-10-13). Then it goes to them only as many as they wear: one, two for rings and trinkets
  (`Verdicts.Wears`, from the item's equip slot). `Verdicts:Groups` hands
  out copies in bag order, and a copy past that is judged again as if no
  alt wanted it (`Judge(entry, true)`), so it lands under Sell, Auction or
  wherever it belongs (a player found two pairs of pants in one mail).
  Clicks that act on a slot ask `Verdicts:VerdictOf(entry)`, the verdict
  the window shows, not `Judge`. Once a mail Butler filled goes, its alt
  upgrades are kept in `upgradeMailed[itemID] = { to, count, at }`
  (account wide, never rename it) and not offered again to that
  character for 30 days (`Verdicts.MAILED_KEEP`, when unclaimed mail goes
  back). Tested in `tools/test_altupgrade.lua`.
- **Holding an upgrade back** (the owner asked 2026-10-12): right-click a
  Mail upgrade row (`row.upgrade`) for "Don't mail this to NAME"
  (`Verdicts:HoldUpgrade`, `noUpgradeMail[itemID][name] = true`) or
  "Never mail upgrades to NAME" (`HoldAllUpgrades`, `noUpgradesFor[name]
  = true`), account wide by full name; never rename either. The alt
  branch skips a held item (`Verdicts:UpgradeHeld`), so it gets its next
  verdict and Fill mail leaves it. Settings > Keep > Upgrades for your
  characters lists them under "Characters That Get Them:" (the owner
  asked 2026-11-27, mockup butler-upgrade-mail-list; it replaced a name
  picker and a Mail Them Upgrades box): one tick a character on this
  realm and side (`Errands:CharacterEntries`), never the one playing,
  plus any name still held back. Unticked is `noUpgradesFor[name]`, so
  old choices carry over. Level and class come from Gold Goals' notes
  (`SettingsUI.LevelClass`); a row with single items held back shows
  "Undo N" (`SettingsUI:SyncUpgradeList`). `/bbutler upgrademail` lists
  them and `upgrademail undo NAME` undoes both. Tested in
  `tools/test_holdupgrade.lua`.
- **Fill the next mail** (the owner's goal, 2026-10-11: do the work for
  the player): once a mail Butler filled goes (`MAIL_SEND_SUCCESS`, with
  `Errands.sending` set by `FillMail`), `Errands:Sent` waits
  `Errands.NEXT_DELAY` for the bags, then fills the next character's, or
  says that's all. Only while the window is up at the mailbox and out of
  combat; a mail sent by hand fills nothing, and `MAIL_FAILED`
  (`SendFailed`) offers the same character again. "Fill the next mail"
  (`fillNext`, account wide, on unless unticked, never rename it;
  `/bbutler fillnext`). The player still presses every Send.
- **Always mail to** (the right-click menu, asked 2026-10-11) puts an item
  on the player's **Always mail** list for one of their characters
  (`alwaysMail`, `[itemID]` = the character's full name, account wide,
  never rename it; one saved as "Ana S." before names were whole is read
  as the full name by `Errands:FullName`, and left as saved):
  it goes under Mail addressed to them, all of it, less what this
  character's own queued crafts need (Tradeskills' `need`; the owner,
  2026-10-14): with the queue needing it all it is Keep, otherwise only
  the rest is mailed (`tools/test_alwaysmailqueue.lua`). On the character
  it names, it has arrived: the usual rules decide it there and only that
  character's own keep holds it (the owner, 2026-10-18; the local `Choice`
  in `Logic/Verdicts.lua` drops it, `Verdicts:Choice` still says mail), and
  the bank alt never takes it on, so it can't bounce back. The characters are
  Tradeskills' `Holdings()` on the same realm and side
  (`Errands:Characters`), so the choice shows only with Tradeskills;
  soulbound items are never offered and are kept if already listed.
- **Move to bank** puts the Bank group away: a new verdict for the
  player's **Always bank** list (`alwaysBank`, `[itemID] = true`, account
  wide, never rename it; the right-click menu and `reset confirm` cover it).
- **Take from bank** brings out what this character's own queued crafts
  want, `_G.BlackthornesTS.Butler:FromBank()`, smallest stacks first until
  each count is covered. Since 2026-12-29 that names the tools those crafts
  use too, when none is worn or in the bags, and `Advise`'s `need` is 1 for
  one in the bags, so it is kept while the queue uses it
  (`tools/test_crafttool.lua`). It also brings out bank gear Equipment's
  `Advise` calls an upgrade to wear now (the owner asked 2026-10-13;
  `Errands:BankUpgrades`, the best for each slot, two for rings and
  trinkets), read only while the bank is open and kept until `Bags.version`
  moves or `PLAYERBANKSLOTS_CHANGED`.

Both bank moves use `C_Container.UseContainerItem` (the selling test found
it works from addon code), one stack every `Errands.STEP`, each slot read
again first; a stack that does not move means the other side is full, and
the run stops and says so. Nothing in combat. The bank is read only for a
click.

A mailbox closed right after Send (2026-12-12): `Errands:Left("mail")`
forgot the filled mail, so when `MAIL_SEND_SUCCESS` came after the close
nothing was written down (a gold top-up was offered again; alt upgrades,
restock asks and disenchant notes were missed the same way). A mail
already sent (`Errands:SendUnderWay`: the SendMail hook saw Butler's
subject) is kept past `MAIL_CLOSED`, in `Errands` and in `Funds.waiting`,
until `Errands:Sent` or `SendFailed`; one only filled is forgotten as
before. Tested in `tools/test_funds.lua` (6). Not seen in the real game:
that the client still says `MAIL_SEND_SUCCESS` after the close.

## The name picker

A player compared mail features, and the owner said build it from a
mockup (2026-11-09), off unless ticked since 2026-11-10: a small Pick button right of the
game's To box on the Send Mail page opens LAST MAILED (the last name this
account mailed, from any character, never the one playing) and YOUR
CHARACTERS (`Errands:Characters`: this realm and side, whole names, the
one playing left out). A click puts the name in the box
(`SendMailNameEditBox:SetText`, the only call into the game's mail frames)
and closes the list. `UI/MailPicker.lua`: the button and list are Butler's
own frames on UIParent, placed by screen position beside the box
(`MailPicker.BoxSpot`), looked at every `LOOK` seconds only while a
mailbox is open; hidden in a fight, when Send Mail is not up, or when
there is nothing to list (without Tradeskills only LAST MAILED). The last
name is kept on `MAIL_SEND_SUCCESS` from a SendMail post-hook, not on
`MAIL_FAILED`. "Name Picker:" under MAIL AND BANK on the Errands page.
Saved, account wide, never rename them: `namePicker` (nil reads as off, so only a tick turns it on) and
`namePickerLast`. Tested in `tools/test_mailpicker.lua`.
The look asks `Picker:HasEntries()`, kept from the last read, not
`Entries()`: that asks Tradeskills' `Holdings()` (every character's bags,
bank, mail and auctions), and five times a second it lagged the mailbox
(2026-11-27). Read again at each `MAIL_SHOW`, when the list opens and
after a mail goes.

Last Mailed keeps to this realm and side (2026-12-12): the name is saved
for the whole account, so it showed on every character. `Picker:LastMailed`
leaves out one of the player's own characters elsewhere
(`Errands:Elsewhere`), and `Picker:Sent` keeps where the mail went from as
`namePickerLastFrom` ({ key, realm, faction }, account wide, never rename),
asked through `Everyone.SameSide` against `Picker.Here()`. A name saved
before has no place and still shows. `Errands:Elsewhere` now fills its
names in `AllNames`' own read, so it costs no extra `Holdings()`.

Covers "Postage:" (the owner's screenshot, 2026-12-03: the button sat over
half the word). The button's right edge sits just right of the game's
"Postage:" words and never past the cost (`SendMailCostMoneyFrame`), and it
widens to hide a long word whole, never back over the To box
(`MailPicker:CoverSpot`). The words have no name, so `MailPicker.PostageLabel`
finds them among the page's FontStrings by `POSTAGE_COLON`. Without either
it sits beside the box as before. Nothing on the game's page is hidden.
Tested in `tools/test_mailpicker.lua` (9).

## The gold fund

The owner asked (2026-10-11) for a minimum gold balance on his characters,
topped up by mail from a character with more. `Logic/Funds.lua`:
"Keep at least" on the Gold page of Settings (`goldMinimum`, copper,
account wide, nil when off; `/bbutler goldmin 50g`) and one character's
own amount (`goldMinimumFor[full name]`, 0 meaning it keeps nothing
back; the page's character picker, "They keep" and "Use the usual").
Never rename either. `Funds:Plan` reads Tradeskills' `Holdings()` (its
`gold` and `goldAt`, as last seen; live for the character playing) and,
for each character on this realm and side below its amount, biggest need
first, offers what the purse can spare above the sender's own amount, less
30 copper postage a mail. At a mailbox those are the Gold rows at the top
of the window (with how old each balance is), and `Errands:Recipients`
gives each its `money`, which Fill mail passes to Tradeskills'
`FillMail(name, items, money)`: with that character's items, or gold
alone. The player presses Send. Gold Butler filled and then saw leave the
purse (`Funds:Filled`, `PLAYER_MONEY`) is kept in `goldSent[key]`
(never rename it; the key is the character's GUID from `Holdings()`, so a
rename keeps it, with `name` on each note; a note kept under the full name
before 2026-12-15 is read too and moves to the GUID in `Funds:OnItsWay`)
and counted toward that character until its own record
shows it took it, or 30 days pass (unclaimed mail goes back), so it is
never sent twice; a note also goes once that character's mailbox was
read after the send holding less gold than it (`mailMoney`, `mailAt` from
`Holdings()`) or the character was cleared after it (`clearedAt`;
`Funds.Taken`). `/bbutler gold` lists everyone. Smooth play: the plan is
worked out only while the window draws it, again only when the purse
(debounced 0.2 s) or a setting moves. Tested in `tools/test_funds.lua`.


## Filling the quiver

The owner asked (2026-10-11) for Butler to offer to fill a hunter's ammo
pouch at a vendor that can, with the best ammo the character can use. `Logic/Ammo.lua`:
on a hunter (`UnitClass`), the weapon in the ranged slot (or main hand) is
a bow or crossbow (arrows) or gun (bullets), and the ammo bag is the bag
whose family holds arrows (quiver, 1) or bullets (ammo pouch, 2). At a
vendor, the window's first row is Ammo: the vendor's ammo of that kind the
hunter can use (`isUsable`, its level), most damage first (the tooltip's
"Adds X damage per second", read through the game's own
`AMMO_DAMAGE_TEMPLATE` so another language's line and decimal comma count,
the English words kept as a fallback; else item level), and how many whole lots fit
the bag's empty slots and the room left in its stacks of the same ammo.
The row's Fill button buys them, one `BuyMerchantItem(index)` (one lot)
every `Ammo.GAP`, each re-checked first; fewer lots when the purse is
short (said so), no button when it can't pay for one. The gold fund's
amount is only for mailing gold, never for spending (the owner,
2026-10-11), so Ammo and anything else that buys ignore it. A bag that
doesn't match the weapon, or no ammo bag, gets a row that says so and no
button; a full bag gets no row. `Ammo:Keeps` keeps the weapon's own ammo
out of Sell (rule `noValue`). No setting: it shows only where it can help. Not
yet seen in game; `/bbutler probe` has an ammo line. Tested in
`tools/test_ammo.lua`.

## Forever's game tables

The owner asked (2026-10-12) for the Forever client's own game tables to be
put to use in every addon. Butler's part is `Data/ForeverItems.lua`,
written by `tools/make_forever_items.py <folder>` from the client's
ItemSparse table (kept privately in the project's files, never committed;
rerun it when Forever's build changes, never edit the data by hand). It
holds only two things: `SELL[itemID]`, what a vendor pays in copper, and
`BAGS[itemID]`, the bag family of containers that hold only some things
(quivers, ammo pouches, soul, herb, enchanting, mining and skinning bags).
The live game always wins: `Items:SellPrice` takes the tooltip, then item
info, and only for an item the client has not loaded yet answers
`Items.TableSellPrice` (not kept, so the live price replaces it on
`GET_ITEM_INFO_RECEIVED`); `Ammo:Bag` and `FreeSpace.Read` read a bag's
family from the client and fall back to `Items.TableBagFamily(bag)` only
when it gives none. `/bbutler probe` has a "forever tables" line comparing
the two for each bag. Tested in
`tools/test_foreveritems.lua`.

The table fell behind (2026-12-14): it was last read in November, and the
release steps skipped Butler's fold-in because Butler has no play data. So
after build 71346 lowered Golem Heart and Maker's Spark from 2g 50c to 50s,
Butler still called an unloaded one worth 2g 50c, the same kind of stale
vendor price Tradeskills fixed in its PR 1794. The file now keeps the build
it was read from as `ForeverItems.BUILD` (the tool takes it from the folder
name, `build-71346`, and refuses a folder without one), and
`tools/test_foreveritems.lua` fails on a table older than 71346 or on those
two prices. Refresh it at every release whose live build is newer than
`BUILD`, as "Refresh shipped data".

An item the game can't load (2026-11-26, found reading the code, not seen
in game): the game answers `GET_ITEM_INFO_RECEIVED` for an item it does not
have too, and each answer judged every item again, which asked for the item
again, without end while a window was open. `Items:Loaded` now counts an
answer that leaves the item without a name as a miss (`Items.missed`), and
`Items:RequestLoad` stops asking after `Items.MISSES` (3) for the session.
Tested in `tools/test_itemload.lua`.

## Learning from the player

The owner's goal (2026-10-11): the addons should do the work for the player, learning from what the player does. `Logic/Learning.lua` watches
three things the player does anyway, through post-hooks on single calls
(`hooksecurefunc` on `BuybackItem`, `C_Container.UseContainerItem` and
`SendMail`; no frame is touched) and one event each:

- a buyback of something Butler's Sell button sold this visit
  (`Selling.soldIDs`) is kept from then on, only while Keep What I Buy
  Back (`learnBuybacks`, off unless turned on, 2026-12-20) is on; keeps
  already learned stay;
- an item sold by hand at a vendor (not by Butler's button, a grey, quest,
  soulbound green or better, or already Sell) on `Learning.SELLS` (2)
  visits goes under Sell;
- an item mailed by hand to the same one of the player's characters
  (`Errands:Characters`, never the one playing, never mail an addon filled,
  `Learning.ADDON_SUBJECTS`) `Learning.MAILS` (2) times goes under Mail to
  them, so Fill mail sends it.

Saved, account wide, never renamed: `learned[itemID] = { verdict, to, at }`
and `learnTally = { sells, mails }`; "Learn from what you do" (`learn`, on
unless unticked) on the Errands page. A learned keep sits right after the
player's lists in `Verdicts:Decide`; a learned mail or sell only after the
sisters' Keep (steps 8d and 9b), so a habit never sells or mails an
upgrade, a goal or craft material or pet food. Any right-click pick clears
what was learned (`Verdicts:SetChoice` calls `Learning:Forget`), the menu
shows "Forget what Butler learned" for a learned item, `/bbutler lists`
shows them and `reset confirm` forgets them. Tested in
`tools/test_learning.lua`.

## Jobs on other characters

The owner asked (2026-10-11) for a button per step that swaps to the
character who has to do it. Addons don't run on the character list, so they can't pick a
character; the owner said yes to a step list with a Log out button
instead. `Logic/Jobs.lua` reads Tradeskills' `Butler:Jobs()` (one entry
per character this one can mail, never another account's: `name` in full,
`isCurrent`, `steps`; a step is a craft, `{ kind = "craft", recipeID,
itemID, name, count, forNames, ready, missing }`, or a mail, `{ kind =
"mail", to, items, crafts }`) and shows the Jobs group first on Your bags:
this character's steps (a Craft button on a craft it has the materials
for, which calls Tradeskills' `Butler:Craft(recipeID)`: it crafts with the
profession open, else opens its Queue tab, whose Open button opens the
profession), then "Next: NAME" for the other character that can get on
with a step, then "Then: NAME" for the rest. Mail steps are done with
Fill mail at a mailbox, as before.

The **Log out** button (`BlackthornesButlerLogout`) is a secure button
running the game's own `/logout` as a macro (addon code may not log out by
itself). It sits on the next character's row ("First:" or "Next:"), where
a craft's Craft button sits (the owner asked 2026-10-11), anchored to
that row inside the window (`UI:Dock`, `Jobs:UpdateLogout`, `Jobs.NextRow`, called
from the list's `onRefresh` so it follows a scroll, and from
`UI:FootRoom`). It shows only while that row is on screen, and hides in
combat, while the window moves and in All characters. There is no other
Log out button (the header and gold foot ones are gone); once nothing is
left here the footer says "Everything here is done" (`Jobs:DoneHere`).
`/bbutler probe` has a jobs line (`Logout`,
`SLASH_LOGOUT1`).
Craft opens the profession when its window is closed (the owner,
2026-10-15, as Tradeskills' own craft button does): Tradeskills'
`Butler:Profession(recipeID)` gives `{ name, spell, open }`, and while the
first craft line on screen has `open` false, `Jobs:UpdateOpenProfession`
lays a secure button (`BlackthornesButlerOpenProfession`, type spell, inside
the window like Leave form, which wins in a form) reading "Open NAME" over
its Craft button. That click opens the window; the next Craft crafts.
`TRADE_SKILL_SHOW`/`CLOSE` redraw the lines. Tested in `tools/test_jobs.lua`.
When nothing here can be done yet and the next character can (the owner,
2026-10-11), `Jobs:Plan`'s `goFirst` puts that
character's line, "First: NAME", above this character's steps, and Log out
sits on that line. Tradeskills names who holds a missing
material (`missing[i].from`, "NAME has it.") and gives that character a
mail step to the crafter (`forCraft`), the character playing too (an
item's `bank` is how many to take out of the bank first, and the step
says so); the next character is the one
whose `forCraft` mail feeds a craft here, before any other ready one.
The character playing is never one to log out for: a job named as
any name `Errands:IsMe` knows counts as here, whatever `isCurrent` says,
and a mail step to the character doing it is dropped (`Jobs.Clean`). A player
was told to log out for the character they were on, 2026-10-11.

Ignore Until Next Login (a player asked, the owner said yes, 2026-10-18):
a right-click on a character's jobs (its "Next:"/"Then:" line, or one of
this character's own steps) opens a small menu with that one line.
`Jobs:Ignore(name)` keeps the full name in `jobsIgnored[name] = time`
(account wide, made when first needed, never rename it), `Jobs:Plan`
leaves that character out, and at that character's next initial login
(`PLAYER_ENTERING_WORLD`, again `LOGIN_DELAY` later once Tradeskills
knows its names) `Jobs:Welcome` brings it back; a /reload does not.
Nothing in the queue changes. No setting. Tested in `tools/test_jobs.lua`.

Clear Items (a player's report, the owner said build it from a mockup,
2026-11-10: Jobs asked for mail of items alts had long since got rid of):
the same right-click menu has "Clear Items" under Ignore Until Next Login,
never for the character playing. The first click arms it (red "Confirm"
for `UI.CLEAR_ARMED` seconds, `UI.ArmClear`), the second calls
`Jobs:ClearItems(name)`, which asks Tradeskills, inside a pcall,
`_G.BlackthornesTS.Butler:ClearHoldings(name)` (`Sisters:ClearHoldings`;
true and the full name, or false and why) to forget that character's
saved bags, bank, mail and gold, and drops Butler's `goldSent` notes for
it. Nothing else is touched; logging in on that character reads it again.
Tradeskills' Jobs also skip an alt not seen in 30 days
(`Butler.STALE_DAYS`). Tested in `tools/test_jobs.lua`.

Clear a job at its source (a player's report, the owner said build it
from a mockup, 2026-12-03: Clear Items left the job there, since it never
touches the queue): the job menu gets a new first row, armed like Clear
Items (`UI.ArmClear`, `menu.clearSource`), chosen by `Jobs.ClearFor(data)`
and done by `Jobs:Clear(action)`, which waits for the end of a fight
(`clearAfterFight`, run on `PLAYER_REGEN_ENABLED`). Each asks Tradeskills
inside a pcall through `Sisters` (true and a name, or false and why):

- a craft: Take Off Queue, `Butler:Unqueue(recipeID, crafter)`;
- a mail of materials: Take Off Queue for each craft in its `forSteps`;
- a mail of finished crafts (`crafts`): Forget This Mail,
  `Butler:ForgetOwed(fromKey, toKey, items)`;
- a mailbox visit (`pickup`): Forget This Mail,
  `Butler:ForgetInFlight(toKey, items)`;
- another character's line: Clear Their Queue, `Butler:ClearQueueFor(key)`.

No row for a cooldown, mail running out, a buy or a quest, and none when
Tradeskills lacks the four calls (`Sisters:CanClearJobs`). `Jobs.Clean`
keeps the keys Tradeskills now puts on steps (`crafter`, `fromKey`,
`toKey`) and each job's `key`. Chat says "Took %s off the queue.",
"Forgot the mail to %s." or "Cleared %s's queue." Tradeskills also lets
an owed craft go once the character no longer owns it. Tested in
`tools/test_jobclear.lua`.

A row shows only when it has something to clear (2026-12-04). Forget This
Mail on a mailbox visit did nothing when the items already sat in the
mailbox, and Clear Their Queue did nothing on a line with only a mailbox
visit or a cooldown: the menu closed, chat said nothing and the job
stayed. Tradeskills now marks a `pickup` step `inFlight` when some of it
is noted as on its way, and a job `canClear` when it has a craft or an
owed mail to clear. `Jobs.Clean` keeps both and `Jobs.ClearFor` offers
those two rows only with them. An older Tradeskills gives neither, so the
two rows stay away until it is updated.

Mail waiting (the owner, 2026-10-13): Tradeskills' `Jobs()` gives a `{ kind = "pickup", items, forCraft
}` step for materials a character's crafts count on that sit in its
mailbox or are on their way, and for anything mailed to it not yet seen
arrive (its `Queue:InMailFor`, `QueueMail:InFlightItems`). `Jobs.Clean`
puts it first on that character's line ("Get your mail"), it counts as a
step that can be done now, and `Jobs:Plan` picks the next character by
rank: a `forCraft` mail that unblocks a craft here, then mail waiting for
its crafts, then any mail waiting, then the first that can get on with
it. Tested in `tools/test_jobs.lua`.

Crafts freeing bag space (the owner asked 2026-10-15): a craft step for the
character playing carries `slots` (Tradeskills' `Crafting:SlotsFreed`, nil
while "Craft what frees bag space first" is off there), and `Jobs.Order`
sorts the plain crafts by it, most first, ties and other steps staying put.
Tested in `tools/test_jobs.lua`.

A mail of materials says why (the owner, 2026-10-14): `Jobs.NoteWhy`
finds the crafts on the receiver's line still missing an item the mail
carries (`step.forSteps`), and the row reads "6 Wool Cloth, so NAME can
make 2 Bolt of Woolen Cloth.", with how Fill mail works moved to the
tooltip (`StepText`'s third return). Tested in `tools/test_jobs.lua`.

Materials and parts first (the owner, 2026-10-13): `Jobs.Order` lays
out each character's steps as the mailbox visit, then what the crafts
still need to get (`Jobs.GetSteps`, added up over the crafts): "Buy from
a vendor" (`kind = "buy"`, missing materials marked `vendor`; Tradeskills'
Buy materials button at the vendor gets them) and "Buy or gather"
(`kind = "gather"`, the rest, from the auction house or the world), then
crafts whose item another craft on the line still misses, in
Tradeskills' order (it groups a profession's sub-crafts, every bar before
the anvil; a player's report, 2026-10-19) but never before a part they
are made from, then the rest as Tradeskills gave them. Left out of the get steps:
what another character holds (`from`), what any queued craft on any line
makes, and what waits in the mailbox. Both count as steps to do now.
`Jobs:Plan` puts a character who can make a part a craft here waits on
next, beside one whose mail unblocks it. The `vendor` mark (copper for
one, or true) on a craft's `missing` items is Tradeskills' to give;
without it every material to get shows under Buy or gather. Tested in
`tools/test_jobs.lua`.

Buy at the vendor (the owner, 2026-10-14: Tradeskills' Buy materials
button, over the vendor window, in Butler too): at a vendor the Buy from a
vendor row says what this one has for the queue and what it costs, or that
it sells none of it (or the auction house has it for less), and has a Buy
button. Tradeskills works it out and buys, inside a pcall:
`_G.BlackthornesTS.Butler:VendorOffer()` (`{ count, cost, items,
cheaperElsewhere, buying }`, nil away from a vendor) and
`:BuyFromVendor()` (its own button's click: the same checks, a stack a
step). `Jobs:VendorOffer` reads it on each `UI:Refresh` while a vendor is
open (`Jobs.vendorKey` is in the redraw key), once more 0.5 s after
`MERCHANT_SHOW`, and `Jobs:WatchBuying` redraws every `BUY_LOOK` seconds
while the run goes. Without Tradeskills the row is as before.
From 2026-10-18 Tradeskills' own Buy materials button over the vendor
window hid while Butler was loaded and opened at vendors, so at a vendor
with something for the queue and no buy step here, `Jobs:VendorStep` adds
a Buy from a vendor row made from the offer (kept). That row is out of
sight when the window is shut, folded, on All Characters or with Jobs
folded, and the Butler Bar had no Buy, so players lost Buy. Since
2026-11-21 (the owner tapped "Build A and B") Tradeskills' button stays
at the vendor again (with Butler loaded it hides only when the vendor has
nothing for the queue), and the Butler Bar has its own "Buy %d" (see "The
Butler bar"). `Jobs:WatchBuying` redraws the bar too while it is up.
Tested in `tools/test_vendorbuy.lua`.

Profession cooldowns (the owner said yes, 2026-10-12): Tradeskills'
`Jobs()` also gives each character's ready cooldown as a step, `{ kind =
"cooldown", name (its group, "Transmute"), craft, recipeID or itemID }`
(its `Logic/Cooldowns.lua`). It counts as a step that can be done now, so
it can put a character on "Next:" with Log out; a recipe's has a Craft
button (Tradeskills' `Butler:Craft` makes it once, queued or not, with the
profession open), an item's (the Salt Shaker) says to use it from the
bags. Tested in `tools/test_jobs.lua`.

Logging in (`PLAYER_ENTERING_WORLD`'s initial login, `Jobs.LOGIN_DELAY`
later) on a character with a step brings the window up and says what it is
("Jobs at login", `jobsAtLogin`, account wide, on unless unticked, never
rename it; `/bbutler joblogin`). Once the last step here is gone,
`Jobs:Noticed` says who is next, once. `/bbutler jobs` lists everyone's.
Smooth play: Tradeskills is asked only while the window draws the list,
again only when `Bags.version` or `Jobs.version` (moved as the window
opens) moves; no timer. Tested in `tools/test_jobs.lua`.

## Mail running out

The owner said build it (2026-11-09, from a mockup whose words he
approved): a mail left 30 days goes back to its sender, or is gone for
good when it can't go back. Tradeskills reads each character's inbox at
the mailbox and keeps, on its `Butler:Holdings()` entries, `mailAt`,
`mailCount`, `mailSoonest` (days left on the soonest then),
`mailSoonCount` (how many within 3 days), `mailReturns` and `mailGone`.
`Logic/MailRunsOut.lua` counts on from `mailAt` (`MailRunsOut.Read`), so
a box read a week ago still says the right thing. With "Mail Running
Out:" ticked under MAILBOX on the Errands page (`mailRunsOut`, account
wide, off unless ticked, never rename it): this character's Get your mail
step says "Runs out in N days" in orange at 3 days or less; another
character on this realm and side (`Everyone.SameSide`, never `IsMe`)
whose mail runs out that soon gets an `expiring` step first in its jobs,
ranked above everything (`Jobs.DAYS_RANK`), so its line is "First: NAME"
with Log out (`plan.mailFirst`, the row's `isFirst`); its hover says how
many mails, how many run out, where they go and when the box was last
seen (`MailRunsOut.TipLines`). At login the shared note slot says "You
have mail that runs out in N days." once (`Greet`). An alt set aside with
Ignore Until Next Login is left alone. Nothing is taken out of a mailbox
and nothing is saved. Tested in `tools/test_mailrunsout.lua`. If
Tradeskills changes those fields, change `MailRunsOut.Read` too.


## Items for your quests

A player asked (2026-10-14, the owner said build it) to buy what open
quests need on the auction house. `Logic/Quests.lua` reads the quest log
(`C_QuestLog.GetQuestObjectives`, else `GetQuestLogLeaderBoard`, in a
pcall) for "collect N" objectives. The log gives a name and counts, never
an ID, so the ID comes from `Data/QuestItems.lua` (`ns.QUEST_ITEMS[questID]
= { itemID, ... }`, Classic's quest objectives kept only when the Forever
client's game tables say the item trades; written by
`tools/make_quest_items.py <spawn database> <tables folder>`, never by hand), else
an item in the bags with that name, else `GetItemInfoInstant(name)`.
One nothing names is looked at again when the bags or the item come in.
Since 2026-11-27 `tools/forever_quest_objectives.json` (game facts, each
quest's objectives and the items each lists) adds quests the spawn
database lacks, Forever's own among them; an objective's item counts only
when it is that objective's one item, since a second is a tool the quest
hands you. `--keep-shipped <tables folder>` adds them to the shipped file
without the spawn database. Tested in `tools/test_quests.lua`.

When what the quests want moves (one more Clam Meat looted), only the
items whose want moved are judged again (`Quests.moved`, gathered by
`Quests:Read`, passed to `Verdicts:ForgetItems` and `BagView:ForgetItems`
at `Quests:Announce`). Judging every bag item again asked the four
sisters about each one and hitched each clam opened with Butler Bags up
(the owner, 2026-11-25). Tested in `tools/test_questjudge.lua`.

- Every item an open quest collects is Keep (rule `quests`,
  `Quests:Reason`: "Westfall Stew needs 5 more", "For Westfall Stew" once
  there are enough for the hand-in), Always sell or not.
- Jobs leads with "For your quests" (`Quests:Step`, kind `quest`): what is
  still to find and trades (bind on pickup and quest-only items never),
  most needed first. At the auction house (`AUCTION_HOUSE_SHOW`) with
  Tradeskills it has a Search button (`Quests:Search`), which calls
  `_G.BlackthornesTS.Butler:SearchAuctions(items)`: every item at once,
  or, where the game takes one a search, "Next 2/5" a click.
- Quest events only mark the log stale; one read follows `Quests.SETTLE`
  later, and the items are judged again only when the signature moved.
- "Items for your quests" on the Selling page (`questItems`, account wide,
  on unless unticked, never rename it) and `/bbutler quests [on|off]`
  (alone it lists them). `/bbutler probe` has a "quest items" line.

Tested in `tools/test_quests.lua`. If `SearchAuctions` changes in
Tradeskills, change `Quests:Search` too.

Buy quest items (a player asked, the owner said yes, 2026-10-18): with
"Buy Quest Items" ticked (Selling page, `questBuy`, account wide, off
unless ticked, never rename it; `/bbutler quests buy on|off`), at the
auction house each item `Quests:ToBuy` names gets its own row under For
your quests (`QuestBuy:Rows`, type `questbuy`), with Tradeskills' public
price (`_G.BlackthornesTS_API.GetPrice`, read in a pcall) as "About X
in all" (the button sits where a price goes, 2026-12-22). Two clicks, never one: Buy calls
`C_AuctionHouse.StartCommoditiesPurchase` and the row waits for
`COMMODITY_PRICE_UPDATED`'s total, then Pay calls
`ConfirmCommoditiesPurchase`; a price that moves while it buys needs Pay
again, and short of gold Pay buys nothing. One buy at a time; closing the
auction house, an unavailable price, a failure or no answer
(`QUOTE_WAIT`, `BUY_WAIT`) lets it go. An item sold one at a time
(`GetItemCommodityStatus` 1, asked with the item in the bags, since Forever
refuses an ID; one not carried goes by whether it stacks) gets Search instead (`Quests:Search` for that
item). The gold fund never limits it. Tested in `tools/test_questbuy.lua`.
What was bought comes by mail, and the quest log goes on asking for it
until then, so each buy is noted per character in `questBought`
([itemID] = { count, bought, have, at }, never rename it; 2026-12-22).
`QuestBuy:Coming` says how many are still on their way, `Quests:ToBuy`
takes them off, and the item's row says they are in the mail, with no
button. Each log read (`QuestBuy:LogRead`) brings the note up to date; it
counts what reaches the quest at a mailbox (`QuestBuy:AtMail`) and goes
once all came, once the quests have enough, or after 30 days. An
item the log doesn't name keeps its note, since names load late.

## Class training

The owner said build it (2026-10-13), in Butler and Equipment: which class
spells the character (and the other characters) can train now and soon,
and what they cost. `Logic/ClassTraining.lua` is the same file in both addons (a fix
to one belongs in both). `Data/ClassSpells.lua` and
`tools/make_class_spells.py` hold the same spells in both, but Butler keeps
them as text ("Fewer asks and lighter reads"); neither calls the other for it. The data is
generated from the Forever client's game tables (`make_class_spells.py
<tables folder> --build <build>`; never edit it by hand, never commit the
tables): each class's trainable spells with level, rank, races and the rank
before. With `--prices <Classic world database dump> --learn <a Classic
client's SpellEffect table>` it also writes `CLASS_SPELL_PRICES`,
Classic's trainer prices (the full price where Classic had a discount),
which stand in until a trainer shows its own (`ClassTraining.PriceOf`,
`spell.guess`). Real prices, which spells no trainer teaches (a quest does) and where
the trainer stands are not in the tables: the first look at a class
trainer's window keeps them, account wide, in `classTrainingData = {
prices, notTaught, trainers, characters }` (never rename it), reading the
"unavailable" lines by turning the trainer's filter on and back. Each
character notes what it can train (`characters[guid]`) for the others.
"Class training" on the Gold page (`classTraining`, on unless unticked,
never rename it) and `/bbutler training [on|off]`.

In Butler: the Jobs group leads with "Train N new spells" (Train all at a
class trainer, one spell every `ClassTraining.GAP`, only what the purse
pays for; Show the way elsewhere: Butler's own arrow (see "The arrow"),
which `Logic/WayArrow.lua` sets as `ClassTraining.Guide`; without it
Equipment's quest arrow when it is loaded (`CT:GuideFn` reads
`_G.BlackthornesEquipment.ClassTraining.Guide`), else TomTom or the game's
map pin).
The next level's spells and a "Then:" line for each other character on
this realm and side wait
in a Later group at the foot of the list, right above Gold goals (the
owner, 2026-10-13: what can be done now goes at the top;
`Jobs:LaterLines`, folded in `folded.later`; `Jobs:TrainingLines`,
`UI.UpdateTrainRow`). A character's note keeps its `realm` and `faction`;
an older note takes them from Equipment's `characterGear` or Tradeskills'
`Holdings`, and one whose side is still not known is left out until it
logs in (`ClassTraining.SameSide`; a player saw the other side's and other
realms' characters, 2026-10-18). The window comes up at a
class trainer with something to train (`Jobs:AtTrainer`). The gold fund
keeps back the playing character's `ReadyCost()` and tops another
character up by its `Other(guid).cost` (`Funds:Plan`). Tested in
`tools/test_classtraining.lua`.
A spell is known when the client says so, when a class trainer showed it
as learned (kept by GUID in `classTrainingData.learned`, never rename it),
or when a higher rank of the same name is known (the data skips a rank now
and then; a player was told to train spells known a long time,
2026-10-19). A trainer line in another language matches by name and the
rank's number.
Starter trainers stop early (a level 8 warlock was sent to Northshire's,
which teaches nothing past 6, 2026-11-14): a trainer's window keeps
`teaches`, the highest level it lists, and `CT:Nearest` passes by one
that can't teach the highest level ready (`CT:NeedLevel`); an old record
without it in a starting valley (`CT.STARTER_AREAS`) counts as teaching
to `STARTER_TEACHES` (6). With none far enough, Show the way says the
ones seen teach only up to level N. A trainer that stops early no longer
marks later spells as taught by no trainer, also when it lists a spell or
two for later: nothing past the highest level it lists is marked
(2026-12-25). The read turns on the trainer's Available filter as well as
its Unavailable one, since a hidden spell would be marked too. Tested in
`tools/test_classtraining.lua` and `tools/test_trainerlist.lua`.
Skipping a spell (a player asked, the owner said build it,
2026-10-22): right-click a spell in Equipment's Training drawer to skip
it, and again to bring it back. Kept account wide in
`classTrainingData.skipped[guid][spellID] = time` (minus the time when
brought back; never rename it); the newest change wins between
Equipment's and Butler's saves (`CT.SISTERS`). A skipped spell leaves the
plan, Train all and the gold goal. Tested in
`tools/test_classtraining.lua`.

Skips by spell line (a player asked, the owner said yes from a mockup,
2026-12-06): a skip now covers every rank, now and later. Kept as
`classTrainingData.skippedLines[guid][first rank's ID] = time` (never
rename), the first rank found by walking the rank before back and by name
past a gap in the data (`CT.LinesOf`, `CT:LineOf`). Each addon tells the
other through `KeepLineSkip` and reads it through `OwnLineSkips`, inside a
pcall (change both repos together). Old one-rank records in `skipped`
still count; `SetLineSkipped(id, false)` clears them for that line.
`CT:ByLine(spells)` and `CT:SkippedLines()` give one entry a spell, by its
name. Butler: a right-click on the Train row or the "At level N" row opens
"Skip a Spell" (`UI:ShowSpellMenu`, its own frame), with "Skipped:" and
Bring Back; the Gold page has "Skipped Spells:" rows under Training in
Jobs, hidden when none. Equipment: the Training tab's right-click skips the
whole spell (`SetLineSkipped`).

## Show the way across zones and the sea

The owner said build it (2026-10-21, from a mockup) in every addon: with
"Guide Me:" ticked under CLASS TRAINING on the Gold page (`arrowRoute`,
account wide, on unless unticked, never rename it), Show the way to a class
trainer in another zone or across the sea lists the steps in chat
(flights this character knows, the boats and zeppelins of its side, its
Hearthstone, walks through the zones between) and pins the first stop
(`ClassTraining.TripTo`, `Travel:Guide`), when no arrow took it; Butler's
own arrow takes it, so it leads the way step by step instead.
`Logic/Travel.lua`, `Data/Travel.lua`, `Data/TravelZones.lua`,
`UI/TravelCard.lua`, `UI/TravelMap.lua`, `Media/Frame/TravelDot.tga` and
the two `tools/make_travel*.py` are Farmer's, the same in every addon (a
fix to one belongs in all; Farmer's `CLAUDE.md` has the details); Butler's
side is `ns.TravelHost` at the end of `Logic/WayArrow.lua`. Tested in
`tools/test_classtraining.lua`.

Our own map marker (a German player found nothing at the Crossroads; the
owner said do all six fixes, 2026-10-29, in every addon): Forever turns
the game's map pin down, so Show the way to a class trainer always lays
our own gold marker on the trainer's spot (`CT.Mark`, `UI/SpotMarker.lua`,
the same file in Pets, Tradeskills, Butler and Farmer; Equipment's
`MapPins:Spotlight` is the same look, a fix to one belongs in all): a gold
ring with the name under it, two waves for `WAVE_FOR` seconds then a
breathing glow (Effects Subtle a still glow, Off still). It goes when you
reach it, or at the next Show the way.
Tested in `tools/test_classtraining.lua`.

## The arrow

The owner asked (2026-10-22): Butler and Tradeskills give the same
guidance as the addons with an arrow, TomTom too. `Logic/WayArrow.lua` and
`UI/WayArrow.lua` are Pets' beast arrow (itself Farmer's goal arrow)
brought over as a copy, not a call, and `tools/make_arrow_art.py` draws
the same `Media/Arrow/*.tga`; a fix to the dial belongs in every addon
with one. Show the way to a class trainer aims it (`WayArrow:Aim`, the
place kept per character in `wayArrowPlace`, the dial's spot in
`wayArrowX`/`wayArrowY`; never rename them). It shows only while a place
is set: its close gem, or opening the trainer or a vendor once you are
there (`WayArrow:Reached`), puts it away. The dial takes no clicks and shows no hover text (the owner,
2026-10-23): drag moves it and the red gem closes it. Only one Blackthornes arrow is
on screen at a time (`_G.BlackthornesArrows`, as `"Butler"`). With TomTom
installed and "Use TomTom:" ticked (`useTomTom`, on unless unticked, Gold
page; `Logic/TomTom.lua`, the same file as Farmer's, Equipment's and
Pets'), TomTom's arrow shows the way instead of the dial. Tested in
`tools/test_wayarrow.lua`.

Every arrow can always be put away (the owner, 2026-11-29, after a player
clicked Show the Way and could not make it go away). Two gaps closed: with
TomTom, taking our waypoint off TomTom more than `TomTomLink.ARRIVED` (40)
yards from it forgets the arrow (`Take` returns a second true and
`ArrowUI:Draw` calls `WayArrow:Clear`), where before the dial came back in
its place; closer than that, TomTom cleared it on arrival and the dial
still shows the last steps. And `WayArrow:Clear` takes off the gold world
map marker laid with the arrow (`SpotMarker.current.arrow`), which before
stayed until you stood on it. Tested in `tools/test_wayarrow.lua`.

It still came back (the owner, 2026-11-30), so three more gaps closed. Our
waypoint gone from TomTom at the place itself now always forgets the arrow:
TomTom clearing it on arrival (10 yards by default) used to make the dial
pop up in its place. Only a trip stop cleared within 40 yards keeps the
dial, for the next step. Clearing our waypoint from TomTom's arrow while
it stays on TomTom's list ("Clear waypoint from crazy arrow") forgets it
too, heard through TomTom's public `ArrowTargetChanged` callback where
TomTom has one (`TomTomLink:Listen`, `ArrowMoved`, `onArrow`, `offArrow`);
before, the next reload or dungeon put it back on TomTom's arrow. Another
waypoint taking TomTom's arrow does not count. And opening the very
trainer the arrow points at (`WayArrow.IsTheOne`, the NPC's name against
the place's) puts it away wherever you stand; a spot saved a little off
kept it up after training, and back at every login.

Butler's arrow is forgotten once a newer Blackthornes arrow takes over
(the owner picked it, 2026-11-30), rather than waiting hidden to come back
when that one goes. Only an arrow that has shown counts (`ArrowUI.shown`):
one saved from before, with another arrow already up at login, still waits
and shows once the other goes. Butler only; the other four keep waiting.

Put away on arrival (the owner, 2026-12-05). `ArrowUI:PutAwayOnArrival` (UI/WayArrow.lua) times how long the
pill has said "You're there" at the same place (`ArrowUI.ARRIVED_HOLD`, 3
seconds; a gap of over a second between draws starts the count again),
then calls `WayArrow:Arrived()`, which is `Clear()`, as the close gem does,
map marker too. It works with TomTom's arrow too. No setting and no chat
line. Tested in `tools/test_wayarrow.lua`.

The slim pill (the owner picked "A. Slim Pill" 2026-11-25 from
`Docs/mockups/arrow-redesign/index.html` in the project files, in place of
the dial above, in all five addons): one thin dark glass pill, 26 tall at
100% Arrow Size and 140 to 300 wide by its words (taller only when a long
name wraps), a gold hairline edge, a round dark well at the left end, the
red close gem inside the right end. The name on top in gilt, the distance
under it in white; the place and note lines are gone. The chevron is flat,
so it turns with SetRotation in 180 steps (`ArrowUI.FrameFor`, `TURNS`),
touched only on a new step. There: a green check in the well, the edge and
rim green, "You're there". Can't point (a boat, a Hearthstone, far away):
a gold dot that pulses on Full only, and the second line says "Step N of
M" (`ArrowUI.StepText`) on a trip. `make_arrow_art.py` now draws
`Pill`/`PillEdge` (white, three slices), `Well`, `WellEdge` (white),
`Chevron`, `ChevronGlow` (white), `Dot` (white) and `Check`; Ring, Blade
and BladeGlow are gone, and the step box's small dial (`UI/TravelCard.lua`)
uses the same Well, Chevron and Dot. `ArrowUI.dial` is the pill itself, so
the step box hangs under it. No clicks, no hover card, as before. The
build code is the same in all five arrow files apart from names.

Arrow Size (the owner, 2026-10-26, in every addon with an arrow): "Arrow
Size:" under "Guide Me:" picks 50%, 75% or 100% for the whole dial,
plate and words (`ArrowUI.SIZES`, `Scale`, `Size`, `SetSize`;
`wayArrowSize`, account wide, nil for 100, never rename it). The saved
spot is kept in the screen's own units (stored times the scale), so a new
size keeps the arrow where it was. No hover. Tested in
`tools/test_arrowsize.lua`. A fix belongs in all five.

## Gold goals

The owner said build it (2026-10-13). `Logic/GoldGoals.lua` works out three
goals, filled from one purse in order: class spells (`ClassTraining`'s
ready spells, else the next level's), profession training (the next rank
once the skill reaches it, from `GoldGoals.RANKS`, Classic's usual
prices, plus Tradeskills' `Butler:LearnCost()`, the trainers' recipes the
character could learn now; since 2026-10-22, a player asked which recipe
it meant, its `recipes` list names each on the goal's hover, up to
`GoalsUI.RECIPES_SHOWN`, and a click on that row calls Tradeskills'
`LearnNext:ShowTheWayFor(recipeID)`, inside a pcall, so its arrow,
"Guide Me:", TomTom and seen spots lead to the trainer;
`GG.RecipeList`, `GG:ShowTheWay`, `GoalsUI:Click`) and riding (`GoldGoals.RIDING`). Each profession is
its own goal (the owner, 2026-10-23;
`ProfessionGoals`): its rank to train now and its own recipes share a row,
"Expert Tailoring and 9 recipes", recipes alone read "9 Tailoring
recipes", and one with only a later rank keeps a dim row; the ones to pay
for now come first, cheapest first. A click goes to the rank's trainer
first (Tradeskills' `LearnNext:TrainerFor` and `:ShowTheWay`), then the
recipes' trainer. Each is
ready (green), saving (gold) or far (levels away, dim). The level cap is
read from the game (`GoldGoals.MaxLevel`: 30 in the beta, 60 at release,
60 when the game does not say); never hardcode it. A trainer's own price
and level, read at `TRAINER_SHOW` by spell name (not at a class trainer),
win over Classic's and are kept. The purse is less what the gold fund
will mail to another character (`GoldGoals.SetAside`); the fund never
limits spending.

`UI/GoldGoals.lua` draws it under the list (`UI:PlaceGoals`; the window
grows by its height, its top stays put): GOLD GOALS with the purse, a
segment per goal, and a dark glass row per goal with a glowing bar. A
click on the heading folds it (`folded.goldGoals`, per character). In All
characters the same place lists every character (`GoldGoals:Everyone`,
from each one's note in `goldGoalsData.characters[guid]`, gold from
Tradeskills' `Holdings` when it has it), with how many goals are met.
"Gold goals" on the Gold page (`goldGoals`, on unless unticked) and
`/bbutler goals [on|off]`. Never rename `goldGoals` or `goldGoalsData`.
The window never runs off the screen (the owner's report, 2026-11-15): it
stops at the room under its top (`UI:ScreenRoom`, `SCREEN_MARGIN` from
the foot), the item list gives up height down to `LIST_MIN`, and past
that the goals scroll inside their panel (`GoalsUI:Draw(view,
maxHeight)`, `ScrollBy`, the wheel and a bar); an unhosted window moves
up to fit. Nothing is saved for it.
Tested in `tools/test_goldgoals.lua`.

Cooking and First Aid (2026-12-03): Forever's list of profession lines
leaves them out, so their ranks were never offered. `GG.Professions` reads
`GG.OWN_LINES` (2939/185, 2942/129, 2943/356) by their own lines, only when
learned. Tradeskills fixed the same gap at its source the same day, so its
Holdings `professions` carry the two as well. Tested in
`tools/test_goldgoals.lua`.

## The cheapest skill-up

A player asked, the owner said build it (2026-10-19, from a mockup with
the words he approved): with "Cheapest Skill-Up:" ticked (Gold page,
PROFESSIONS; `skillUpLine`, account wide, off unless ticked, never rename
it; `/bbutler skillup on|off`), a PROFESSION LEVELING group right under
Jobs (its own fold, `folded.leveling`; the owner, 2026-10-20: the queued
crafts stay above it) has a line for each profession still being leveled: "Next skill point: ITEM"
and "PROFESSION 52/75. A sure point for about 18c." (a likely point for a
yellow craft, "you make about X back" when it pays), with Queue, then
Queued. `Logic/SkillUp.lua` reads Tradeskills, inside a pcall, read only:

```lua
_G.BlackthornesTS.Butler:NextSkillUp()
  -- { { profession, skill, max, recipeID, itemID, name, tier, cost, queued, toBuy } }
_G.BlackthornesTS.Butler:QueueSkillUp(recipeID)   -- true, or false and why
```

The pick is the top of Tradeskills' Level Up tab for each profession, so
the two always agree. A profession at its cap for now comes as `{
profession, english, skill, max, capped = true }` (2026-10-20, the owner:
point to the next trainer each step until max), and its line names the
trainer's next rank from `GoldGoals.RANKS` (`SkillUp.Train`, `GG.LineOf`):
"Train Expert Enchanting" and "Visit an Enchanting trainer to raise your
cap to 225, about X", or "You can train it at level N" while the level is
short; no Queue button, and no line past the last rank (Cooking and First
Aid stop after Journeyman). Without Tradeskills, no line. If either call
changes, change `Logic/SkillUp.lua` too. Tested in `tools/test_skillup.lua`.

Short of gold (a player asked, the owner approved the words 2026-10-22):
`toBuy` is copper for the materials the bags and bank lack. When it is
more than the purse (`GetMoney`), the line's second part is the red note
"You need about X to buy what's missing. You have Y." (`SkillUp.ShortNote`)
and the hover keeps the usual words above it. The pick follows
Tradeskills' Level Up "Can afford" box; Butler has no setting of its own.
`Funds`' `PLAYER_MONEY` redraw keeps it current. Tested in
`tools/test_skillupgold.lua`.

## Keep Level Up Materials

A player asked, the owner said build it (2026-11-17, from a mockup with
the words he approved): with "Keep Level Up Materials:" ticked (Keep
page, column 1, its own section LEVELING PROFESSIONS under YOUR LISTS;
`keepLevelUp`, account wide, off unless ticked, never rename it;
`/bbutler levelup on|off`, `/butler` too), every material an orange or
yellow craft on Tradeskills' Level Up list still uses stays under Keep,
"Used to level your %s" with the client's profession name, in every
profession the character has, Cooking and First Aid too. Rule `levelUp`
comes right after `queue`, so the player's Always sell, Always
mail, Always auction and Always disenchant lists, an alt's queued-craft
share and this character's own queue all still win. It has its own switch
on the Order page (`OWN_SWITCH.levelUp`), with the setting's words. Once a
craft turns green Tradeskills stops naming its materials and they go on
down the rules. `Sisters:LevelUpFor(itemID)` reads Tradeskills once per
look (`Verdicts.version`), inside a pcall, read only:

```lua
_G.BlackthornesTS.Butler:LevelUpMaterials()   -- { [itemID] = profession name }, or nil
```

Without Tradeskills, or an older one, the box shows but keeps nothing.
If the call changes, change `Logic/Sisters.lua` too. Tested in
`tools/test_keeplevelup.lua` and `tools/test_settings.lua`.



## Mats and recipes to alts

A player asked, the owner said build it (2026-11-27, from a mockup whose
words he approved). Two boxes, both off unless ticked, account wide,
never rename either:

- "Send Level Up Materials to Alts:" (Keep page, LEVELING PROFESSIONS,
  under Keep Level Up Materials; `altLevelUp`). Rule `altLevelUp` (step
  7c, after `levelUp`): what another character's Road to 300 still needs,
  less what it has, goes under Mail to it, "Used to level %s's %s. Needs
  %d more." (`extra = { to, count, altLevel = true }`). Groups allots
  stacks by `extra.altLevel` like an upgrade: past the count a stack is
  judged again with `noAlt`, so the extra still sells; Fill Mail sends at
  most `mailCount`.
- "Mail Recipes to Who Can Learn Them:" (Errands page, MAIL AND BANK;
  `altRecipes`). Rule `altRecipes`: a recipe item goes to the
  alt Tradeskills names, "%s can learn this" or "%s can learn this at %s
  %d", one copy (a second goes on down the rules).

Both have their own switch on the Order page (`OWN_SWITCH`), skip a bound
stack and the one playing (`IsMe`, and `Allowed`). `Sisters:AltLevelUpFor`
reads Tradeskills once per look, `Sisters:RecipeFor` once per item, inside
a pcall, read only:

```lua
_G.BlackthornesTS.Butler:AltLevelUp(leaveOut)        -- { [itemID] = { to, count, profession } }, or nil
_G.BlackthornesTS.Butler:RecipeFor(itemID, leaveOut) -- { to, profession, skill, has, now }, or nil
```

"Recipes You Can Learn:" (rule `learnRecipes`, right after
`altRecipes`; always on, turned off on the Order page like any rule; a
225 tailor was told to sell a 250 Tailoring recipe, the owner said fix it,
2026-12-05): a recipe the one playing has the profession for and doesn't
know stays under Keep, "You can learn this" or "You can learn this at %s
%d", even while the skill is too low. The same for the first alt on this
realm and side that can learn it and holds no copy ("%s can learn this
..."), unless the stack is bound or the one playing is unknown (`noAlt`).
`Sisters:LearnerFor` asks once per item, in a pcall; an older Tradeskills
answers nil and nothing changes. One copy is kept (`extra.wear = 1`, as a
ring worn) and the spares are judged on down the rules, so they still
sell; with Mail Recipes to Who Can Learn Them ticked the alt's copy is
mailed, also when another character knows the recipe (2026-12-06; before,
every copy was kept and none mailed). `tools/test_learnrecipes.lua`:

```lua
_G.BlackthornesTS.Butler:LearnerFor(itemID, leaveOut) -- { me, to, profession, skill, has, now }, or nil
```

"Characters That Get Them:" (the owner said build it, 2026-11-27, from a
mockup): under the altLevelUp row, a dark glass row with a box for each
character on this realm and side from Tradeskills' Holdings (never the one
playing or `linked`), with its professions (Holdings' `professions`,
since 2026-11-27). Unticked ones are kept by key in `altsLeftOut`
(`[key] = true`, account wide, never rename it; `Verdicts:AltsLeftOut`,
`Verdicts:LeaveOut`) and passed to both calls as `leaveOut`, so an item or
recipe goes to the next alt. Tradeskills' Sell list reads
`Verdicts:AltsLeftOut()` too.

Tradeskills works the alts' roads out over a few frames and calls
`Verdicts:Changed()` when a new answer differs. Its Sell list reads
`Verdicts:AltLevelUpOn()` and `Verdicts:AltRecipesOn()` to hold what an
alt needs. Same realm and side only, never another account's character
(Tradeskills decides who). Tested in `tools/test_altlevelup.lua` and
`tools/test_settings.lua`.

## Food to Keep

The owner asked and said build it from a mockup (2026-11-20): Pets'
Pet page has "Food to Keep:" (on, and a number, 40 at first; off unless
ticked). Pets shares the number out over the food the pet is fed, best
first, and its `Butler:Advise` gives `keepAll`, `keep` and `extra`.
`Verdicts:KeptPetFood(said, entry, pastKeep)`: with `extra` over 0 and a
bank alt picked (`Verdicts:PetFoodTo`: not bound, not the one playing),
the step keeps `{ keepHere = keep }`, so Groups keeps enough stacks and
splits one the same way as Keep on This Character, and the stacks past
it, judged `pastKeep`, are Mail to the bank alt ("Extra pet food. Pets
keeps N."). With no bank alt it all stays, as before. Nothing is sold or
deleted for it, and the player's own keep (first in the order) wins.
Nothing new is saved in Butler. Tested in `tools/test_petfoodkeep.lua`.
A player's own keep smaller than Pets' `keep` steps aside for Pets
(`STEPS.keepHere`), so the copies past it are not mailed as extra pet
food (bug hunt 2026-12-15); a bigger one still wins.

## What Farmer calls here

Farmer's XP bar (2026-10-13) reads class training for its level-up cheer,
inside a pcall, read only, falling back to Equipment's copy:

```lua
_G.BlackthornesButler.ClassTraining:IsOn()
_G.BlackthornesButler.ClassTraining:Plan()   -- ready, cost, unknown
```

Keep these names and fields stable (they are the shared
`Logic/ClassTraining.lua`'s, so Equipment's too); if one has to change,
change Farmer's XP bar in the same breath.

## Sell below

A player asked for anything looted below a value they set to be marked
junk, and the owner said add it to Butler (2026-10-11). "Sell below" on
the Errands page (`Widgets.CreateMoneyBox`: gold, silver and copper boxes,
saved on Enter or leaving a box) and `/bbutler sellbelow 50s` (`off` to
stop) save `sellBelow`, copper, account wide, nil when off. It is rule `sellBelow`
in `Verdicts:Best`: after the player's lists, quest items, no vendor value
and every sister's Keep, an item whose most (vendor, Tradeskills' auction,
a usable disenchant) is under the amount goes under Sell, "Worth less than
X". Soulbound green or better is never included, and the step is skipped
when Tradeskills gave no answer, since without an auction price junk and a
good white item look the same. It only adds to Sell: nothing is deleted,
and selling is still the Sell button. Tested in `tools/test_sellbelow.lua`.

## Free bag space

The owner asked (2026-10-11) for the free bag slots on the game's own bag,
and picked the backpack button of the bag bar from a mockup
(`mockups/butler-free-space-bag-button.png` in the project files).
`UI/FreeSpace.lua` puts a number in the button's corner in the game's stack
count font, made bigger and bold (`FreeSpace.TEXT_SIZE`, 2026-10-20): white, amber at 8 free or fewer (`FreeSpace.AMBER`), red at 3
or fewer (`FreeSpace.RED`). Only bags that take anything count; profession
bags (a bag family other than 0) and the reagent bag are listed apart on
the tooltip. Hovering the button adds each bag's free slots under the
game's own lines. "Free bag space" on the General page (`freeSpace`,
account wide, on unless unticked, never rename it) and `/bbutler
freespace` turn it off and on. When the game shows its own count on the
button (`MainMenuBarBackpackButtonCount`), Butler's stands down.

How it sits on a game frame without touching it: the number is Butler's own
frame, a child of `MainMenuBarBackpackButton` so it follows the button's
showing, scale and Edit Mode place; it takes no mouse and nothing is
written on the button, and the tooltip lines come through `HookScript`
("OnEnter"), which runs after the game's own script. No Hide, Show or
field writes. A bag addon that takes the bar away takes the number with
it. Smooth play: `BAG_UPDATE_DELAYED` and `BAG_CONTAINER_UPDATE` only mark
it stale, one read of a handful of calls follows 0.2 s later and only while
the number is visible (its `OnShow` reads what it missed), and the text is
set only when the number or its colour changed. `/bbutler probe` says
whether the button was found. Tested in `tools/test_freespace.lua`. Not
yet seen in game.

## Mail contents on inbox hover

The owner said build it from a mockup (2026-11-09; off unless ticked since 2026-11-10):
hovering a mail in the inbox adds IN THIS MAIL under the game's tooltip
lines, then each attachment (icon, name in its quality colour, "xN"),
"Gold:" (the mail's money), "Items worth:" (Butler's usual prices, greys
at vendor; left out when nothing is priced), "Runs out in:" (orange at 3
days or less) and, for cash on delivery, "Costs:" in red. A mail with no
items or money shows only Runs out in. `UI/MailContents.lua`: the inbox
rows (`MailItemNButton`) only get an OnEnter post hook (HookScript), only
lines are added to GameTooltip, everything is read in a pcall, nothing
is saved. "Mail Contents:" under MAILBOX on the Errands page
(`mailContents`, account wide, off unless ticked since 2026-11-10, never
rename it; nil reads as off).
Tested in `tools/test_mailcontents.lua`.

## Who has it

The owner said build it (2026-10-11). `UI/WhoHas.lua` adds lines to every item's tooltip
saying which characters hold it and where: "Your characters have 33", then
"Bob Wither   21 (20 bags, 1 mail)", most first, six names at most, the
character playing marked "(you)" and left off when only its own bags hold
it. It reads Tradeskills' `Butler:Holdings()` (the same call as All
characters), so without Tradeskills there are no lines; an old name-realm
record of the character playing (`playing` without `isCurrent`) is not
counted again. Only GameTooltip and ItemRefTooltip get lines (never the
compare tooltips), added through `TooltipDataProcessor`'s post call, or
`OnTooltipSetItem` by HookScript on a client without it; nothing is
written on the tooltip. Smooth play: a hover only looks its item up in a
lookup by item ID; bag, bank and mail events only mark it stale, and the
next hover builds it again at most once every `WhoHas.REBUILD_GAP` (1 s).
"Who has it" on the General page (`whoHas`, account wide, on unless
unticked, never rename it) and `/bbutler whohas`. Tested in
`tools/test_whohas.lua`.

A player asked to see their own total, the owner said build it
(2026-11-18, from a mockup, words approved): when only the character
playing holds an item, bags only included, `WhoHas.Lines` gives one line,
"You have 150" with where on the right ("150 in bags", "212 (40 bags, 172
bank)"). Alts holding it still get the full list.

## Keep on each character

A player asked, the owner said build it (2026-10-17): keep a number of an
item on one character, and let the rest follow the usual rules. The
right-click menu's "Keep on This Character..." opens a box for the number
(0 clears it), and Settings, Errands page, KEEP ON EACH CHARACTER shows
and changes any character's list from any character. `Logic/KeepHere.lua`
keeps it account wide by GUID, `keepHere[guid] = { name, items = {
[itemID] = count } }`, with a copy of the playing character's list in its
own save (`BlackthornesButlerCharDB.keepHere`, read when the GUID can't
be, never written then); never rename either. Rule `keepHere` is first
in `Verdicts.DEFAULT_ORDER` and can be moved or turned off on the Order
page. `Verdicts:Groups` keeps enough stacks (`KeepHere.Plan`: the biggest
that fit, then the smallest past that) and judges the rest again past the
rule (`Judge(entry, nil, true)`). A kept stack holding more than the
number is split while the window is up and no fight is on
(`KeepHere:SplitNext`, `SplitContainerItem` into a free slot, at most
`SPLITS` tries an item each time the window opens); with no free slot the
whole stack is kept and the row asks for one. Nothing is sold or deleted
by it. Keep All (the owner asked the same day), beside Save in the menu
and beside the number in Settings, saves `KeepHere.MOST` (9999), shown as
"All" (`KeepHere.IsAll`, `Shown`): every stack stays, nothing is split,
and no new key is saved. Tradeskills has its own keep for its Sell list
(2026-10-18, the owner: the bigger number wins in both). The rule reads
`KeepHere:Effective`, the bigger of `Count` (Butler's own, which
Tradeskills reads) and Tradeskills' `_G.BlackthornesTS.KeepHere:Count(itemID)`,
inside a pcall, read only; the menu and Settings still show Butler's own.
If that call changes, change `Numbered` there too. Tested in `tools/test_keephere.lua`.

Tradeskills' Keep on Hand counts too (a player set it on a recipe and
Butler still mailed the items off, 2026-12-08). `KeepHere:Effective`
takes the bigger of Tradeskills' `KeepHere:Count(itemID)` and
`_G.BlackthornesTS.KeepOnHand:Here(itemID)`: the bag copies the Keep on
Hand number still needs on the character playing, after every copy held
elsewhere on this realm and side (its own bank and mail too); nil when no
number is set or Keep on Hand is off. Both are read inside a pcall; an
older Tradeskills without `Here` changes nothing. Tested in
`tools/test_keeponhand.lua`.

`Here` names only bag copies, after the character's own bank. What
leaves from the bags and the bank together (Restock.Giveable,
Errands:PastKeep) uses `KeepHere:OnCharacter` instead: the bigger of
`Whole` and Tradeskills' `KeepOnHand:KeptHere(itemID)` (the keep less
what the other characters hold; 0 for none), read in a pcall. With 10
carried, 10 banked and a Keep on Hand of 20, a restock job mailed 10
away before (a bug pass, 2026-12-08). Tested in
`tools/test_keeponhandgive.lua`.

Take from bank takes kept items for this character's own crafts (the
owner, 2026-11-29: the keep only stops an item leaving the character; on
2026-11-28 it held the bank from crafts too, after a player kept 3 Gold
Power Cores there). `Errands:PastKeep` cuts only Restock's mail wants in
`Errands:BankWants` to what the bank holds past `KeepHere:Effective` less
what the bags carry, read while the bank is open. Tradeskills'
`Butler:FromBank` holds nothing back for own crafts and holds the keep for
a mail job. Tested in `tools/test_errands.lua`.

Stacks already given a verdict are left out of the plan (a bug pass,
2026-12-14). With Keep on This Character moved below an alt rule, the
plan was made over every stack and picked the one already going to the
alt, so nothing was kept and the rest sold; Pets' food to keep did the same
below Send Level-Up Materials in the usual order. In the same pass, a Mail
row is keyed by who it goes to as well as the link: stacks of one item for
Bob and for the bank alt were one row, and Fill Mail sent Bob his share and
nobody the rest. `tools/test_groupshares.lua` walks the keep rule through
every place in the order.

### Keep on This Character counts the bank (2026-12-22)

A player banked each batch and Keep 10 kept 10 more in the bags every
time. The owner said yes, on by default. What the character's bank holds
(`Restock.Banked`, as last seen; never seen counts as empty) comes off
Butler's and Tradeskills' Keep on This Character number in
`KeepHere:Effective`. The restock list, a list's Keep Here and Keep Across
Characters are as before, and Keep All never counts it. `KeepHere:Whole`
is the number with the bank left out; `OnCharacter` uses it, so restock
jobs still weigh bags and bank against all of it. `KeepHere:Count` stays
the player's own number, which Tradeskills reads.

- Copies past the number go on down the rules. When those would only bank
  them, the whole number stays in the bags as before (`STEPS.keepHere`),
  or each visit would bank the last of them.
- When the bank holds it all, the step answers with the copy judged past
  the number, from the top, so every rule order gives the same. Pets' Food to Keep is asked first.
- `BagView:KeepBank` bumps `BagView.bankMoves` when the bank count of an
  item with a number moved, and `Verdicts:BankMoved` judges again.
  `Verdicts:BagsChanged` notes the bank first while it is open, so an item
  taken out is not counted twice.

- Tradeskills' Sell list asks `KeepHere:InBag(itemID, bag, slot)` in a
  pcall: `Effective`, or the whole number for copies Butler would only
  bank or keeps because the player said so (Keep For Now, an item or kind
  set to Keep or Bank). Butler's other keeps (gear to wear, sets, no
  vendor price) don't bring the whole number back.

"Count the Bank:" on the Keep page, one switch with Tradeskills' "Keep
Counts the Bank:". Each saves `keepCountsBank` (nil reads as on) and
`keepCountsBankAt` (never rename) and reads the other's through
`KeepHere:CountsBankSaved()` (on, when set), the newest winning. Set
Default leaves it alone, as Don't Craft With Kept Items. Tested in
`tools/test_keepbank.lua`.

## Keep across characters

A player asked on Discord, the owner said build it from a mockup
(2026-11-07): keep a number of an item across all your characters on this
realm and side, bank included, and let anything past it follow the usual
rules. `Logic/KeepAcross.lua` keeps one number an item, account wide, in
`keepAcross[itemID]` (`KeepHere.MOST`, 9999, is Keep All); `keepAcrossBank`
is false when Count Bank is unticked (nil reads as on) and `keepAcrossMail`
true when Count Mail is ticked (nil reads as off). Never rename them.
Nothing changes until an item is added. Counts come from `Everyone:Read`
(Tradeskills' `Holdings`; this character's bags are Butler's live read),
kept `KEEP_FOR` seconds while bags and verdicts stand still; without
Tradeskills only the bags here count. So two characters never both let
go, the number is shared out the same way everywhere (`KeepAcross.Share`):
bank and mail (when counted) come off first, then each character's bags in
order of character key. `KeepAcross:Here` is this character's share;
`KeepHere:Effective` takes the biggest of it, Butler's own keep,
Tradeskills' and a list rule, so the `keepHere` rule keeps it ("Keeping 60
for your characters"). `KeepHere:Count`, which Tradeskills reads, stays
Butler's own number. The right-click menu's "Keep Across Characters..."
and Settings' Add Item open `UI/KeepAcross.lua` (Add Item takes the item
on the cursor, else asks for a name, ID or link). Settings, Errands page,
KEEP ACROSS CHARACTERS: a dark glass list (ITEM, KEEP, HAVE, STATUS "Kept"
or "Short N"), a click shows each character's whole name with "60 bags,
30 bank", right-click changes it; Count Bank and Count Mail; the open rows
last the session. Tested in `tools/test_keepacross.lua`.


## Mail to anyone and Mail Rules

A player asked for several mail rules (a guildie getting all their Light
Feathers), and the owner said build it from a mockup (2026-11-12, words
approved). `Logic/MailRules.lua`:

- Always Mail To takes any whole name, not only the player's own
  characters: the item menu's mail page has YOUR CHARACTERS, OTHER PLAYERS
  (names typed before and anyone an item already mails to,
  `MailRules:OtherNames`) and Type a Name... (`MailRules:TypeName`: first
  and last unless it is one of the player's own, never the one playing).
  Typed names are kept account wide in `mailNames` (newest last, at most
  `MailRules.KEEP`; never rename it). Nothing else is new in the save.
- Settings, Bank Alt page, MAIL RULES: one dark glass list of every mail
  rule (`MailRules:All`): Always Mail items, your lists' Mail To and mail
  Butler learned, and with Show Kinds each ticked kind and where it goes.
  Columns ITEM OR KIND, GOES TO and FROM sort for the session. A name
  that isn't one of the player's characters shows in amber. A click
  changes who gets it (`MailRules:Change`, the item menu's mail page;
  a learned mail becomes Always mail), right-click has Change and Remove
  (`MailRules:Remove`, where each rule lives). Add Rule takes the item on
  the cursor, else asks for a name or ID (`KeepAcrossUI.Find`).
  `SettingsUI:SyncMailRules`. Tested in `tools/test_mailrules.lua`. Not
  yet seen in game.


The list Keep Here box saves on the list it was filled for
(`controls.listsKeep.forList`, set by `SettingsUI:SyncLists`), and a new
pick in the list picker saves a number still being typed first (a bug
pass, 2026-12-14: a number typed for Herbs went to Cloth when Cloth was
picked before Enter). Tested in `tools/test_listkeepbox.lua`.
## Your Tradeskills lists

The owner said build it (2026-10-19, from a mockup), with Tradeskills'
own list rules (its "List rules"): each of the player's Tradeskills lists
can have Mail To (one of the player's characters) and Keep Here (that many
of each, on every character). Tradeskills only holds the lists
(`Butler:Lists()`, with each list's `id`); Butler does the work.
`Logic/ListRules.lua` keeps them account wide by list id, so a rename keeps
them: `listRules[id] = { mailTo = full name, keep = count }` (never rename
it; a list with neither has no entry, so nothing changes until a rule is
set). An item on two lists follows the first on Tradeskills' Lists view
that has a rule (`ListRules:For`). Keep Here joins `KeepHere:Effective`:
the biggest of Butler's own keep, Tradeskills' and the list's wins (the
list's name comes back second when it is the biggest). Mail To is the rule
`lists` ("Your Lists" on the Order page), after the Always mail list:
"On your NAME list, keeping N" mails the rest past the keep, "Your NAME
list keeps N here" keeps the rest; never bound items, never the character
playing, so once the items reach that character they stay, as with Always
mail. Settings, LISTS page, YOUR TRADESKILLS LISTS: a list picker, "Mail
To:" and "Keep Here:". Tested in `tools/test_listrules.lua`.

## The rule order

The owner said build it (2026-10-17, from a mockup): Settings has an ORDER
page (`UI/RuleOrder.lua`, `RuleOrderUI`) that lists the rules
`Verdicts:Decide` asks, in the order it asks them. Equipment sets are
always first (`Verdicts.FIRST`), the best price and Look at it always
last (`Verdicts.LAST`). Quest items were fixed first too until the owner
asked for them to move (2026-12-05): `quests` now leads
`Verdicts.DEFAULT_ORDER`, so an order saved before then gets it on top,
where it always sat, and its switch is the Keep page's Quest Items switch
(`questItems` through `OWN_SWITCH`; off, quest starters and bound quest
items are still kept). Tested in `tools/test_ruleorder.lua`. The rules between (`Verdicts.DEFAULT_ORDER`, each a
step in `Verdicts.STEPS`) are dragged by their grip, the others sliding
out of the way, and each has a tick box. A rule with a setting of its own
(`Verdicts.OWN_SWITCH`: alt upgrades, common gear drops, Disenchant greens here) ticks that
setting; Sell below and the bank alt have an Open button to their pages
instead. Saved account wide, never rename either: `ruleOrder` (the ids in
order, nil while it is the usual one; `Verdicts:Order` drops unknown and
repeated ids and puts a missing one back after the rule it follows in the
usual order, so a rule added later finds its place) and `rulesOff` (`[id]
= true`). Set Default (`Verdicts:SetDefault`, also `/bbutler order
default`) clears both; Undo Move takes back the last moves and ticks for
the session. In any order `Allowed` holds: an upgrade to wear now is never
sold, auctioned, broken or mailed except by the player's own lists,
nothing bound is mailed, nothing is mailed to the character playing. The
rows move by an OnUpdate only while one is moving. Tested in
`tools/test_ruleorder.lua`.

## Butler on tooltips

A player asked; the owner said yes (2026-10-13): Butler as the last tooltip line, only when Butler is loaded. `UI/VerdictTip.lua`
adds one line to the tooltip of an item in the bags of the character
playing: "Butler: Sell" (or "Butler: Mail to FULL NAME"), with what one is
worth (the verdict's `unit`) on the right. Last line: its post call (or
`OnTooltipSetItem` script hook) goes in `VerdictTip.DELAY` (1 s) after the
first `PLAYER_ENTERING_WORLD`, so it runs after Who has it and the lines
other addons hook at login. Only GameTooltip and ItemRefTooltip; nothing
is written on them. Smooth play: a hover reads one slot (the hovered bag
button's `GetBagID`/`GetID`, else where Butler's last read saw the item,
read again to be sure), takes the window's row when `Verdicts.groupCache`
is current, else `Verdicts:Judge` for that one item (kept). Butler reads
the bags only while its window or a vendor is up, so a hover that finds
nothing on stale bags asks for one `Bags:Scan()`. "Butler on tooltips" on
the General page (`verdictTip`, account wide, on unless unticked, never
rename it) and `/bbutler tooltip`. Tested in `tools/test_verdicttip.lua`.


## Vendor price on tooltips

A player asked for what an NPC vendor charges for each item, and the owner
said build it (2026-10-22, words approved): "Vendors sell it for 25c" goes
on any item's tooltip (carried or not), under the Butler line, only when a
vendor is known to sell it; never the price the item data carries for
everything. `Logic/VendorPrices.lua` reads every vendor the player opens
(`MERCHANT_SHOW`/`UPDATE`, settled `SETTLE`, `BUDGET` items a frame,
`Ammo.MerchantItem`) and keeps the price for one account wide in
`vendorBuyPrices[itemID]` (never rename it); token items and anything under
a copper for one are skipped. Butler's own price wins; without one it asks
Tradeskills, inside a pcall, read only:

```lua
_G.BlackthornesTS.Butler:VendorPrice(itemID)   -- copper for one, or nil
```

"Vendor Price:" on the General page, Off, Shift or Always (`vendorPrice`,
on unless picked Off, never rename it; Shift key `vendorPrice`). `/bbutler
probe` has a "vendor prices" line. Tested in `tools/test_vendorprices.lua`.
If Tradeskills changes the call, change `VendorPrices.FromTradeskills`.

The same player asked for the sell price, the owner said build it
(2026-11-18, from a mockup, words approved): the same box adds "Vendors pay
5c each" above the charge line, from `Items:SellPrice` (the item card's
price wins), on any item that can be sold. With Shift held on a bag slot,
"This stack of 20: 1s" follows it (`VendorPrices.StackCount`, the slot from
`VerdictTip.OwnerSlot`, checked against the item). Nothing new in Settings.

## Off, Shift or Always on tooltips

A player asked, the owner said yes (2026-10-18): each tooltip line an
addon adds is Off, Shift (only while Shift is held) or Always, picked on a
stepper in Settings (`SettingsUI.TooltipShiftControl`). Nobody's settings
change: a line that was on reads as Always and one that was off as Off.
`UI/TooltipShift.lua` is the same file in all five addons (a fix to it
belongs in all five): `ns.TooltipShift` `:Mode`, `:Apply`, `:Shows`
(asked every time the tooltip is built, never kept in a cache) and `:Held`
(adds "Hold Shift for more." once a tooltip, shared through
`_G.BlackthornesTooltipShift`, whose one frame redraws GameTooltip on Shift
only while a line is on Shift). Butler has two lines on the General page:
`whoHas` ("Who Has It:") and `verdictTip` ("Butler on Tooltips:").
Whether each is on stays in `whoHas` and `verdictTip`; the Shift choice is
kept account wide in `tooltipShift[key] = true` (never rename any of them;
nothing is written until Shift is picked). The verdict stays Butler's last
line, so the hint goes after it: Who has it notes a held line in
`WhoHas.held` and `VerdictTip:Decorate` adds the hint at the end (Who has
it adds it itself in the second before the verdict's hook goes in). Tested
in `tools/test_tooltipshift.lua`.

## The trash can

The owner asked (2026-10-13) for a small can on the item worth the least
when a player's bags are full. `UI/Trash.lua`: while a bag window is open
and the bags that take anything have no free slot (`Trash.FREE`, 0; the owner
asked, 2026-10-13, for it to go when a slot frees), a gold can
(`Media/Trash/TrashCan.tga`, drawn by `tools/make_trash_art.py`; rerun it,
never edit the TGA) sits on the top right of the stack worth the least
(`Trash:Pick`: the verdict's `unit` times the stack) among items Butler
would Sell, Auction or Disenchant anyway (`Trash.FROM`), priced, not
locked, not a quest item. A trade good counts as
`Trash.MATERIAL_LEAN` (1.5) times its worth, so close calls go to junk;
and two short stacks of one item that fit in one slot come first: the can
says "Stack these to make room" and a click joins them (`Trash:Merge`,
the owner 2026-10-16). Keep, Mail, Bank, Wait and Look at it never get
it. A red glow lies round that slot too, pulsing slowly (the owner,
2026-10-19; `Trash:Glow`, `Media/Trash/PickGlow.tga` from the same tool,
`Trash.GLOW_REACH`), our own frame with no mouse, shown and hidden with
the can. The can never deletes (Swap when full is the one place Butler
does): a click picks the item up
(`C_Container.PickupContainerItem`, after reading the slot again) and says
to drop it outside the bags, where the game's own box asks first. The can
is Butler's own button on UIParent, anchored to the game's item button
(found as Equipment's `BagIcons` does); the bag windows are only hooked
(`UpdateItems`, `OnShow`, `OnHide`). Hidden in combat, at a vendor and while
the cursor holds something. "Trash can when full" on the General page
(`trashCan`, account wide, on unless unticked, never rename it) and
`/bbutler trash`. Tested in `tools/test_trash.lua`.
Farmer has the same can by its own prices (its `UI/Trash.lua`, same art
and tool) and stands down while `_G.BlackthornesButler.Trash` exists, so
only one shows; keep `ns.Trash` on the global, or change Farmer's
`Trash.ButlerHasIt` too.


`Trash:Merge` stacks only stacks with one verdict (`Verdicts:VerdictOf`;
a bug pass, 2026-12-14). Keep on This Character splits a kept stack off
the rest, and with the bags then full the can asked to stack the two again,
so Butler split once more, up to `KeepHere.SPLITS` times a window opening.
Tested in `tools/test_trashsplit.lua`.
## Swap when full

A player asked on Classic Era, the owner said build it from a mockup and
then asked for the same here (2026-10-28): with the bags full, a popup
beside the loot window offers to swap the item the trash can would pick
(`Trash:Pick`) for loot worth more that has nowhere to go
(`SwapWhenFull:BestLoot`, `Fits`: no stack with room, no profession bag
that takes it), each at Butler's own worth. `UI/SwapWhenFull.lua`: Swap
destroys the cheap item in that one click (the owner: ticking the box
means the player wants Butler to do it; the only place Butler deletes,
`Swap:Take` picks the slot up, checks the cursor holds that item, then
`DeleteCursorItem`), and once its slot is empty and the loot window is
still open, Butler loots that item (`FollowSwap`, `LootSlot`). Not Now
and the close gem put it away until the next loot window; hidden in a
fight. "Swap When Full:" on the General page (`swapWhenFull`, account
wide, off unless ticked, never rename it), its hover saying what it
offers and that nothing goes until Swap is clicked (2026-11-14). `/bbutler probe` has a "swap
when full" line. The same file as Classic Era Butler's; a fix to one
belongs in both. Tested in `tools/test_swapwhenfull.lua`.
Quest loot always gets the offer (the owner, 2026-11-06): loot
the game flags as a quest item, item class 12 or an item an open quest
collects (`Swap.IsQuestLoot`) comes before other loot whatever its worth,
against `Trash:Pick`, else the cheapest Wait item (`Swap.QUEST_FROM`,
`Trash:Pick(bags, from)`); Keep, Mail, Bank and Look at it never. The
popup then says "Your bags are full. You need this for a quest." and the
row "Quest item". Swap itself never destroys a quest item: `Swap:Take` reads
the bag item again and refuses one the game flags, item class 12 or an
open quest collects (2026-11-07; Not Now and the close gem destroy nothing).
No swap is offered while two short stacks of one item fit in one slot (`Trash:Merge`, the same check the trash can makes first): stacking them makes room without destroying anything (2026-11-07). Tested in `tools/test_swapquest.lua` and `tools/test_swapwhenfull.lua`.

## The Throw Away button (taken out)

Built 2026-11-06 (shipped in 1.6.0) and taken out again the same day at
the owner's word; never add it back unasked. `throwAwayButton` stays in
players' saves, unread; never rename it or reuse the name.

## The Bags window

Players kept asking for a bag window in our style, and the owner said
build it inside Butler (2026-10-19, from a mockup whose words he approved,
with a one huge bag choice). Never name another bag addon in the repo,
PRs or posts. `Logic/BagView.lua` works out what it shows;
`UI/BagWindow.lua` draws it in the house frame (plate "Bags", portrait,
close gem, size grip, dark glass well). Off unless ticked: "Use Butler
Bags:" under BAGS on the General page, and `/bbutler bags [on|off]`
(alone it opens or closes the window).

- **The game's bags are never hidden.** While it is on, the game's bag
  windows (`ContainerFrameCombinedBags`, `ContainerFrame1` to 13) go under
  `ns.Veil` (`UI/Veil.lua`, Equipment's file: see-through, no mouse; a fix
  to it belongs in both), also as each one shows (HookScript OnShow). The
  bag calls (`ToggleAllBags`, `OpenAllBags`, `CloseAllBags` and the like)
  are only post-hooked and settled once a frame: a toggle flips the window,
  else an open shows it and a close hides it. Turned off, the veil comes off.
- **Squares** are the game's `ContainerFrameItemButtonTemplate` on a holder
  per bag (`SetID(bag)`, `SetID(slot)`), so clicks, drags, tooltips and
  using items are the game's own; our own button if the client refuses
  it. Made `MAKE_BUDGET` a frame, never in a fight: in a fight only what
  each square shows is painted, and the layout waits for
  `PLAYER_REGEN_ENABLED`. `/bbutler probe` has a "bag window" line.
- **Group By:** What To Do (Butler's verdict groups in Butler's order, with
  Fill mail and Move to bank on their headings), Item Type (QUEST, ARMOR,
  WEAPONS, TRADE GOODS, FOOD AND DRINK, OTHER, greys under Sell) or One
  Grid (every slot in bag order, empty ones too; a bag that takes only
  some things, such as a mining bag, on rows of its own,
  `BagView.GridSections`, so what Sort puts there is not mid-grid), or By Bag
  (a player asked, the owner said build it from a mockup, 2026-11-08:
  `bagGroupBy` "bag", `BagView.BagSections`, one section a bag in bag bar
  order, its icon, name and "N free" on the heading, the game's bag tooltip
  on its hover, every slot in order, empty ones too). Search by name or ID and
  the Upgrades, To Sell, For My Crafts and For My Goals chips dim what does
  not match. Marks come from `Verdicts` and the sisters' answers
  (`BagView:Marks`, kept per `Verdicts.version`); the gold coin is for
  vendor items only (`vendor`, the owner 2026-10-20), never auction ones; new items glow until
  hovered, by the game's own new item flag (`C_NewItems`, which lasts
  through a /reload), else by counts from the first full read this session
  (never the empty list a /reload starts with, which lit every item,
  2026-10-20); nothing saved. The game's flags are cleared for what is
  carried at that first read and whenever the window closes
  (`BagView:ClearNew`, as the game's bags do on close; veiled, they never
  did, so every slot stayed flagged), and the template's own blue glow
  (`NewItemTexture`, `BattlepayItemTexture`, its flash) is kept out of
  sight (`QuietTemplateGlow`). Tested in `tools/test_bagnewglow.lua`. Sell and Disenchant stay in the
  main Butler window. Sort shows only when the game has a bag sort.
- **Bank** and **Everyone** tabs are view only: the bank read live at a
  banker, else the newer of Butler's own copy and Tradeskills' saved one;
  Everyone is All characters' list (needs Tradeskills). Butler's copy (a
  player's report, 2026-11-10: the tab forgot the bank once they left) is
  kept by GUID in `bankCopies[guid] = { at, items = { [itemID] = count } }`
  (account wide, never rename it), written at the bank's open, after
  `PLAYERBANKSLOTS_CHANGED` and as it closes (`BagView:NoteBank`,
  `KeepBank`), never from a read that saw no bank slots. Tested in
  `tools/test_bankcopy.lua`.
- While it is on, the trash can and its red glow go on this window's
  squares instead of the game's veiled ones (`Trash.BUTLER_BAGS`,
  `BagWindow:ButtonFor`, only on Your bags, 2026-10-20: the window had
  drawn only a thin red edge, full bags or not); `Bags:Wanted` reads the
  bags while it shows; `Verdicts:Redraw` redraws it.
- Equipment reads `BagWindow:ButtonFor(bag, slot)` too, read only in a
  pcall, to light the square of the item on its Put It On strip gold
  while the strip shows (2026-12-17; its own frame laid over the square).
  Keep the name and shape; if it changes, change Equipment's notes too.
- **Empty slots always show** (the owner, 2026-11-01; the Empty Slots
  tick box from 2026-10-20 is gone): under What To Do and Item Type an
  EMPTY SLOTS group comes last (`BagView:WithEmpty`), and One Grid keeps
  every slot in place. EMPTY SLOTS counts only the bags that take
  anything, so its number matches the foot's "N free" (a player saw 5
  against 2 free, 2026-11-01); a bag that takes only some things puts its
  empty slots on rows of their own under it, with no heading. `bagEmptySlots` stays in the save, unread; never
  rename it. The foot's "N free" is bigger and turns amber
  and red as Free bag space does (`BagWindow.FREE_SIZE_UP`,
  `FreeSpace.Level`).

- **Alt + right-click** (a player asked, the owner said build it from a
  mockup, 2026-11-12): on a square on the Bags tab it opens Butler's item
  menu, the one a row's right-click opens in the Butler window
  (`BagWindow:AltClick`, a HookScript on OnClick, so the game's own click
  runs as before; `BagWindow.MenuData` finds the row, else makes one from
  the slot). Not in a fight. A small dim line at the foot says how, Bags
  tab only (`BagWindow:PlaceHint`: beside the gold when it fits, else on
  its own line under it). No tooltip line and no drag and drop (the
  owner). Tested in `tools/test_bagaltmenu.lua`.
- **The keyring** (a player's report, 2026-11-14: it didn't open or show):
  Butler Bags doesn't show the keyring, so the game's window holding it
  (`BagWindow.HoldsKeyring`, its bag ID `BagWindow.KeyringID()`:
  `Enum.BagIndex.Keyring`, else `KEYRING_CONTAINER`, else -2) is never
  veiled, and one veiled as a bag and reused for the keyring has its veil
  lifted when it shows (`CoverFrame`). `ToggleBag` on the keyring never
  opens or closes Butler's window. Tested in `tools/test_bagkeyring.lua`.
- **In a fight** (a player's report, 2026-11-15: it wouldn't open in
  combat). Its squares are the game's item buttons, so the game may guard
  the window, and then addon code can't show or hide it in a fight
  (`BagWindow:Locked`). So it is readied before any fight (`Secure`: built,
  placed, squares made, at login and when turned on; in a fight it waits
  for `PLAYER_REGEN_ENABLED`), and `SecureHandlerWrapScript` lines on the
  game's bag windows show and hide it from the game's own guarded code,
  only in a fight and never for the keyring; the game's windows are only
  wrapped, never touched. A guarded window's close gem gets a secure
  cover, up only in a fight (`SecureClose`). Not guarded, `Settle` shows
  and hides it as before, in a fight too. Drawing happens in its OnShow
  (`Opened`), whoever shows it. Tested in `tools/test_bagwindow.lua`. Not
  yet seen in game.
  Still empty in a fight (the owner's report, 2026-11-21: no potion could
  be used from it): its squares were placed only once it had been opened.
  Now they are laid out while it is closed, out of a fight
  (`BagWindow:Prepare`, with `preparing` letting `Draw` run hidden): once
  the squares are made by `Secure` or `ReadyKey`, about a second after
  the bags change while closed (`PrepareSoon`, once a burst), at
  `PLAYER_REGEN_DISABLED` for what still waits (lockdown is not on yet),
  and after a fight. It opens on Your bags after a close on Bank or
  Everyone, where the squares are. Only a guarded window keeps its squares
  still in a fight (`Locked()`); one the game doesn't guard lays out as
  ever. A fight that stops the squares being made picks up after
  (`MakeAfterFight`, `MakeWaited`); before, `done` was lost and the
  window stayed half made. The bag is written on a square
  (`SetBagID`) only when the game's click doesn't read it from the holder
  already (`BagWindow.ReadsBag`), since a value written by addon code and
  read by the click marks it as ours, and the game refuses to use an item
  from it in a fight. Tested in `tools/test_bagwindow.lua`. Not yet seen
  in game.
  Headings and tabs in a fight (found reading the code, 2026-11-22):
  `Draw` hid every heading first and a guarded window's `DrawBags` only
  repaints, so each redraw in a fight left the squares with no headings
  until it ended; and a click on Bank or Everyone drew that list over
  squares that can't be hidden. A guarded window in a fight now keeps its
  headings and its width, and `SetTab` keeps the tab it is on. Not
  guarded, nothing changes. `BagWindow.HeadingAt(index)` is for the test.

Saved, account wide, never rename them: `bagWindow` (off unless ticked),
`bagGroupBy`, `bagItemSize`, `bagItemLevel`, `bagNewGlow`, `bagEmptySlots` (unread), `bagScale`,
`bagPoint`, `bagRelPoint`, `bagX`, `bagY`. Tested in
`tools/test_bagwindow.lua`.

Item Size grows what sits on a square (a player saw it, 2026-11-21: at
Large or Larger the rarity glow and item level stayed Normal size). The
game's template draws `IconBorder`, its overlays and its frame texture at a
fixed size for 37 pixels, so `BagWindow.FitSquare(button, size)` (called
wherever a square is sized) scales each by `size / SIZE_PIXELS.normal` from
the size it had when first seen, and Butler's item level font and mark with
it. Only textures and our own pieces change; the same size twice does
nothing. Tested in `tools/test_bagiconsize.lua`. Not yet seen in game.

### The Butler Bags key

The owner pressed Start Fix (2026-11-17): a key on the
game's Key Bindings page, "Butler Bags" under a "Blackthornes Butler"
header (`Bindings.xml`, new; the game loads it by itself, it is not in the
TOC, and `tools/check_package.py` allows it), opens and closes the Bags
window on its own, whether "Use Butler Bags:" (`bagWindow`) is on or off,
so a player can keep another bag addon on the game's bag key. With the box
off nothing is hooked or veiled; the game's bags are left as they are
(`CoverGame` and the `OnShow` hook already ask `On()`). The key clicks a
hidden `SecureHandlerClickTemplate` button, `BlackthornesButlerBagsKey`
(`BagWindow.KEY_BUTTON`, `BagWindow.BINDING`; never rename either, players'
bindings are saved by that name), registered for `AnyUp` with
`useOnKeyDown` off. Out of a fight its Lua click runs `BagWindow:KeyPressed`
(`Toggle`); in a fight, once the window is guarded, its `_onclick` line
shows or hides it, and `KeyPressed` stays out (`Locked()`). The window is
readied for the key (`BagWindow:ReadyKey`: built, placed, squares made,
handed to the button as frame ref `bags`) only once a key is bound
(`GetBindingKey`, checked at enable and on `UPDATE_BINDINGS`), and waits
for a fight to end. `Secure()` hands the frame to the button too. Tested in
`tools/test_bagkey.lua`.

## Butler's voice

The owner asked (2026-10-11) for Moroes, Karazhan's butler, to answer when
the player opens Butler ("You rang?", file 555818) and closes it ("Now,
where was I? Oh, yes...", 555814); he tested both IDs in game. `UI:Say`
plays the game's own file by ID (`PlaySoundFile(id, "Dialog")`), so no
Blizzard audio ships in this public repo. It must never speak over an
NPC, and the client can't say when one is talking, so a line is said only
when the player opens the window (`UI:Toggle`, `/bbutler all`) or closes
it (its OnHide, unless `LeftVendor`/`LeftPlace` closed it:
`closingByItself`), and never while a vendor, mailbox, bank or any NPC
(`UnitExists("npc")`) is open (`UI.AtAnNPC`). A window that comes up by
itself (`UI:Show`: vendor, mailbox, bank, Jobs at login) says nothing.
Each line waits `UI.VOICE_GAP` (180 s). "Butler's voice" on the General
page (`voice`, account wide, on unless unticked; never rename it). Tested
in `tools/test_voice.lua`.

## German translation

The owner said yes (2026-10-12) to German in Butler, after Pets' pilot and
Farmer. Players are told the language as "Deutsch"; the code names stay
`deDE` and `Locale/deDE.lua`. It ships with 0.2.0.

- **English is the key and the fallback.** `Locale/Locale.lua` (first in
  the TOC, Pets' file) makes `ns.L`, whose missing keys answer the key
  itself; `L.Format(key, ...)` is `string.format` on the translation and
  puts values named by place (`%2$s ... %1$d`) in order.
- **Adding a string:** `L["English text"]` or `L.Format("English %s",
  value)`, a literal where it is written, one whole sentence a key (never
  pieces joined with `..`), both forms for a plural; add its line to
  `Locale/deDE.lua` (informal "du", a polite butler's voice) and run
  `python tools/check_locale.py` (warns only; keep it at 0 missing).
  `tools/test_locale.lua` loads Butler as a German client.
- **Left in English on purpose:** slash command words and typed words
  (`off`, g/s/c), saved and internal keys (verdict keys; `Verdicts.LABELS`
  only shows them; Ammo's `word`, with `label` shown), secure button
  macros, mail subjects that are matched (`Learning.ADDON_SUBJECTS`),
  Ammo's English DPS fallbacks, data and client names, debug lines and
  every `ProbeText` (`/bbutler probe`).
- German runs about 30% longer: buttons grow to fit and rows wrap; a new
  fixed width must wrap or grow, never end in "...".

## Simplified Chinese, French, Spanish and Russian

The owner asked (2026-10-18) for Simplified Chinese, French, Spanish and
Russian in every addon, after a player asked for Chinese. They work like
German: written by us from the English keys, never from a player's or
anyone else's file (the owner turned down a player's zip for safety).
`Locale/zhCN.lua`, `Locale/frFR.lua` ("tu"), `Locale/esES.lua` (one
Spanish for both Spanish clients: it loads on "esES" and "esMX", neutral
words, "tú") and `Locale/ruRU.lua` ("ты"), each in the game's own words
and a polite butler's voice, listed in the TOC after deDE. Talk to the
owner about "Simplified Chinese", "French" and so on, never the codes.
Every new string gets a line in all five files; `tools/check_locale.py`
checks them all. Group headings go through `:upper()`, which leaves
Chinese and Cyrillic as they are. Tested in `tools/test_locale.lua`. Not
yet seen in game.

## How this repo was set up

It copies Pets (itself Equipment's, itself Farmer's) on purpose, so check the
sisters before inventing a convention:

- **Layout** `Core/ Data/ Logic/ UI/ Probe/ tools/ docs/`, one module per file through
  `ns.NewModule`, no Ace3 or LibStub. The global is `_G.BlackthornesButler`,
  the commands `/bbutler` and `/butler`, the saved data
  `BlackthornesButlerDB` (account) and `BlackthornesButlerCharDB` (per
  character). Never rename them once released.
- **Palette** is the house one (`ns.COLORS`). `UI/Theme.lua`,
  `UI/Widgets.lua`, `UI/Minimap.lua` and `UI/Settings.lua` are Pets' with
  the pet parts taken out. The minimap button starts at 290 degrees, clear
  of Tradeskills' at 170, Farmer's at 200, Equipment's at 230 and Pets' at
  260. The TOC icon is `INV_Misc_Bag_08`.
- **Tools** (`syntaxcheck`, `lintcalls`, `runtests`, `check_release`,
  `check_package`, `check_private_files`, `announce_discord`,
  `post_general` and their tests, `link.ps1`, `deploy.ps1`) are Pets' with
  the names changed. If one of them gets a fix in a sister repo, bring it
  here too.
- **Tests** are `tools/test_*.lua`, found by name. `tools/testenv.lua` loads
  the files the TOC lists, so there is no second list to keep.
- **PRs** follow the sisters' habit: a "Before:" and an "After:" paragraph
  in plain words, then a short "How" naming the functions and tests touched,
  that the checks pass, and whether `/reload` is enough. Release PRs are
  `release/X.Y.Z` branches titled "Changelog for X.Y.Z".
- **CurseForge:** project **1739020** (the owner created it 2026-10-11),
  on the TOC's `X-Curse-Project-ID` line. The first release is 0.1.0. The
  repo needs the `CF_API_KEY`, `DISCORD_WEBHOOK_URL` and
  `DISCORD_GENERAL_WEBHOOK_URL` secrets, which he sets himself. The logo
  follows the house style: a dark 512 px tile, the gold satchel, grey
  "BLACKTHORNES" and gold "BUTLER".
- **API findings** go in `docs/FOREVER_API_FINDINGS.md`. Tradeskills',
  Equipment's and Pets' files of the same name record what the Forever client
  does for their areas; read them before relying on an API.

## The tabs

The owner said build it (2026-10-27, from a mockup): Settings is always the last tab, in every addon. The Butler window has
hanging tabs (`UI/ButlerTabs.lua`, Pets' `UI/PetsTabs.lua` trimmed): Your
Bags, All Characters, then Settings flush right (`right = true` on a tab
in `Widgets.CreateTabStrip`, laid out again by `strip:SetRoom` when the
window grows). The header has no Settings or view button any more; Sell,
Fill mail and the other buttons stay by their lines. Your Bags and All
Characters are the main window's two views; Settings is its own window
that opens in its place (`ButlerTabs:Take`), one size for both (`Need`,
`Size`; the Settings pages are the widest) and one scale (`windowScale`).
The place is `windowLeft`/`windowTop`, account wide, never rename them.
`ButlerTabs.switching` keeps a tab change from saying the closing line or
letting go of the vendor or mailbox, and Tradeskills' mail panel stays
covered while Settings is up. The minimap's right-click still opens
Settings. Tested in `tools/test_butlertabs.lua`.

## The one window

The owner approved the mockups and said build it (2026-10-30): one
house-look window with a rail down its left side, a button for each
Blackthornes addon loaded (Farmer, Tradeskills, Equipment, Pets, Butler),
and the picked addon's own tabs beside it; one size, one size grip, one
fold gem, one place. It was built first in the Classic Era copies and
copied here by hand for Forever; nothing here reads or changes the Classic
repos. `UI/SharedWindow.lua` is the same file in all five Forever addons
(a fix to it belongs in all five), and so is `tools/test_sharedwindow.lua`;
like the shared minimap button, every copy signs up in
`_G.BlackthornesWindow`, each addon joins with `SharedWindow:Join` (beside
its `SharedMinimap:Join`), and the copy with the highest `FILE_VERSION`
builds the window. Forever counts its own `FILE_VERSION` from 1. An addon
whose pages have moved in gives `host = { enter(area), leave() }`; until
then its rail button opens its own window, so every addon works as before.
On unless unticked ("One Window:" on the General page; nil reads as on,
and a player who ticked or unticked it keeps that). Saved in every loaded
addon's account save, account wide, never rename them: `oneWindow`,
`oneWindowAt` (the newest wins), `oneWindowPick`, `oneWindowLeft`,
`oneWindowTop`, `oneWindowScale`. Floating pieces (Kills & Loot, arrows,
plaques, the loot feed, the XP bar, Feed buttons, the upgrade quest panel
and the like) stay their own.

Docking: while the game's auction house, mailbox, vendor or trainer window
is open and the one window is up, it sits beside it
(`SharedWindow.PLACES`, `Arrived`, `Dock`, by screen position only, never
in a fight), its rail a row of emblems along the top. Moving it there
saves nothing. When the game's window closes it goes back to its own place
(`Undock`) and to the addon open before (`Left`, `hub.back`). Forever's
client can close those windows through the interaction manager without
the old close event, so `PLAYER_INTERACTION_MANAGER_FRAME_HIDE` undocks
too (`SharedWindow.InteractionPlace`: `Enum.PlayerInteractionType`'s
MailInfo, Merchant, Trainer and Auctioneer, else 17, 5, 7 and 21); a later
close event for the same place changes nothing. At the auction house only
Tradeskills is needed (`PLACES.auction.only`). Tested in
`tools/test_sharedwindow.lua`.

Kept beside (2026-10-31, FILE_VERSION 3): while a game window is open, a
watcher on the one window (`SharedWindow.Keep`, every `KEEP_EVERY`
seconds, only while shown, never in a fight) docks it once the game shows
its window late, and places it beside again when the game's window moves
or the one window changes width or scale (`hub.spot`). A window too wide
for the room left was pulled back over the auction house by the screen's
edge, then narrowed to the Auction House tab where it stood. Dragged by
hand while docked, it stays. Tested in `tools/test_sharedwindow.lua`.

Closed by the player (2026-11-01, FILE_VERSION 4): closed while a game
window is open (its close gem, or Escape, which closes the vendor too),
it stays closed when that window goes; it never comes back by itself. Only
an addon closing it on leaving a place, `SharedWindow.Close(true)`, lets it
go back to the addon open before (`hub.byItself`, read in OnHide). Butler
passes it from `UI:LeftVendor` and `LeftPlace` (`ButlerTabs:Closed(frame,
byItself)`). Tested in `tools/test_sharedwindow.lua`. Docked or undocked while folded with the fold gem (2026-11-05, FILE_VERSION 6: a player found it squashed after unfolding), the sizes are worked from the size it opens back up to (`SharedWindow.FullSize`, FoldWindow's `state.width`/`state.full`), never the folded strip's, so it opens at the right size.

Butler's pages have moved in (2026-10-30): `UI/ButlerTabs.lua` is the host
(`ButlerTabs.host`, given to `SharedWindow:Join` in `UI/Minimap.lua`). With
One Window on, opening Your Bags, All Characters or Settings opens the one
window on Butler (`ButlerTabs:Route`), each laid into its area bare of its
own rim and grip (`Enter`, `Bare`), its tabs hung under the one window. A
page hiding only closes the one window when it is a Butler page in the
area and no tab change or swap is under way (`ButlerTabs:Closed`,
`switching`, `leaving`), so picking another addon on the rail never drops
Butler back to its own window. The secure buttons still dock inside the
Butler window (`UI:Dock`). "One Window:" sits on the General page. Tested
in `tools/test_onewindow.lua`.


Each addon gets its own height (the owner, 2026-11-16, after Butler's tall
page with gold goals left every addon after it stretched to the screen's
foot with empty room). Every addon's host only grows the window
(`Grow`), so `SharedWindow.Pick` first puts it back to its own size
(`SharedWindow.Settle`, `SharedWindow.BaseSize`: the usual size, or
docked less the rail and plus the row), its top left corner kept, and the
addon shown next grows it only as far as it needs. Butler's gold goals add
at most `UI.GOALS_MAX_EXTRA` (200) and scroll past it, and
`ButlerTabs:Grow` gives room back when they shrink, never below
`BaseSize`. FILE_VERSION 10. Tested in `tools/test_sharedwindow.lua`
(and Butler's `tools/test_onewindow.lua`).

Butler keeps its size when a Settings list grows long (the owner,
2026-11-18: it still stretched off the bottom of the screen). Settings
asked `ButlerTabs:Need` for its fullest page's height, capped only at the
screen less 160, so a long Keep Across or rule list made every Butler tab
nearly the screen's height; in the one window its plate and buttons went
on top and Butler's tabs hung off the bottom. Now Settings asks only for
its width, the pages scroll, and `ButlerTabs:Size` never goes past
`ButlerTabs.MostHeight()` (the usual 500 plus `UI.GOALS_MAX_EXTRA`). While
Butler is in the one window, its clamp reaches `ButlerTabs.REACH` below
the bottom edge so the hanging tabs stay on screen
(`ButlerTabs:HoldTabsOnScreen`, given back by `LetTabsGo` on leaving).
Show Descriptions no longer makes the window taller either. Tested in
`tools/test_staysonscreen.lua`.

Butler at the vendor (a player's report in #bug-reports, the owner pressed
Start Fix, 2026-11-17; `UI/SharedWindow.lua` FILE_VERSION 13, in all five):
`PLACES.vendor.prefer = "butler"`. Up on another addon as a vendor opens,
`SharedWindow.Arrived` turns the window to Butler (`SharedWindow.Preferred`)
when Butler has moved in and its host's `wants("vendor")` says yes ("Vendors"
ticked, the Butler Bar off; a failing answer counts as no). Unlike `only`, the
row of addon buttons stays. `hub.back` is kept first, so closing the vendor
goes back to the addon open before. Before, the window kept the addon picked
last, and the next vendor after `Left` reopened it came up on that addon.
Butler's own open (`UI:AtVendor`) then finds itself shown and does nothing,
in either order. Without Butler nothing changes. Tested in
`tools/test_sharedwindow.lua` (all five) and Butler's `tools/test_onewindow.lua`.


## The window stays on screen (2026-12-01)

The owner saw the one window hang off the bottom of the screen again
(Farmer tab, 1.40.1), after fixes on 2026-11-01 (`SharedWindow.Fit`),
2026-11-16 (`Settle`) and Butler's 2026-11-18 (`ButlerTabs.MostHeight`).
Why each came back: `Fit` only capped the height. A window whose saved
top sat low kept that top, so a page that grew it pushed the bottom off;
the game's clamp to the screen acts only while the window is dragged.
The cap's 60 pixel margin also left out the rim, plate and size grip, a
host that grew the window without calling `Fit` was never held, and a
new UI scale or screen size was never looked at.

Now (`UI/SharedWindow.lua` FILE_VERSION 19, the same in all five):
`SharedWindow.Room` takes the screen less what reaches past the edges
(`SharedWindow.Reach`: Titanforged's rim and plate, `GRIP_ROOM` below);
`Fit` caps the height (folded, the size it opens to) and then calls
`SharedWindow.KeepOnScreen`, which moves the window so all of it is on
screen, top first, never while dragged or folded, and never writes the
saved place. The window calls `Fit` itself on `OnSizeChanged` and
`OnShow`, after `Dock` places it beside a game window, and on
`DISPLAY_SIZE_CHANGED` and `UI_SCALE_CHANGED`, so no host can skip it.
Guard: `tools/test_windowonscreen.lua` (the same in all five) fails if
the size hook, the move, the dock fit, the screen events or the rim's
room is taken out. Never remove those; a host may still call `Fit`.

## The shared minimap button

A player asked, the owner said build it from a mockup (2026-10-28), in all
five addons: one minimap button for every Blackthornes addon loaded, whose
click opens a small menu (the house frame, "BLACKTHORNES" on the plate, a
dark glass row for each addon with its icon and name; since 2026-10-29 no line under the name, and the menu is as wide as its longest name, measured). A
row's left-click opens the addon, right-click its settings; Farmer's
middle-click brings back its panels and Equipment's Shift-click toggles
the upgrade quest. `UI/SharedMinimap.lua` is the same file in all five (a
fix to it belongs in all five), and so is `tools/test_sharedminimap.lua`.
There is no shared core addon: every copy signs up in
`_G.BlackthornesMinimap`, each addon joins with its own button
(`SharedMinimap:Join`), and the copy with the highest `FILE_VERSION` draws
the shared button and menu. It is on by default (the owner, 2026-10-28):
"Combine Addon Buttons:" in each addon's Settings, ticked unless unticked;
unticked, every addon keeps its own button. Only our own buttons are hidden
or shown, never the game's. Saved in every loaded addon's account save,
account wide, never rename them: `minimapButton` ("shared" or "each", nil
reads as shared), `minimapButtonAt` (the newest answer wins) and
`minimapSharedAngle`. Never call it "One for All" (another addon's name).
Every addon's own button also takes left-click to open and right-click for
settings. Its face is the Blackthornes sign, a gold B in a ring of thorns on
a dark round face (the owner picked it over the anvil, 2026-10-28):
`Media/Frame/MinimapBadge.tga`, drawn by `tools/make_minimap_art.py` (the
same tool in all five; rerun it, never edit the TGA).

The launcher for addon bars (asked 2026-11-17, the owner said build it;
`UI/SharedMinimap.lua` FILE_VERSION 4, the same in all five): when another
addon has already loaded LibDataBroker-1.1, the copy that draws signs up one
launcher named "Blackthornes" with it, once (`SharedMinimap.Launcher`,
`hub.launcher`; tried again at each Apply and at PLAYER_LOGIN, since a bar
may load after us). LibStub is read with `rawget` and the library asked for
quietly (`silent = true`) inside a pcall; we never ship LibStub or the
library, so without them nothing changes. Icon `Media/Frame/MinimapBadge`,
label "Blackthornes AddOns". Clicks (`SharedMinimap.LauncherClick`): left
opens the shared menu beside the bar's frame (`ToggleMenu(anchor)`,
`hub.menuAnchor`), right opens the All Addons settings
(`SharedWindow.OpenAllAddons`, else the first addon's settings), middle runs
Farmer's `middle` (brings back its panels). The tooltip reuses the shared
button's lines, no new words. Never name the bar addon that asked. Tested in
`tools/test_sharedminimap.lua` (part 7).

Left where a button drawer puts it (FILE_VERSION 5, 2026-11-27; a player's
button went missing in a minimap button drawer, the owner said build it):
a drawer takes a button by giving it a new parent. `SharedMinimap.TakenAway(button)`
is true once a button's parent is no longer the minimap; then
`SharedMinimap.Reposition` and each addon's own `UpdatePosition` leave it
alone instead of pinning it back on the ring, where it ended up out of
sight. Show and Hide still follow "Combine Addon Buttons:". Tested in
`tools/test_sharedminimap.lua` (and Farmer's `tools/test_minimap.lua`).

Middle-click for Kills & Loot (FILE_VERSION 6, 2026-12-09, the owner said
yes): with Farmer loaded, a middle-click on the shared button runs Farmer's
`middle` (brings back its closed panels) and the hover shows Farmer's own
`middleTip` line ("Middle-click for Kills & Loot.", from Farmer's language
files). Without Farmer, no line, and a middle-click opens the menu. Farmer's
close line now says "Kills & Loot is closed. Middle-click the minimap button
to bring it back."

## The settings pages (from Tradeskills)

**The shared layout (the owner said build it, 2026-11-17, all five
addons):** own pages first (ERRANDS, KEEP, ORDER, BANK ALT, GOLD), then
TOOLTIPS, WINDOWS, ALL ADDONS, ABOUT, the same names and order in every
addon. The tooltip lines left General for a `tooltips` page; General is
labelled WINDOWS but keeps its key `general`, so a saved page still
opens. The BAGS rows stay on WINDOWS, column 2.

The owner asked (2026-10-09) for Tradeskills' Settings upgrade in Pets,
Equipment and Farmer, and Butler copied it. `UI/SettingsPages.lua` is the
same file in all four (a fix to it belongs in all four): category pages
along the top (`settingsPage`, the one left on), two columns a page, what a
setting does as the row's tooltip, "Find
a setting", and Text size (`textSize` normal/large/larger adds 0/1/2 to
`Theme.sizes`, a lookup over `Theme.BASE_SIZES`; read once, so it waits for
/reload). The window fits its fullest page, so no page scrolls. Add a
setting with `pages:Row(page, column, label, description)` and
`pages:Section(page, column, "HEADING")` in `UI/Settings.lua`; every
`/bbutler` command that changes a setting has a control there, but never
one that deletes data. Chat-only commands that only list things in chat
(help, jobs, lists, upgrademail, gold, training, goals) are typed only
(the owner, 2026-10-15; `CHAT_ONLY` in `tools/test_settings.lua`). The
owner's standard for rows (2026-10-15): Title Case labels ending ":",
one-word controls ("On", "Show", "Open"), and a hover only when it is
needed (a row given nil shows no tooltip and nothing under it). The
minimap button always shows: no row, no `/bbutler minimap`, and a saved
`minimapHidden` is kept but not read. `reset confirm`, which empties the
player's lists, stays typed.
Word choices are drop-downs, never < > pickers or word steppers (the
owner, 2026-10-23): `Widgets.CreateChoice` takes a stepper's opts
(min, max, step, value, format, onChange) on Pets' `Widgets.CreateDropdown`
and answers `SetValue(value, silent)`, `GetValue()`, `.text` and
`:Pick(value)` (what a menu click does); only numbers keep a +/- stepper.

## The house frame (Titanforged)

The owner picked this look for all the addons on 2026-10-04 from two mockups
(the other was "Arcane Glass"), and Tradeskills got it first. It's the
game's own window shape with the light turned up: a gold metal rim with
corner gems, a round portrait with the addon's emblem, the name on a plate
across the top edge and a red close gem. Buttons are raised metal with gold
labels, and the main action is solid gold with dark "ink" lettering; a
primary button given its own dark `baseColor` keeps a gold label, or it
reads as an empty box (checked in `tools/test_titanforged.lua`).

It lives in `UI/Titanforged.lua` (`Titanforged:Dress(frame, opts)`,
`:Opened(frame)`), with the art in `Media/Frame/*.tga`, drawn by
`tools/make_frame_art.py`; rerun it, never edit the TGAs. All are
Tradeskills' copies (by way of Pets). Butler's emblem is the **satchel**
(`EMBLEM = "satchel"`): a bag with a handle, the flap's edge and a coin cut
out, drawn here so it reads at the 36 px the portrait shows it. The Butler
window wears the full frame, its list in a well (`Theme.Recess`); Settings
has the plate and close gem but no portrait, which would sit over its first
heading. Glows and glints follow Effects (`effectsLevel`, `Motion.Level()`).
Anything placed inside a dressed window
stays 6 pixels in from its edge, or it covers the rim.

List rows are dark glass, as in the other addons (the owner picked it
2026-10-10 over a gold glow that lit every row): `glass`/`glassAlt` bands
in the well with a fine line under each, the gold wash only under the
mouse. A gradient that fades goes through `Theme.LightGradient`, which
hides it at 0; faded with SetAlpha alone it stayed lit on Forever.

## The fold gem

A player asked, the owner picked the mockup (2026-10-24), in all five
addons: a small gold gem left of a window's red close gem folds the window
down to its plate and opens it back up. `UI/FoldWindow.lua` is the same
file in all five (a fix to it belongs in all five), and so are
`tools/make_fold_art.py` (draws `Media/Frame/FoldGem.tga`; rerun it, never
edit the TGA) and `tools/test_foldwindow.lua`. `FoldWindow:Add(frame,
{ onToggle, canFold })` after `Titanforged:Dress`; it sits on the trim, so
`Titanforged.lua` and `BlizzardLook.lua` are untouched. Folded, the window
keeps its place and width and is `FoldWindow.HEIGHT` tall: the rim, fill
and halo stay (`FoldWindow.Keeps`, by where each lies), the bottom corners
and everything else on it hide and stay hidden while folded, and it can
still be dragged. The gem again, closing it, or opening it by a command or
the minimap button opens it full (`Unfold`). In a fight it will not fold
over a button the game guards. With the Blizzard style it is the game's
own minimize and maximize art when the client has it. Tooltips "Collapse
this window" and "Expand this window"; nothing is saved. Here: the main window and the Bags window (`UI/MainWindow.lua`, `UI/BagWindow.lua`). Folded, `UI:Dock` refuses, so the secure buttons (Sell, Disenchant, Log out and the rest) stay put away until it opens, and the Bags window says it shows no squares (`BagWindow:ShowsBags`), so the trash can leaves them.


The round button (the owner tapped Build it on the mockup, 2026-11-22, in
all five): the fold gem now folds a window into a round button, the
addon's `Media/Frame/Portrait.tga` ring with its `Emblem.tga` inside
(`FoldWindow.SIZE` 46), on the window's top right corner where the
fold gem is (`FoldWindow.OUT` 8 past it; the owner, 2026-11-22). Opened
from a dragged button, the window's top right corner meets it. The strip and `FoldWindow.HEIGHT` are gone.
Folded, the window stays shown but empty: every region and child hides
(kept hidden by the same hooks as before), it takes no clicks or wheel,
and its name leaves `UISpecialFrames` so Escape leaves it alone. A click
on the button opens it (`Unfold`), at the same size; dragged, the window
opens where the button is and hears its own `OnDragStop`, so it keeps that
spot. The button stays on screen, and a newer one steps down off an older
one it would cover (`FoldWindow.Unstack`, across all five through
`_G.BlackthornesFoldHub`). Saved account wide as `foldedWindows[key] =
true` and the button's spot as `windowSpots["fold:" .. key]` (screen
pixels, like `KeepSpot`; never rename either), through
`SharedWindow.ReadSave`/`WriteSave` (FILE_VERSION 16). Keys are the
addon's folder name, ":" and the `key` given (else the frame's name); the
one window's is `BlackthornesOneWindow` (shared). After a /reload a window
up at login folds again with its button where it was left (the first show
since login only); one not up comes back as a button `RESTORE_AFTER` (2)
seconds after login when an opener was given with `FoldWindow:Opener(key,
{ open })` at load time, else it opens full next time. Opened by a command
while that button waits, it opens full and the button goes. Closing a
folded window (a `Hide` call) opens it full next time. Panels that stay up
(HouseKit `CreatePanelGems`) pass `round = { frame, key, title, pill,
line, onToggle }` and fold the same way (`FoldWindow:Join`). Tooltip: the
window's name in gold (the plate's words or `title`), its own `line`,
"Click to open it again." and grey "Drag to move it."; `pill` is the small
number under it, `FoldWindow:Refresh(frame)` updates both. The one window
uses `MinimapBadge.tga` and "Opens to %s." (the addon picked last); only
the copy that draws it brings its button back. While it folds,
`state.folding` is true and `SharedWindow.Close` does nothing: hiding the
one window's area made each addon's page ask for a close, so the one
window shut and never came back from its button (2026-11-22). A window
closed anyway as it folds opens full instead. Tested in
`tools/test_foldwindow.lua` (the same in all five).

Folded, the window hears no mouse at all (a player, 2026-11-25: the
game's ping said "Can't ping this." over the whole empty one window).
`Deafen` turns off `EnableMouse`, `SetMouseClickEnabled`,
`SetMouseMotionEnabled` and the wheel, and sets `SetHitRectInsets` so no
part of the frame hears the mouse; `Hear` puts each back as it was when it
opens. SharedWindow went to FILE_VERSION 17 so a fixed copy draws the one
window. Tested in `tools/test_foldwindow.lua` (`Catches`).

Here, the Butler window (`Main`) and Settings, each with an opener, and
the Bags window (`Bags`).

## The Blizzard window style

The owner asked (2026-10-10) for a choice of the game's own look beside
Titanforged, in every addon; Butler has it from the start. "Window style"
in Settings (`windowStyle`, `titanforged` or `blizzard`, Titanforged by
default; read once at login, so a change waits for /reload, as Text size
does). `UI/BlizzardLook.lua` is the same file in all five (a fix to it
belongs in all five): picked, it lays the game's colours over
`Theme.colors` (grey metal, the game's gold, plain rows with a blue bar for
the one picked) and puts out the halos; `Titanforged:Dress` hands the
window to `BlizzardLook.Dress` (silver rim, a title tab where the plate
sits, a silver-ringed portrait and the game's `UIPanelCloseButton`, with the
same trim fields); and the widgets call `BlizzardLook.Button`, `.Checkbox`
and `.Thumb` to wear the game's own texture files. Its Settings row is a
drop-down like Text size. It
never touches a Blizzard frame. Each file is checked once
(`BlizzardLook.HasArt`); a client without one keeps that widget in the
house look, and `/bbutler probe` lists what is missing. New widgets should
look right in both styles.

## Reading the probe

The owner asked (2026-10-10) for check results without screenshots, in every
addon; Butler has it from the start. `ns.KeepCheck(name, fn)` in
`Core/Init.lua` runs a check that prints to chat, keeps every line it prints
(colours and links taken out, a secret value kept as "(secret)") and saves
them in the account save as `lastProbe = { check, at, version, lines }`,
replacing the last one; chat adds "Saved. /reload to write it."
It wraps `/bts probe` (Tradeskills, saved under `BlackthornesTSDB.global`),
`/beq probe` and `/beq arrow check` (Equipment), `/bpet probe` and `/bpet
arrow check` (Pets), `/farm arrow check` and `/farm gathering check`
(Farmer, which has no probe), `/bbutler probe` (Butler). None has a Settings button (the owner, 2026-10-23: checks and debug are typed only, so players never see them; `RegisterHiddenCommand` keeps them out of help, Tradeskills' short help leaves them out). Never rename `lastProbe`; a new check that players run for
a report goes through `ns.KeepCheck` too, and a fix to it belongs in all
five.

When the owner says "read the probe": he has run the check and typed
`/reload` (or logged out). Read the addon's account save, read only, from
`WTF\Account\<account>\SavedVariables\` (`Blackthornes_TS.lua`,
`Blackthornes_Farmer.lua`, `Blackthornes_Equipment.lua`,
`Blackthornes_Pets.lua` or `Blackthornes_Butler.lua`), read only. Read its
`lastProbe`: `check` says which one ran and `at` when; one older than his
message means the save was not written yet, so ask him to `/reload`. Use
only the probe lines; never commit the save or copy anything else out of
it.

## Discord

The addons share a Discord server, Blackthornes AddOns (public invite
https://discord.gg/f2geDecrw2, set up 2026-10-05). After a release uploads,
`release.yml` runs `tools/announce_discord.py`, which posts the version's
CHANGELOG section to the server's #announcements through a channel webhook
kept in the `DISCORD_WEBHOOK_URL` repository secret. The owner sets that secret
himself; never ask him to paste the webhook address anywhere. Without it the
step does nothing, and a failed post never undoes the upload. The tool is the
same in all the repos; a fix to it belongs in all of them.

Release notes go only to #announcements (the owner, 2026-10-30): the
release workflow no longer posts in #general. `tools/post_general.py` stays
in the repo unused, and the #general paragraph below is history.

The owner asked (2026-10-09) for one post in #general per release too,
and (2026-10-10) for it to be short: a few bullets in plain words, a
sixth-grade reading level, warm, in his voice (short, contractions, no
jargon, no file or setting names, never his name), saying what players will
notice. Each release PR writes the new version's section in `NEWS.md`
(`## X.Y.Z`, like CHANGELOG.md; it never ships) next to the CHANGELOG
section: the bullets, then one line of thanks. After the upload
`tools/post_general.py` scans it with `check_package.py`'s PRIVATE list and
posts it through the `DISCORD_GENERAL_WEBHOOK_URL` secret, which the owner
sets himself, under a line with the addon's name and version (so each
addon's bullets are their own group) and "(full list of changes in
#announcements)". It carries no CurseForge link and no card (link previews
are turned off). No section or no secret means no post.
A player's name never goes in a report (the owner, 2026-10-09): no
CHANGELOG, #announcements post, commit or PR text names a player, and
`check_release.py` refuses a CHANGELOG section that credits one
(`names_a_player` in `post_general.py`). The #general post is the one
exception: its last line thanks, by their Discord name, everyone who asked
for or reported the changes, each name once ("Thanks Ana and Bob for the
ideas and reports!"); leave it out when nobody asked.
The thanks line no longer goes out with the webhook post (the owner,
2026-10-13: thank each player with a real @mention, so they get a
notification): `post_general.py` leaves out the paragraph that starts
"Thanks" (`without_thanks`), and it is posted under the release post
with the mentions once the owner approves the wording. Discord IDs never go in a repo. NEWS.md keeps
the thanks line, by Discord name, as before; ask the owner for any name
that isn't known.
This tool is also the same in all the repos.
Changes to the release posting tools
(like this one) never go in a CHANGELOG, #announcements or #general
section (the owner, 2026-10-10): they are not changes to the addon.

## What's New

The owner asked (2026-10-12) for the Discord #general post to show in game,
the first time it loads after an update, in one window for every addon.
`UI/WhatsNew.lua` is the same file in all five (a fix to it belongs in all
five), and so are `tools/test_whatsnew.lua`, `tools/make_whatsnew.py` and
`tools/test_make_whatsnew.py`. There is no shared core addon: every copy
signs up in `_G.BlackthornesWhatsNew` as it loads, the first to reach
PLAYER_LOGIN starts the only timer (`WhatsNew.DELAY`, 5 s, never in a
fight), and that one check gathers what is new in all of them. The copy
with the highest `FILE_VERSION` draws the window (first in
`WhatsNew.ADDONS` on a tie); raise it when a change needs the newer copy.

The words are NEWS.md's: it never ships, so `tools/make_whatsnew.py` writes
its newest three sections, bullets only (the thanks line names players and
never ships), into `Core/WhatsNewText.lua` (`ns.WHATS_NEW`; never edit it by
hand). The window shows new features only (the owner,
2026-10-13): a section's
fixes and other changes go under a "Fixes and changes:" line, which go to
Discord but not the window, and every line is plain words with no hype,
no questions to the reader, no exclamation marks and no dashes as
punctuation (the tool notes one that trips `STYLE`). **Every release PR that writes a NEWS.md section runs
`python tools/make_whatsnew.py` too**; `check_release.py` refuses a tag
while the file is behind, and `tools/test_make_whatsnew.py` fails on every
push. The bullets stay in English, also on a German client.

Shown once a version: each addon keeps the newest version shown in its own
account save (`whatsNewSeen`); after an update the sections newer than that
(at most three) show, and an addon that never kept one shows its newest.
"After an update" (`whatsNewPopup`) and "What's New motion"
(`whatsNewMotion`) are on unless unticked, off in all when off in any;
`whatsNewScale` is the size grip's, where the addon has one. Never rename
them. The `whatsnew` command and a Settings button open it any time, with
each addon's newest. It rises in, its divider draws out, each addon's card
slides up with its icon popping and a light crossing it, and the Got it
button glows (one looping animation the game plays, only while it shows);
Motion off lands it all at once.


FILE_VERSION 8 (2026-12-04, the owner's less-clutter pass): no kicker, line
or divider at the top (built but hidden, so older calls still land); the
version is plain grey words after the name, no pill; no glow behind the
icon; the two check boxes are switches after "Show After Updates:" and
"Motion:" labels. The About page (`UI/About.lua`, same in all five):
headings in Title Case one size up, the Ctrl+C help on the Discord box's
hover, each sister's line on its name's hover.

## The About page and the note

The owner asked (2026-10-13) for a note on how the addons are made, once at
the top of What's New and kept on an About page in every addon's Settings.
`UI/About.lua` is the same file in all five (a fix to it belongs in all
five): `About.NOTE` is the owner's wording, a paragraph a key; change it
only when he asks, in all five, with each `Locale/deDE.lua`. `About:Note`
and `About:Info` build the page's two columns (the version, the Discord in
a box to copy, how to report a bug, a thank-you that names no player, a
What's New button and the other Blackthornes addons from
`SisterNote.ADDONS`); each addon's Settings places them on its "about"
page. `UI/WhatsNew.lua` (FILE_VERSION 3) puts the note at the top of the
next window that comes up by itself, alone when nothing is new, then sets
`aboutNoteSeen` in every sister's account save (never rename it); with the
window turned off it waits. Tested in `tools/test_whatsnew.lua`.

One-time cards (the owner, 2026-10-13): an addon can put cards in
`ns.WHATS_NEW_TIPS`, each `{ key, title, icon, paragraphs, hint, button,
run, due }`. The next window that comes up by itself shows each one after
the note, only when `due()` says so (in a pcall), with a button that calls
`run()` and closes the window. Looked at once either way: the key goes in
that addon's account save as `whatsNewTipsSeen[key]` (never rename it), so
a card never comes back; with the window turned off it waits.
`UI/WhatsNew.lua` is at FILE_VERSION 4 for it. Equipment's
`Logic/UpgradeQuest.lua` has the first, for the upgrade quest, due while
it is off.

## The sister note

The owner asked (2026-10-11) for the addons to say, once, which of the
others a player does not have. `Core/SisterNote.lua` is the same file in
all five (a fix to it belongs in all five), and so is
`tools/test_sisternote.lua`. Every copy signs up in `_G.BlackthornesSisterNote`
as it loads; the first to reach PLAYER_LOGIN starts the only timer
(`SisterNote.DELAY`, 8 s, no ticker), and that one check prints one line for
all of them: the sisters not installed (`C_AddOns.DoesAddOnExist`, else
`GetAddOnInfo`'s "MISSING"), each with what it adds. One installed but
turned off is never named. Once per account: what it named is kept in every
loaded addon's account save as `sisterNoteTold[folder] = true`, so only a
sister never named before (one released later) brings it back. "Sister
addons" in Settings (`sisterNote`, on unless unticked) and the `sisters`
command on each addon: off in any is off in all, and changing it writes all.
Never rename `sisterNote` or `sisterNoteTold`. A new addon goes in
`SisterNote.ADDONS` in all the copies. It names only our own addons.

## One look across the addons (the house kit)

The owner said build all of it (2026-10-29), from the unified look's
mockups (22 cards and 9 fixes, `reviews/unified-ui/` in the project
files). These files are the same in all five addons; a fix to one
belongs in all five:

- `UI/HouseKit.lua`: `Widgets.CreateViewTabs(parent, tabs, onSelect,
  opts)` (small tabs on top of a list, one a view: Tradeskills' My Crafts
  and Your Time, Farmer's This Session and Overall; each as wide as its
  words, never cut), `Widgets.CreateChip` (the filter chip),
  `Widgets.CreateEmpty` (the emblem faint, one short line, a gold button
  when there is a next step: "Clear Search", "Show All") and
  `Widgets.CreatePanelGems(header, { onFold, onClose })` (the gold fold
  gem and red close gem for panels that stay up while you play; folded,
  only the header shows; nothing saved).
- `UI/RowMenu.lua`: a right-click on any row opens its menu, what a click
  does first, then the rest. Shift-click and Alt-click still work; what
  the game guards (a craft, a cast, a sale) stays a button.
- `UI/Notice.lua`: one note slot under the top of the screen for every
  addon (`ns.Notice:Show(text, { icon, hold, key })`, signed up in
  `_G.BlackthornesNotice`), so two notes never land on each other.
- `UI/SharedChoices.lua`: Text Size, Window Style, Effects, Use TomTom,
  Guide Me and Arrow Size, changed in one addon, are written to every
  loaded addon (`_G.BlackthornesSharedChoices`); each keeps its own saved
  key and name, and nothing moves until the player changes one.

The rules that came with it:

- A list's footer is a count or a result on the left and the version on
  the right, nothing else. What a click does is the last line, dim, of
  the row's hover. Settings' footer reads "Changes save as you make them."
- Settings: the General page holds the look (Window Style, Text Size,
  Effects, Combine Addon Buttons), TRANSPARENT and ADDONS; Settings is
  the last tab, flush right.
- Rows are one line: a second line under a name moves to the hover.
- A sort picked by a column heading lasts the session; nothing is saved.
- Buttons are Title Case ("Show the Way", "Queue It", "Got It"), and
  "Show the Way" is our map marker and the arrow (TomTom when picked).
- Buttons out on the screen on their own wear the gold plaque
  (`UI/Plaque.lua`).

Butler's part (2026-10-29): Settings' General page holds WINDOWS (Window
Style, Text Size, Window Size, Effects, Combine Addon Buttons), ADDONS,
BUTLER and TOOLTIPS; Effects is `effectsLevel` (nil for Full, so nothing
moved; never rename it); the Gold page has an ARROW section; the Lists
page joined the Bank Alt page. The Bags window hangs Bags, Bank and
Everyone below it like every window's tabs, its chips are house chips, and
an empty list offers Clear Search.

## Small boxes line up

The owner said build it (2026-11-16, from a mockup). Buy More, Bags Full
(Swap When Full) and Keep Across Characters sign up in `UI/Boxes.lua`
(`Boxes.Add(frame, key)`): each can be dragged and keeps its spot
(`SharedWindow.KeepSpot`, `windowSpots["butler.buymany"]`,
`["butler.swapwhenfull"]`, `["butler.keepacross"]`; never rename), and one
placed by itself on top of another that is up moves beside it
(`Boxes.Settle`, right when there is room, else left). A dragged box is
never moved (`Boxes.Kept`). No new words. Tested in `tools/test_boxes.lua`.


## Settings rows that share one row

The owner said build it (2026-11-16, from a mockup; the new words were on
it). On the General page: "Bag Helpers:" holds the Free Space, Trash Can
and Swap When Full ticks; "What's New:" holds Open and the After Updates
and Motion ticks; "Show Tooltip Lines:" is one Off, Shift or Always box
(`SettingsUI.TooltipLinesControl`, `controls.tooltipLines`) with a tick for
Who Has It, Butler and Vendor Price, and Craft Details beside them. Ticks
flow under the label across the column and wrap (`SettingsUI.Flow`, which
grows the row and adds the ticks' words to the search); each tick's old
description is its hover (`SettingsUI.Hover`) and the row's description.
Every saved key is as it was (`freeSpace`, `trashCan`, `swapWhenFull`,
`whoHas`, `verdictTip`, `vendorPrice`, `tooltipShift[key]`), and nothing
is written until the player uses a control: lines whose choices differ
show as the most shown of them. The page no longer sets one line to Shift
and another to Always; the one box sets every ticked line. Off unticks all
and remembers them for the session. `SettingsUI.TooltipShiftControl` (a
box per line) is gone from Butler. Tested in `tools/test_settingsrows.lua`
and `tools/test_tooltipshift.lua`.

## Set Up Butler (first open)

The owner said build it (2026-11-26, from a mockup, "build 1-10", number
9). `UI/QuickSetup.lua` (`ns.QuickSetup`): a card shown once, the first
time Butler's window opens on an account (`UI:Show` asks
`QuickSetup:Offer` 0.3 s later, so it lands over the window; never in a
fight). Three columns: 1. BANK ALT and 2. DISENCHANTER, each a drop-down
of None and `Errands:Characters` (this realm and side, never the one
playing), and 3. WHERE BUTLER SHOWS UP, the Open Butler At ticks (Vendors,
Mailboxes, The Bank) and "Slim bar under the game's window" (the Butler
bar). It starts from what is saved, so Confirm with nothing touched
writes nothing new. Confirm writes `bankAlt` (`BankAlt:SetName`),
Tradeskills' disenchanter box (its `Butler:SetDisenchanter`, new
2026-11-26, in a pcall), `openAtVendor`, `openAtMailbox`, `openAtBank` and
`placeBar` (`PlaceBar:SetOn`); every name is asked `Errands:IsMe` first.
Later and the close gem write nothing. Without a Tradeskills that has
`SetDisenchanter`, the disenchanter column says "Blackthornes Tradeskills
isn't loaded." and has nothing to pick.

It never shows to a player who set any choice before
(`QuickSetup:AnySet`: a bank alt, a kind sent to its own character
(`bankAltKindTo`), any Open Butler At place unticked, the Butler bar on,
or a name typed in Tradeskills' disenchanter box; "Pick One for Me:"
alone doesn't count). `quickSetupShown` (account wide, never rename it,
not in DEFAULTS so nil means not yet) is set the moment it shows, so a
reload never brings it back. `tools/testenv.lua` sets it for every suite;
`tools/test_quicksetup.lua` clears it.

## The Keep page and Open Butler At

The owner said build it (2026-11-16, from a mockup). Settings has a KEEP
page (key `keep`) after ERRANDS: YOUR LISTS and UPGRADES FOR YOUR
CHARACTERS on the left, KEEP ON EACH CHARACTER and KEEP ACROSS CHARACTERS
on the right, moved as they were from ERRANDS (key `selling`, unchanged).
ERRANDS starts with OPEN BUTLER: "Open Butler At:" with a tick for Vendors,
Mailboxes and The Bank (`openAtVendor`, `openAtMailbox`, `openAtBank`, as
saved before; `/bbutler vendor` and the like are as they were). MAILBOX and
DISENCHANTING moved to the right column, and JUNK and CRAFTING share the
heading JUNK AND CRAFTING. MAIL AND BANK kept its heading (the mockup left
it out; it still has five rows). The KEEP page's hover line ("What each
character keeps, and upgrades for your other characters") was not on the
mockup. Tested in `tools/test_settingsrows.lua`.

# Standing rules in full

Moved word for word from CLAUDE.md (2026-11-16), which keeps a short form of each.

## One key per character

The owner asked (2026-10-11) that a character can never be mistaken for
another again. Old records had sent errands to the character playing:
Butler filled a mail to itself and told a player to mail Medium Leather to,
and log out for, the character they were on (an old "Name-Realm" record of
Tradeskills' beside the GUID one), and a reload wiped alts' saved gear in
Equipment. The rule, in every addon:

- **A character is its GUID** (`UnitGUID("player")`) in saved data and in
  every call between the addons. Never a first name, "Name-Realm" or a
  short name: Forever lets characters share a first name. Names are for
  showing and for a mail's To line only, always first and last.
- **A GUID the client won't read (a dungeon) means "not sure who's
  playing":** write nothing under another key, and offer nothing for an
  alt. Tradeskills remembers each character's GUID in its own file
  (`BlackthornesTSCharDB.guid`) for that case.
- **Old records stay readable and count as the same character; nothing is
  deleted.** Tradeskills folds an old "Name-Realm" record into the GUID one
  at login, once (`Config:AdoptLegacyCharacter`): it is kept whole in
  `formerCharacters[old key]` with `retiredInto` (never rename either), what
  the GUID record lacks is filled from it when it carries that GUID, and
  the queue's references to the old key follow. Farmer reads a goal tagged
  "Name-Realm" as the character's and tags it with the GUID once the
  character gathers toward it or changes it.
- **One test per addon answers "the same character?" and "the one
  playing?"; never compare keys or names by hand.** Tradeskills:
  `Characters:Same`, `:IsPlaying` and `:Canonical` (`Core/Characters.lua`),
  and `playing` on each `Butler:Holdings()` entry. Butler:
  `Errands:IsMe(name)` (full name, first name alone, any old record's name,
  any case, with or without a realm). Farmer: `Goals:IsOwner`. Equipment:
  `Alts.PlayerGUID()`.
- **Every errand that targets a character asks that test right before it
  acts and refuses the character playing:** a mail, a gold top-up, a Log
  out, an alt's upgrade, a learned habit, the disenchanter.
- Tested in Tradeskills' `tools/test_onecharacter.lua`, Butler's
  `tools/test_notme.lua`, Farmer's `tools/test_goals.lua` and Equipment's
  `tools/test_alts.lua`. This rule is in every addon's notes; keep them the
  same.

## Mute All Sounds

A player asked, the owner said build it (2026-11-12), in all five addons:
one box quiets every sound every Blackthornes addon plays. "Mute All
Sounds:" on the General page under Effects and `/bbutler mute [on|off]`; off unless ticked. It lives on
the shared choices board (`UI/SharedChoices.lua`, the same file in all
five): `SharedChoices:SetMute(on)` sets it and tells the others,
`ns.Muted()` answers every play call, and each addon keeps it in its own
account save as `muteSounds` and `muteSoundsAt` (never rename them). Each
joins with a reader of those two (`Join(name, write, readMute)`), read at
the first sound after its save loads, the newest winning, so an addon that
was off when the box was ticked still goes quiet. Every `PlaySound` and
`PlaySoundFile` asks `ns.Muted()` first, fallbacks too; a new sound must
as well. Warnings still show on screen and in chat. Tested in
`tools/test_housekit.lua`.

## Writing for players

Every word a player reads (labels, buttons, tooltips, Settings rows and
their descriptions, empty lists, chat lines, slash command help) reads the
way a friend who plays would say it: plain, warm and human. Write it at a sixth grade reading level. Short
sentences in everyday words, contractions welcome. Say what the player
sees or does, not how the addon works inside. No hype or sales words
("seamlessly", "effortlessly", "now you can", "powerful"), no filler, no
em-dashes, and no questions to the reader. The German in
`Locale/deDE.lua` changes with the English, in the same informal "du"
voice. Farmer's play cheers keep their "!" (drop-quality cheers, goal
marks, streaks, "Up to #N!", "Goal done: X!"), and `About.NOTE` is the
owner's own wording. This rule is in every addon's notes; keep them the
same.

## The owner's standing rules (all the addons)

- **Every list is dark glass** (the owner, 2026-10-12, after Farmer's Kills & Loot
  panel was given the look of Tradeskills' queue). Rows or lines take
  `glass` and `glassAlt` in turn, by place, with a 1 px `border` line
  (alpha 0.6) under each; under the mouse `glassHover` and a gold edge,
  only on that row; the row picked or open is `glassActive` with a bright
  gold edge down its left. Never the older `row`/`rowAlt` bands for a
  list, a panel's lines or cards. A gradient fades through
  `Theme.LightGradient` or is hidden, never with SetAlpha alone (it stayed
  lit on Forever). This rule is in every addon's notes; keep them the same.
- **Check that it's clear to post.** Anything that goes public (a
  release, a CurseForge page, a post) is checked for private or unexpected
  content first, and nothing is published or uploaded without the owner's
  go-ahead. Merging a release PR tags and
  uploads it, so it waits for his word.
- **Keep his data safe.** Never commit saved variables, tokens or anything
  from his machine; the upload keys are repository secrets he sets himself,
  so never ask him to paste one anywhere.
- **Changelogs come from git history.** Work out what changed since the last
  tag from the merged PRs and commits (`git log vX.Y.Z..origin/main --merges`);
  never ask the owner what went in. Claude drafts the CHANGELOG section in a PR;
  On the owner's word the PR merges, and GitHub tags and uploads it.
- **A checkout shows the real version number** (the owner,
  2026-10-12). `ns.RELEASED_VERSION` in `Core/Init.lua` is the newest
  `## X.Y.Z` in CHANGELOG.md, shown when the packager has not filled in the
  TOC's `@project-version@` (he plays from a clone). The release PR that
  writes the CHANGELOG section changes it too; `tools/check_release.py`
  refuses a tag it does not match, and `tools/test_check_release.py` fails
  while the two disagree. This rule is in every addon's notes.
- **Every reply that ships code says the PR is ready and whether the game
  needs `/reload` or a full restart** (a full restart when a file is added,
  removed or renamed, or the TOC changes). Merging, pulling and tagging go
  through the project's own steps, never by hand on github.com or in
  GitHub Desktop.
- **CurseForge descriptions are features only.** Leave out privacy notes and
  any explanation of public emotes or their switches. Those belong in the
  README and CHANGELOG.
- **Keep his data safe, in the repo too.** `tools/check_private_files.py`
  (run by `.github/workflows/tests.yml`, tested by
  `tools/test_check_private_files.py`) fails any push or pull request that
  adds saved variables, a WTF folder, `keys.txt` or a `.env` file. It is
  the same in every repo (the owner asked 2026-10-10); a fix to it belongs
  in all of them.
- **Never shorten a character's last name** (the owner, 2026-10-11). Forever names are first and
  last together, so every place a character is named (menus, buttons,
  chat lines, lists, the mail's To line) shows the whole name, made to fit
  by growing or wrapping, never "Bob B." or the first name alone.
  Tradeskills' `Recipes:GetShortCharacterName` returns the full name.
- **Forever is not retail for classes either.** The owner: Forever is its own game. Hunters have classic-style talent trees, held on Forever in
  one trait tree per class (see Equipment's findings). Never assume a retail
  or classic pet API exists (happiness, loyalty, the stable, demon summons):
  check with `/bpet probe` and record what it finds in
  `docs/FOREVER_API_FINDINGS.md`.
- **Smooth play comes first, but never at the cost of looks** (the owner,
  2026-10-09, after a hitch while crafting). Nothing on a timer or
  OnUpdate rebuilds or re-places a whole list, map or set of markers when
  only one thing moved: keep what is drawn, and redo only rows or pins
  whose inputs changed (a per-row key, a version number). Bag, loot,
  cast, skill and profession-list events arrive in bursts, several per
  craft or loot: coalesce them, read only what they changed, and skip
  work for windows that are hidden. Work over hundreds of items (recipes,
  sources, saved spots) is spread over frames (a worker with a small
  per-frame budget) rather than done in one frame, and shown when done.
  Clicks and typing still answer at once. The two causes found: Farmer's
  minimap markers gathered, sorted and re-placed every saved spot once a
  second because the clock second was in their redraw key (now only the
  fade moves, `MapMarkers:FadeMinimap`); and on every craft Tradeskills
  re-read every recipe in the profession window and repriced the whole
  craft pane in one frame (now `Recipes:NothingNewMidCraft` skips the
  re-read mid-run and `CraftPanel:RefreshInSlices` spreads the pane over
  frames). Visuals and usability are never traded away for speed. This
  rule is in every addon's notes; keep them the same.
- **The client is WoW: Forever, a retail engine** (`## Interface: 16001`,
  modern Lua), not 1.12. Instances hand addons secret values that raise when
  compared, concatenated or formatted, so read client values inside a pcall.
  Registering an event the client does not know raises too, which is why
  `ns.RegisterEvent` wraps it.

## No title plate across a window's top

The owner (2026-12-02, on the Zone Board): the diamond title plate was not needed; the Kills & Loot panel looks better without one, and the same for every window
with that bar. He picked "Take it off everywhere". `Titanforged:Dress`
(`UI/Titanforged.lua`) no longer draws the pointed plate: `title` is now
plain gold words in the top left corner, as Kills & Loot names itself,
kept as `trim.plate` (`.label`, `:SetTitle`) so callers and the folded bar
read it as before. With the portrait, or `unnamed = true` for a window
whose own contents fill the top, the name is kept unseen for the folded
bar only. `tools/test_titanforged.lua` refuses the plate art coming back.
This rule is in every addon's notes; keep them the same.

## Window spots

A player asked, the owner said build it (2026-11-12), in all five
addons: windows remember where they were dragged. `UI/SharedWindow.lua`
(FILE_VERSION 8; `UI/WhatsNew.lua` FILE_VERSION 7) keeps the one
window's spot beside each game window it docks to, once the player drags
it there (`SharedWindow.Dropped`, account wide in every save as
`oneWindowDockSpots[place]`), and small windows signed up with
`SharedWindow.KeepSpot(frame, key)` keep their top left in
`windowSpots[key] = { x, y }`, kept on screen when placed again. Never
rename either. Tradeskills' sell list drawer can be dragged too
(`PostPanel:MakeDraggable`, `SaveSpot`, `ns.db.postPanelSpot`). "Window
Spots:" Set Default on the General page (Tradeskills: its look page) and
`windows reset` on each addon's command run `SharedWindow.ResetAllSpots`,
which clears both keys and calls each addon's own reset
(`SharedWindow.AddSpotReset(name, fn)`); sizes, settings and data stay.
Chat says "Every window is back in its first spot." Tested in
`tools/test_sharedwindow.lua` and each addon's settings test
(Tradeskills: `tools/test_resetwindows.lua`).

## Shelves, dock places and the All Addons page (2026-11-16)

The owner said "build them all" for the UI cleanup ideas (2026-11-16). What
landed in `UI/SharedWindow.lua` (FILE_VERSION 8, the same file in all five;
`UI/WhatsNew.lua` stays FILE_VERSION 7):

- **More dock places.** `PLACES` adds `bank`, `stable`, `character` (the
  character sheet, hooked once by `SharedWindow.HookPlaces`) and
  `profession`. The newest place open wins; closing it falls back to the
  one still open. Never Hide/Show a game frame: they are only read.
- **The free side.** `SharedWindow.PickSide` measures room right and left
  of the game's window (bags count) and picks the side that fits; if
  neither does, the one window shrinks to the gap, never below its
  smallest size. A spot dragged by hand (`oneWindowDockSpots`) still wins.
- **Shelves.** One board for floating pieces, `_G.BlackthornesShelves`,
  so no two start on the same spot. `top` runs down the screen's top
  middle (gold bar, arrows, XP bar, shards, sell marked, mail tally, gold
  goal, upgrade banner, notes last); `right` runs down the right side, left
  of the quest list (auctions, Guide Me, Upgrade Tracker, upgrade quest).
  Order is `SHELF_ORDER` by kind; an unknown kind gets 80. Call
  `SharedWindow.ShelfPlace(frame, shelf, piece)` only when the piece has
  no saved spot: a dragged piece keeps its spot and leaves the shelf.
  Re-laid after a fight, never on a timer.
  Pieces: Farmer arrow, recap, rank-up; Equipment quest arrow, banner,
  Upgrade Done, Upgrade Tracker, quest panel; Pets arrow, Pet XP bar,
  Shard Tracker; Tradeskills gold bar, auctions, mail tally, arrow;
  Butler arrow; the shared Guide Me card and `UI/Notice.lua`.
- **The gear on the rail** opens the All Addons settings page of the
  addon showing (each joins with `allAddons = function() ... end`).
- **All Addons page.** The rows every General page repeated moved to one
  page, `all`, first in the switch: Window Style, Text Size, Effects, Mute
  All Sounds, Combine Addon Buttons, One Window, Window Spots, Sister
  Addons, and What's New with one "After Updates:" drop-down (Show With
  Motion, Show, Off; `SettingsPages.AfterUpdatesControl`) in place of its
  two boxes. Same saved keys, nothing renamed, no saved choice changed.
  Window Size stays on General: it is per addon. The page hides from the
  switch while One Window is on (the gear reaches it). Farmer's page is
  left to the Farmer settings work.
- **SettingsPages** (Farmer, Equipment, Pets, Butler): the page switch
  wraps to a second line, and `opts.barCap` caps `BarWidth` (Farmer
  passes 724). `Page:SetHidden(key, hidden)` hides a page from the switch.
- **Tradeskills only:** at the profession window the craft pane is the
  one window's Crafting tab (`UI.DOCK_TABS`, `TSTabs:AtDock`,
  `CraftPanel:IntoOne/OutOfOne/BackBeside`), with Queue, Profit, Prices
  and Settings beside it. At the mailbox the mail list is its Mail tab
  while it has something on it (`QueueMailPanel:HasWork`). Off One
  Window, or in a fight, both hang beside the game's window as before.
- The new words (All Addons, ALL BLACKTHORNES ADDONS, WHAT'S NEW, After
  Updates:, Show With Motion, Show, Off, Crafting, Mail) wait for the
  owner's yes; change them in all six languages if he picks others.
- Tested in `tools/test_sharedwindow.lua` (sections 13 to 16),
  `tools/test_settingsscroll.lua`, each addon's settings test and
  Tradeskills' `tools/test_onewindow.lua` (section 7).

## The Butler bar

The owner said build it (2026-11-16, from a mockup, "build them all").
`UI/PlaceBar.lua` (`ns.PlaceBar`): with "Butler Bar:" ticked (Errands page,
OPEN BUTLER; `/bbutler bar [on|off]`; saved as `placeBar`, never rename it;
off unless ticked) a slim bar hangs under the game's vendor, mailbox or
bank window where and when "Open Butler At:" would have opened the big
window, so nothing is covered. `UI:AtVendor` and `UI:AtPlace` ask
`PlaceBar:Arrived(place)` just before `Show("bags")`; it answers false (the
window opens as before) when the bar is off or the client has no such
window (`PlaceBar.GAMES`). `UI:LeftVendor` and `UI:LeftPlace` call
`PlaceBar:Left`.

- Vendor: "N to sell" with the worth, and Logic/Selling.lua's own secure
  Sell button, sat on the bar by `PlaceBar:PlaceSell` out of combat
  (`Selling:Update` asks `PlaceBar:Shows("vendor")`) and handed back to
  UIParent at PLAYER_REGEN_DISABLED (`LetGo`). Left of Sell (left of
  Open when nothing is under Sell), a gold "Buy %d" when this vendor sells
  what the craft queue needs (2026-11-21, the owner tapped "Build A and
  B"): `PlaceBar:WordBuy` reads `Jobs:VendorOffer` afresh on each redraw
  (the window is shut, so nothing else reads it), says Buying... while
  Tradeskills' run goes, carries `Jobs.BuyTooltip`, is as wide as its
  longest words, and its click is `Jobs:BuyAtVendor`. `PlaceBar:PlaceBuy`
  (from `Fit`) lines it up once Sell is placed. Bar buttons show their
  `tooltipText` under the mouse (`Tip`). Mailbox: Fill Mail for the
  next character. Bank: Move to bank and Take from bank. The buttons call
  the same Errands functions the window's do.
- Open on the bar brings the window up for that visit (`openedByVendor` or
  `openedFor`, so it goes with the place). The bar hides while the window
  is up and comes back when the player closes it there (the window's
  OnHide and `UI:Show` call `PlaceBar:Changed`).
- The game's frames are never hidden, moved or changed: our own frame on
  UIParent, anchored `PlaceBar.BELOW` (32 px, room for the game's tabs)
  under theirs, as wide as theirs or as its words need.
- Redrawn only from `Verdicts:Redraw`, `Errands:Update` and the events
  above, never on a timer. `Bags:Wanted` counts the bar as a looker.
- Tested in `tools/test_placebar.lua`. The 32 px drop
  and the frame names are from the client's usual ones.

## Marks on the game's bags

The owner said build it (2026-11-16, from a mockup, "build them all").
`UI/BagMarks.lua` (`ns.BagMarks`): with "Marks on Bags" ticked (beside
"Bag Helpers:" on the General page; saved as `bagMarks`, never rename it;
off unless ticked) the game's own bag squares wear the marks Butler Bags
draws (`BagWindow.ShowMark`, `BagWindow.MARK_ORDER`, from
`BagView:Marks`). The squares are found as the trash can finds them
(`Trash:ShownFrames`, `Trash:Buttons`).

- Nothing of the game's is hidden, moved or changed: each mark is our own
  texture on our own small frame laid over the square
  (`BagMarks:Overlay`), made out of combat only (PLAYER_REGEN_ENABLED
  catches up).
- A square is repainted only when its mark changed (`BagMarks.kinds`).
  `Verdicts:Redraw` and hooks on the bag windows (`UpdateItems`, OnShow,
  OnHide) call `BagMarks:Changed`, coalesced over `SETTLE`. Nothing runs
  while no bag window is open, or while Butler Bags stands in for the
  game's (`BagWindow:Covering`). `Bags:Wanted` counts open, marked bags
  as a looker (`BagMarks.looking`).
- Tested in `tools/test_bagmarks.lua`.
- The lock (2026-12-04, from a Discord ask; the owner picked "only items
  you marked Keep"): `keep` is last in `MARK_ORDER`, set by
  `BagView:Marks` when `Verdicts:Choice` is "keep" or
  `KeepHere:Effective` has a count. Never for items Butler keeps on its
  own (quest items, gear sets, no vendor value): that is most of a bag.
  Drawn with Butler's own padlock in gold, the shape the Bank window's shut
  slots wear in grey. Tested in `tools/test_keepmark.lua`.
- Only the game's bag frames and Butler Bags get marks. Other bag addons
  get none.
- A bag addon that draws its own squares and offers a public corner hook
  (the owner said build it, 2026-12-17, from a Discord ask) gets the same
  marks through that hook: `BagMarks:SignCorner` signs up once
  (`CORNER_HOST` is its global, `CORNER_ID` ours, label "Butler Marks",
  top right by default; the player can move or drop it in that addon's
  corner settings). `CornerUpdate` shows a mark only while Marks on Bags
  is on and only for a square whose spot (`itemLocation`) holds the very
  item in `Bags.slots`, so the bank and other characters' bags get none.
  Stale bags are read first, then `RefreshCorners` asks that addon to
  redraw (coalesced to once a frame). Only that addon's public calls are
  used, inside a pcall; its name is in code once (`CORNER_HOST`) and
  never in player words. Tested in `tools/test_bagcorner.lua`.

## Checking a change

The owner said yes (2026-11-16) to five ideas from the Claude Code team's
writeup on verification, in all five addons, after fixes kept passing the
tests and then needing a fix in game (the one window snapping back mid-drag,
TSM Sold a Day). The same in every addon; keep them the same.

- **The verify recipe** (`.claude/skills/verify/SKILL.md`), followed before
  every PR. A bug fix starts with a test that fails the way the game failed,
  then passes with the fix. The steps are acted out in the fake game
  (`tools/testenv.lua`, or Tradeskills' module stubs), and when the fake game
  allowed something Forever does not, it is fixed in the same PR.
- **The change checklist** (`Docs/change-checklist.md`,
  `tools/checklist_for_change.py`). Past misses, each with a trigger read
  from the diff (`Files:` a path pattern, `Lines:` a pattern on changed
  lines), a `Check:` and a `Why:`. The tool prints only the items a change
  touches. A miss a diff could have shown gets an item in its fix's PR; an
  item goes when the code it guards does. `tools/test_checklist_for_change.py`
  checks every item is whole.
- **How it was checked.** Every PR body ends with `Checked: tests | fake
  game | in game | none yet` (each that is true) and `Not checked:` (what
  only the real game shows). "in game" only after the owner saw it.
- **House rules** (`tools/check_house_rules.py`, tested by
  `tools/test_check_house_rules.py`). Looks at lines a change adds, against
  origin/main: em-dashes, hype words and questions in `L["..."]` and
  `L.Format("...")`, and the old `row`/`rowAlt` list bands. A line kept on
  purpose ends with `-- house-ok`. `--all` reports the whole addon (older
  lines still use the old bands in a few places) and never fails. CI runs it
  on each change as warn only.
- **Stray colors** (the owner said yes, 2026-12-02, from the design review):
  the same check flags color numbers written outside `UI/Theme.lua` in
  added lines: `SetColorTexture`, `SetTextColor`, `SetVertexColor`,
  `SetBackdropColor`, `SetBackdropBorderColor`, `SetStatusBarColor`,
  `SetShadowColor` or `CreateColor` given three plain numbers, and a
  `|cffRRGGBB` or `"#RRGGBB"` in a string. Take the color from a Theme key,
  or add a key to Theme.lua. Colors the game sets pass (`STOCK_COLORS`:
  white, black, item quality colors, gold, silver and copper coin colors,
  the game's yellow `1, 0.82, 0`). Older lines are left as they are; `--all`
  lists them.
- **Always-true tests** (property tests): `tools/test_properties_window.lua`
  (the same in all five: a window's spot comes back at any UI scale, the
  size setting stays in range), `tools/test_properties_serialize.lua`
  (Farmer and Tradeskills: shared data comes back the same, broken text
  never raises), and `tools/test_properties.lua` (Tradeskills: Characters:Same;
  Butler: Errands:IsMe). Fixed seeds, so a failure repeats. The window test
  found that `SharedWindow.Clamp` let not-a-number through (2026-11-17); the
  owner said fix it, and a bad size in a save now reads as 100
  (`UI/SharedWindow.lua` FILE_VERSION 12, in all five).
- **Three tries, then ask.** A check still failing after three rounds stops
  the work. Never skip, loosen or rerun a test to get green.

## Recipes on the wishlist (2026-11-17)

The owner said build it, from a mockup with the words he approved, in
Tradeskills and here. Tradeskills keeps each character's recipe wishlist
("Recipe Wishlist:", off unless ticked there) and reads the open vendor or
trainer. `Logic/Wishlist.lua` asks
`_G.BlackthornesTS.Butler:WishlistHere()` on each `UI:Refresh` while a
vendor (`Selling.merchantOpen`) or trainer (`ClassTraining.trainerOpen`) is
open, checks each field, and `Jobs:Lines` puts one row a recipe before the
Buy from a vendor row: "Buy a recipe on your wishlist" with Buy, or "Learn
a recipe on your wishlist" with Learn, naming the recipe and its price, or
"Learn at 145" when the skill is short (a trainer's then has no button).
Buy and Learn call `BuyMerchantItem(index, 1)` and `BuyTrainerService(index)`
themselves, one a click, after checking that place still holds the recipe;
never in combat. Butler never changes the wishlist. `Wishlist.key` is in the
window's redraw key; the window looks again `Wishlist.LOOK_AGAIN` after a
vendor or trainer event, since Tradeskills reads the vendor a moment after
it opens. While this module is loaded (`_G.BlackthornesButler.Wishlist`),
Tradeskills hides its own card under the window. Without Tradeskills,
nothing shows. Tested in `tools/test_wishlist.lua`.

## The swap gem (One Window toggle, 2026-11-19)

The owner asked for a toggle on each window to swap between the one window
and each addon's own windows, and said build it from the mockup
(2026-11-19). A gold gem sits left of the fold gem on every real
Blackthornes window, so the gems run swap, fold, close. On the one window it
shows two panes and splits ("Split Into Own Windows"); on an own window it
shows one pane with a rail line and joins ("Join Into One Window"). Floating
arrows, bars, trackers, the Zone Board and similar pieces get none.

- `UI/SharedWindow.lua` (FILE_VERSION 17 since the fold stopped catching the mouse, the same in all five):
  `SharedWindow.AddSwap(frame, key)` puts the gem on a dressed window's
  trim (so it hides with the trim inside the one window); `key` nil is the
  one window. `SharedWindow.Swap(key, join)` is its click. Split: the
  addon showing is asked its tab, `SetOn(false)` closes the one window,
  then the addon opens on its own on that tab. Join: every addon closes its
  own windows, `SetOn(true)`, then the clicked addon opens in the one
  window on the same tab. In a fight nothing moves; it runs at
  PLAYER_REGEN_ENABLED (`hub.swapAfterFight`).
- Same `oneWindow` / `oneWindowAt` keys, no new setting or key. The "One
  Window:" box reads `On()` as Settings refreshes, so it follows.
- Each host gives three optional calls beside `enter` and `leave`:
  `tab()`, `show(tab)` (opens in the one window or its own as the choice
  now stands, through its Route) and `hide()`. Without them a split falls
  back to `open` and a join to `SharedWindow.Open(key)`, so an older
  copy still works.
- Here: the Butler window and Settings (`ButlerTabs` in `UI/ButlerTabs.lua`) carry the join gem.
- Words: the six tooltip strings in every locale (deDE from the mockup).
- Tested in `tools/test_swapgem.lua` (the same in all five) and
  `tools/test_swapwindows.lua` (this addon's windows in the fake game).
  Not yet seen in game.

## An empty realm name (Forever 1.60.1)

Forever 1.60.1 (a hotfix, announced 2026-11-20) makes GetRealmName, GetRealmID and the C_BattleNet realm fields hand back "" or 0, and scrambles the realm, server and spawn parts of Creature, Vehicle, Pet and GameObject GUIDs (player GUIDs are not named). Every reader of a mob, vendor or trainer ID from a GUID takes any text in parts 2 to 5 (`[^%-]+`), never `%d+`; a new one must too. The class training note is rewritten at each login, so a blank realm would have wiped the saved one: `CT.Player()` falls back on this character's saved note. `Logic/ClassTraining.lua` is the same in Equipment. The other "this realm and side" lists read Tradeskills' records, which keep their realm. Tested in `tools/test_classtraining.lua`.

## The tooltip block (shared item tooltip lines)

The owner said build it (2026-11-21, from the UI pass mockup), in Farmer, Tradeskills, Equipment and Butler. Every Blackthornes line on an item tooltip goes on in one block: a blank row with a thin gold line of our own on it (a texture, hidden when the tooltip clears), then each line as a yellow name ending ":" on the left and a white answer on the right, no blank rows between addons, "Hold Shift for more." last and once. `UI/TooltipBlock.lua` is the same file in the four (FILE_VERSION 2; a fix belongs in all four). `_G.BlackthornesTooltipBlock` holds the parts and the one hook (the item post call, else OnTooltipSetItem on GameTooltip, ItemRefTooltip and the shopping tooltips); the newest copy's writer wins. Each addon works out its own lines and hands them over with `TooltipBlock:Provide(part, section, order, fn)`, `fn(tooltip, data)` returning lines and whether one was held for Shift; it no longer writes item lines itself.

Order: price (Tradeskills `Tradeskills:price` 1, Butler vendor prices `Butler:price` 2), source (Farmer `Farmer:source` 1 "Farm At:", Equipment `Equipment:source` 2 "Drops From:"), advice (Equipment `Equipment:advice` 1 "For <spec>:", "For <alt>:", "Best Enchant:", "Weapon Master:", the suffix name or "Random Roll:", "Crafting:"; Butler `Butler:advice` 2 "Butler Says:"), holders (Butler `Butler:holders` 1 "You Have:", "Your Characters:"). Tradeskills maps its line names to the block's at write time (`ItemTooltip.BLOCK_LABELS`), so other windows keep "Demand" and the like; the stack count is read from the tooltip owner's bag slot. Pets' taming lines, Farmer's kill lines and Tradeskills' enchant spell lines are not item tooltips and are left alone. Tested in each addon's `tools/test_tooltipblock.lua`.

Shift lines open at the bottom (the owner said build it, 2026-11-26, Tradeskills idea 8, a player asked). A line that shows only because Shift is held carries `shift = true`; the board writes every other line first, then a second blank row with its own thin gold line (`shared.shiftRules`, hidden on clear and at each write), then the Shift lines, each group in the block's order. Holding Shift adds to the bottom and nothing above moves. Each line keeps its Off, Shift or Always choice; a line on Always never gets `shift`. Detail lines that show only while Shift is held whatever the choice (Tradeskills' crate extras, Average Paid, Used In recipes) are always `shift`. The hook on OnTooltipCleared calls the newest copy's `Forget` (`shared.handlers.Forget`). No setting of its own: the hint shows only while a line is on Shift, so setting every line to Off or Always on the Tooltips page takes it away.
### Plain prose everywhere (the owner, 2026-11-21)

The owner shared these six rules for writing and asked that they be kept
from now on, in every addon's notes. They cover every piece of prose:
player words, notes, commits, PR text, release notes, Discord drafts and
replies to him.

1. Say plainly what you mean, without stock metaphors, similes or other
   figures of speech.
2. Use a short word wherever a short one will do.
3. Cut every word you can, but keep the context the reader needs.
4. Use the active voice wherever you can: say who did what.
5. Use an everyday English word, or the reader's own term, instead of a
   foreign phrase, a scientific word, jargon, or a word or abbreviation
   you made up during the work.
6. These are defaults, not hard limits. Break any of them sooner than say
   anything outright barbarous.

Review every prose output against these rules before delivering. They sit
beside "Writing for players" (sixth grade, warm, no em-dashes), which still
holds for every word a player reads.


## The window key (2026-11-21)

The owner said build it (UI pass, keys and Options line): every addon has
one entry on the game's Key Bindings page, "Open or close the window", under
its own header. It is the first binding in `Bindings.xml`
(`<ADDON>_TOGGLE`, the header moved onto it) and runs `UI:Toggle()`, the
same call as the slash command on its own, so with the one window on it
opens or closes this addon's tab. No key is set for the player. The words
are Tradeskills' (`BLACKTHORNESTS_TOGGLE`), the same in six languages.
Tested in `tools/test_windowkey.lua`.
## Warm glass (2026-11-21)

The owner said build it from the UI pass mockup (ui-pass-1-warm-glass): the
house palette moved from blue-black to warm brown-black in every addon's
`UI/Theme.lua`, the same values in all five. `panel` #1A1611, `glass`
#17130E, `glassAlt` and `well` #0F0C08, `glassHover` #201A12, `border`
#4A3C24 (row lines at 0.6), `borderLit` #6B5A3A, `window`, `header` and
the old `row` keys warmed to match; `glassActive` #241F14 is unchanged.
Plain text (`text`) is white, `muted` #9B927C and `dim` #7A715E, and
`ns.COLORS.muted` and `text` follow. A new key, `heading` (#FFD100, the
game's yellow), colours column headings; the heading that sorts the list
is `text` (white) with its arrow. Gold rim, buttons and gems are untouched,
and so are the Blizzard window style (`UI/BlizzardLook.lua`) and the shared
files' fallback palettes. New lists use these keys, never numbers.
## Item rows answer the game's clicks

The owner said build it (2026-11-21, from the UI pass mockup 5): every item
row answers the clicks the game's bags do. `Widgets.ItemClick(itemID, link)`
in `UI/Widgets.lua` (the same helper in all five addons): Shift-click
(`IsModifiedClick("CHATLINK")`) puts the link in the chat box only while one
is open (`Widgets.ChatBoxOpen`); Ctrl-click (`DRESSUP`) tries gear on. The
game's `HandleModifiedItemClick` does the work where it is there, else
`ChatEdit_InsertLink` / `DressUpItemLink`, all in pcall. `CreateRowList`
takes `itemOf(data) -> itemID, link`, checked on a left click before
`onClick`. Here: the Butler window's item rows, All characters' rows, quest
buys, ammo and wishlist rows (`UI.ItemOfRow`), and the Bags window's Bank
and Everyone squares. Your bags squares are the game's own item buttons and
already answer these. Tested in `tools/test_itemclicks.lua`.

## Mail without Tradeskills (2026-11-22)

A player asked why mailing the bank alt needed Tradeskills; the owner said
build it. `Logic/MailFill.lua` gives Butler its own copy of the two pieces
it borrowed:

- Your characters: at login each character is written down account wide
  in `myCharacters[guid] = { name, realm, faction }` (never rename it), the
  whole name, first and last, and nothing else. A GUID or last name the
  client won't read writes nothing (the last name is read the way
  Tradeskills' `Config:ReadSurname` reads it); a blank realm keeps the one
  written before. `Errands` reads it through `Names()` only when
  Tradeskills' Holdings is missing: the name picker, `Errands:Characters`,
  `NameOf` and `IsMe`. `Errands:Holdings()` (gold, bags, mail counts) is
  still Tradeskills' alone.
- Fill mail: `MailFill:Fill(name, items, money, onDone)` is a copy of
  Tradeskills' `QueueMail:Fill` (whole stacks first, a part stack split
  into an empty bag slot before it goes in, too-big attachments taken back
  out, gold only without COD). `Errands:FillMail` calls Tradeskills'
  `Butler:FillMail` when it is loaded, this otherwise, after the same
  `IsMe` guard. A fix to the filler belongs in both.

The item menu's Mail page now shows for anything not soulbound. Tested in
`tools/test_mailfill.lua` and `tools/test_errands.lua`.

Mailing with a controller (2026-12-05): `MailFill:Fill` clicked the Send
Mail tab through `MailFrameTab_OnClick`, which in controller mode hands the
controller focus to the mail. From our code that broke jump and interact
once the mailbox closed (SetPreferredGamepadInteractTarget refused).
`MailFill.OpenSendTab` skips the click when the tab already shows and never
clicks in controller mode; the fill then says "open the Send Mail tab
first". Tradeskills' `QueueMail:Fill` got the same fix. Tested in
`tools/test_mailfill.lua`.

## Marks per character (2026-11-22)

A player found that a mark made on one character changed on the other: the
main marked an item Always mail to the alt, the alt marked it Store in
bank, and the main's mark turned to bank too. The six Always lists
(`alwaysKeep`, `alwaysSell`, `alwaysAuction`, `alwaysBank`,
`alwaysDisenchant`, `alwaysMail`) were one account wide set, and each pick
clears the other five.

- Now each character keeps its own, in its own save:
  `BlackthornesButlerCharDB.marks = { alwaysKeep = {...}, ... }` (never
  rename it). The game opens the right file for whoever plays, so no GUID
  or name is read, and a dungeon changes nothing.
- The old account wide lists in `BlackthornesButlerDB` keep their names and
  are never deleted or changed. Each character copies them the first time
  it reads its marks, so nobody loses the setup they had (a character made
  later starts with that copy too).
- `Verdicts:MarkList(name)` hands out the playing character's list; read
  through it (MailRules does), never `ns.db.alwaysX`. `Verdicts.MARK_LISTS`
  names the six. Reset This Item and `/bbutler reset confirm` clear the
  character playing only.
- Tradeskills' `Verdicts:Choice` call asks for the character playing, so it
  now gets that character's own mark.
- Tested in `tools/test_charmarks.lua`.

## Restore Defaults (Butler Settings: Set Default)

The owner said build it, 2026-11-23 (a player asked how to reset settings),
in all five addons, from `Docs/mockups/restore-defaults.html` in the project
files. A row on the ALL ADDONS page under Window Locations (renamed from
Window Spots the same day): "Butler Settings:" with Set Default. The first
click turns the words red and says Confirm; a second within
`SettingsUI.CONFIRM_WAIT` (4 s) runs `SettingsUI:RestoreDefaults()`: every
key in `SettingsUI.SETTING_KEYS` back to `ns.DEFAULTS` (else nil), then
`settingsRestored` is set and the interface reloads;
`SettingsUI:SayRestored()` at login says "Every Butler setting is back to
how it started." once. Never touched: the Always keep, sell, bank and mail
lists, the rule order (it has its own Set Default), what Butler learned,
characters, window spots and the ALL ADDONS choices (text size, window
style, effects, mute, combined buttons, One Window, sister note). It is not
`/bbutler reset`, which empties the lists. `tools/test_restoredefaults.lua`
clicks every Settings control twice and fails if one writes a key that is
in neither list nor its kept list: a new setting must join the list.


The "Arrow:" pick (`arrowBy`) is put back too (2026-12-14, found in the
Pets bug pass). It shows only with TomTom or Polestar installed, so
`tools/test_restoredefaults.lua` never clicked it, and after Set Default a
saved "ours" still won over TomTom. `tools/test_restorearrows.lua` installs
both and checks every key the Arrows page writes is in `SETTING_KEYS`.

Tooltip Lines (`tooltipShift`), Sell Below (`sellBelow`) and Keep at Least
(`goldMinimum`) are put back too (bug hunt 2026-12-15): the test's clicks
never reached them. One character's own amount (`goldMinimumFor`) stays.
## The step box (Your Way There, 2026-11-24)

The owner said build it, from the mockup `Docs/mockups/way-there-step-box.html`
(project files). `UI/TravelCard.lua` (the same file in all five) is no longer
a window of every step: it is one small row with the step you are on, its
small line with how far (the arrow's `state.note`), and "Step 2 of 4 · About
10 minutes". A small dial at the row's end uses the arrow's own art
(`Media/Arrow/Blade`, frame by `state.turn`); with no way to point (mode
`trip`: a Hearthstone or a ride) it shows a still gold dot. Stop and Show on
Map show while the mouse is on it.

It hangs under `Travel.Host.Hang()` when that frame shows (Equipment's small
panel, as wide as it, no gem of its own), else under `Travel.Host.Dial()`'s
`dial` (the arrow module: `frame` and `dial`), else where it was dragged
(`travelCardX`/`travelCardY`, never rename) or on the right shelf; the red
close gem sits in its corner whenever it is not under a panel (the owner
asked). The gem hides it for this place only. Always see-through (the owner
asked): glass at `GLASS_CLEAR`, solid on the mouse, every word outlined and
shadowed. While it shows, each arrow's `ArrowUI.Words` asks
`TravelCard:Words(state)` and keeps only its name. `travelCardScale` is no
longer read (left in saves). Tested in `tools/test_stepbox.lua` (the same in
all five). Not yet seen in game.

## Quick marks and Keep For Now

The owner said build it (2026-11-26, improvement review mockup #4). The
Quick Marks Bar key over a bag square, the game's or Butler Bags', brings
up a small bar of marks above it (`UI/QuickMarks.lua`). Holding Alt showed
it too until the owner asked to take that out (2026-11-27): he did not
like the icons popping up. Never add an Alt hover back. One click sets the mark through
`Verdicts:SetChoice`; a click on the mark it has takes it off. Only marks
that fit show (`QuickMarks.Fits`): no Mail or Auction for bound, no
Disenchant under green, no Sell when no vendor buys it. Mail opens the
menu's own mail page to pick who. The square is learned from the game's
bag tooltip (`GameTooltip:SetBagItem`, hooked only) and Butler Bags'
OnEnter. Never in a fight; a fight starting closes the bar.

Keys under Blackthornes Butler in `Bindings.xml`: Mark to Sell, Mark to
Keep, Keep For Now (the item under the mouse, set only, never toggled,
one chat line says what was set) and Quick Marks Bar (`keystate`, run on
up). None has a key until the player gives one.

Keep For Now: `Verdicts.keptForNow[itemID] = true`, session only, never
saved, so logout or a reload lets it go. `Verdicts:Decide` checks it
before every rule ("Kept until you log out."), so it beats the player's
Always marks too; `SetChoice` with any mark ends it, and Reset This Item
clears it (`HasOwnChoices` counts it). Tested in `tools/test_quickmarks.lua`.

## Auction Only If It Pays (2026-11-26)

The owner said "build 1-10" from the improvement mockups; this is number 6.
Selling page, AT A VENDOR: "Auction Only If It Pays:", a drop-down of 0, 5,
10, 20, 30 and 50 percent, then "more than a vendor". Saved account wide as
`auctionMargin` (whole percent, nil when 0; never rename it), listed in
`SettingsUI.SETTING_KEYS` so Set Default clears it. `Verdicts:Best` picks
Auction only when what one brings after the cut (the slow-seller weight
too) is above the vendor price times (100 + percent) / 100. At 0 nothing
changed: one copper more is still enough. It only moves items toward the
vendor (reason "Auction pays only a little more ..."); it never stops a
post, and Tradeskills' sell list doesn't read it. Tested in
`tools/test_auctionmargin.lua`.

## Quest Items group, kind rules and the Bags button (2026-11-26)

The owner said build it (2026-11-26, from the improvement mockups, #7).

- **Quest Items group.** `Verdicts.ORDER` starts with `quest`. A Keep from
  the quest rule for an open quest or a quest an item starts carries
  `extra.quest`, and `Verdicts:Groups` puts that row under `quest`; the row
  itself still says `keep`. A quest item no open quest needs ("Quest item")
  stays under Keep. Butler Bags' What To Do grouping follows, since it reads
  `Groups`. The heading wears the Keep mark (`UI.MARK_FOR.quest`) and starts
  open. `Verdicts:Group("keep")` still finds Keep.
- **One rule for a kind** (`Logic/Kinds.lua`): Crates and Lockboxes,
  Writs, Mage Scrolls, Recipes I Know and Pet Food, each Keep, Sell, Bank or
  As Butler Says, on the Keep page under YOUR LISTS. Saved account wide as
  `kindRules` (never rename it); empty means nothing changes. A rule step
  `kinds` sits after `lists` in `DEFAULT_ORDER` and on the ORDER page; it
  skips an item with a mark or a number kept here, and Sell skips what no
  vendor buys. A writ starts a quest, so the quest rule lets a writ with a
  kind rule go on down. How each kind is told is at the top of the file;
  none is seen on Forever yet (`/bbutler probe`, "kinds"). Writs match by
  the English name only. Butler Settings: Set Default leaves `kindRules`, as
  it leaves the lists. Bags read `hasLoot` into `entry.openable`.
- **Bags button** in the Butler window's header (`UI.bagsButton`), right
  side, calls `BagWindow:Toggle`.

Tested in `tools/test_smallwins.lua`.

## Look choices (Font, Colors, Fold Gem, 2026-11-26)

The owner said build it (Equipment improvement idea 9, words from its
mockup). Three rows on the All Addons page of every addon, picked once for
all five: "Font:" House (the game's own, as before), Game (the game's plain
chat font) or Clear (Liberation Sans, SIL Open Font License 1.1, shipped
unchanged in `Media/Fonts` with its license; Chinese and Korean clients
draw the house font for it, since it has no such letters); "Colors:" Warm
(as before) or Darker (the warm tint taken out of the glass, gold kept);
"Fold Gem:" Round Button (as before) or Small Bar (badge, title and the
window's small number, along the window's top right corner).

The logic is in `UI/SharedChoices.lua` (the same in all five): `Look`,
`SetLook`, `Drawn`, `NeedsReload`, `FontPath`, `Recolor`. Picks are kept in
every loaded addon's save as `lookChoices = { font, colors, fold, at }`
(never rename it), the newest `at` winning, and Restore Defaults leaves it.
Font and Colors are read once, the first time the addon draws after its
save is in, so they wait for /reload (Settings shows Reload). `Theme.FONT`
is looked up as read (`Theme.Font()`), and `Theme.Unpack`/`Theme.Font` put
Darker into the palette in place, once. The fold pick counts from the next
fold (`FoldWindow.Style`, `FoldWindow.Bar`, `FoldWindow.FitBar`). Font names
use the keys `House##font`, `Game##font`, `Clear##font`, since "Clear" is a
button's word elsewhere. Tested in `tools/test_housekit.lua` and
`tools/test_foldwindow.lua`. Not yet seen in game.

Blue (2026-11-28): a player asked for the old blue look back, and the owner
said build it from `Docs/mockups/blue-colors-choice.html` in the project
files, with its words. "Colors:" now steps Warm, Darker, Blue; Warm stays
the default. `Shared.BLUE` is the cool blue grey every addon drew before
the warm look went in on 2026-11-21 (read from Theme.lua's history), and it
also recolors `border`, `borderLit`, `muted` and `dim`; the gold, white
text and yellow headings stay. `Shared.PALETTES` maps each pick to its
palette for `Recolor`. The pick's name uses the key `Blue##colors`, since
"Blue" is a word elsewhere. No new save key. Tested in
`tools/test_housekit.lua`. Not yet seen in game.

## Calmer rows (2026-11-26)

The owner said build it (2026-11-26, from the improvement mockups, #3).

- **One line a row.** An item row shows `UI.Tag(data, width)`: the rule's
  own `row.tag` (set from `extra.tag`; `Verdicts:Best` gives "Vendor pays
  more", "Sells slowly at auction" and "Your class can't use it"), else the
  reason when it fits, else its part before the first ": ", " (", ". " or
  ", " when that fits, else nothing. Never a cut word or "...".
- **The whole reason under the mouse.** Every row's pieces sit in
  `row.top`; `row.full` is under it. `UI:OpenReason` (from `UI:Enter`) sets
  `UI.openRow` and refreshes the list when the tag says less than the
  reason; `UI:Left` closes it. `UI.RowHeight` adds the opened text and sets
  `row.top` to the base height. The tooltip still shows as before.
- **Greys folded.** Under Sell, two or more greys become one line after the
  rest (`UI:GroupRows`, type `greys`): "N grey items", their names and their
  worth. A click opens them (`UI.greysOpen`, this session only). A search
  still lists them one by one. Selling is unchanged: Sell sells the group.
- **Sold rows slide out.** `Selling:Told(item)` after each sale calls
  `UI:Sold`, which slides and fades that row's `row.top` (Effects Full; fade
  only on Subtle) and counts the Sell heading's "+gold" up to
  `Selling.soldWorth` (`UI.SoldText`). Effects Off shows the sum at once.
  `UI.SettleRow` puts a row back when it gets new data.

- **One draw for a reason** (a hang, 2026-11-26). The list leaves and
  enters the row under a still mouse each time it draws, and both drew the
  list again, without end: the game hung, then "script ran too long". Now
  `UI:OpenReason` and `UI:Left` draw through `UI:DrawForReason`, and while
  it draws (`UI.reasonDraw`) neither changes anything. `UI:Left` closes the
  reason whatever row it was under. Tested in `tools/test_reasonredraw.lua`.
- **A name the game has not loaded** (2026-11-26): a bag link can come with
  empty brackets, "|h[]|h", until the game loads the item. `Items.NameFromLink`
  answers nil for it, and a row takes `Items:Name(link, itemID)`: the link's
  name, else the game's record, else the item is asked for and the row is
  drawn again when it comes. Tested in `tools/test_blanknames.lua`.

Tested in `tools/test_calmerrows.lua`.

## The Right Now card (2026-11-26)

The owner said build it (2026-11-26, from the improvement mockups, #1).
`UI/RightNow.lua`: at most `RightNow.MOST` (4) steps at the top of the
Butler window under a RIGHT NOW heading (`verdict = "now"`, `noCount`),
lit ones first. Off unless ticked: "Right Now Card:" on the WINDOWS page,
`rightNow`, account wide (never rename it; in `SETTING_KEYS`).

- Steps (type `now`: `key`, `lit`, `title`, `detail`, `dock`, `mailTo`,
  `action = { label, run }`): Sell (lit at a vendor, `dock = "sell"`, dim
  "At the next vendor." elsewhere), Buy what the craft queue needs from this
  vendor (`Jobs.offer`, already read; `Jobs:BuyAtVendor`), Fill mail to each
  character at a mailbox (`mailTo`, so `UI:PlaceMail` puts Fill Mail on it;
  the first one dim elsewhere), Move to bank at the bank (`dock = "bank"`),
  Bags are nearly full (`FreeSpace.Read`, below "plenty"), and new spells
  (`ClassTraining`, Train All at the trainer, else Show the Way).
- Nothing new is scanned and nothing runs on a timer: the steps are built in
  `UI:Lines`, so they redraw with the list.
- `UI:DockRow(verdict)` gives the card's step for a group's button while it
  is on screen, else the heading; `Selling:Place` and `UI:PlaceErrands`
  (Move to bank) use it. On a step the button sits at the right edge
  (`UI.ButtonRight`) and the words keep room for it (`UI.NowRoom`).
- While the card has a step, groups with no saved fold start folded
  (`UI.IsFolded(folded, verdict, nowSteps)`); opening one by hand saves it
  open (`folded[verdict] = false`).

Tested in `tools/test_rightnow.lua`.
## The restock list (2026-11-26)

The top Discord ask; the owner said "build 1-10" from the mockup
`butler-improve-2-restock`. Built in two PRs; this is PR 1 (the list, the
low count and buying at a vendor). `Logic/Restock.lua` keeps what the
character playing always carries: account wide by GUID,
`restock[guid] = { name, lines = { { item, keep } } }`, item an item ID or
the kind "food" or "water", with a copy in `BlackthornesButlerCharDB.restock`
read when the GUID can't be (never rename either). Nothing is written
when the GUID won't read. An empty list is off: no group, no button.

- Kinds: "Food for my level" and "Water for my level" count every food
  (or drink) in the bags that needs at least the level less
  `Restock.LEVEL_SPAN` (15). Food and drink are told apart by the spell
  the item casts, compared with the client's own names for spells 433
  (Food) and 430 (Drink), after a class 0, subclass 5 check
  (`Restock.KindOf`, cached). At a vendor a kind buys the best food that
  counts: needs the most level, then cheapest a piece (`VendorIndex`).
- `Restock:Low()` lists lines short of their number, read once a change
  of the bags, the list or the level. The Butler window shows them as a
  RESTOCK group right after Ammo (row type `restock`):
  "4 Healing Potion" with "You have 1 of 5." away from a vendor, "Buy 14
  Haunch of Meat" with "This vendor sells it." and a Buy 14 button at one
  who sells it. The Butler Bar shows "Restock N" left of Buy (or Sell, or
  Open) for every line this vendor sells (`PlaceBar:WordRestock`,
  `PlaceRestock`).
- Buying goes through BuyMany's plan and run (`BuyMany:Plan`, `Start`), a
  line at a time, each planned again on bags read afresh, so it never buys
  past the need, the room or the purse. Only on the player's click.
- Kept up to their count: `KeepHere:Effective` takes `Restock:Keep` as part
  of its own number. A kind keeps its number of all that counts together
  (2026-12-26; each food got the whole number before, so 10 kept 10 bread
  and 1 jerky while Have said 11): the food that needs the most level
  first, then the one carried most, and what is past it goes down the
  rules (`Restock:Carrying`, `Share`). A food with its own line keeps that
  number too. While a level is still loading every food keeps the whole
  number. One food's share moves with the others' counts, which the memo
  key doesn't hold, so `Verdicts:FoodMoved` judges again when
  `Restock:Shares` moves. Tested in `tools/test_restockfood.lua`.
- Settings, Keep page, right column first: KEEP IN YOUR BAGS ("This
  character"), columns ITEM OR KIND, KEEP (a box; 0 takes it off) and HAVE
  (amber when short), dark glass rows, and a last row: drop an item on it,
  or click for a menu of the kinds not on it yet (`UI/RestockList.lua`).
- `/bbutler probe` has a restock line (spell names, how bag food reads).
- PR 2, the other places, in order of cost (`Restock:Sources`, kept a
  look by `SourcesFor`; item lines only, a kind is bought at a vendor):
  your own bank ("Your bank has 3."), the other character who can spare
  most past what it keeps ("Ana Stone has 40 in the bank.", Add a Job), a
  craft one of yours can make ("Ana Stone can make them.", Queue through
  Tradeskills' `QueueCraft`; who comes from Tradeskills' new
  `Butler:MakersOf(itemID)`), and the auction house ("On the auction
  house, about 2s 10c each." from `BlackthornesTS_API.GetPrice`; Search
  only at the auction house, through `Quests:Search`). The row shows the
  first two and one button (`Restock.RowAction`): Buy, else Search, else
  Add a Job, else Queue.
- Add a Job saves an ask account wide, `restockAsks = { { from (holder
  key), fromName, to (full name), toGUID, itemID, count } }` (never
  rename). Never aimed at the one playing. On the holder (`Restock:
  AsksHere`, by GUID or `Errands:IsMe`) it is a RESTOCK row "Mail 20
  Linen Bandage to Mira Vale" with Fill Mail at a mailbox (`MailsTo`), a
  recipient in `Errands:Recipients`, and a take from the bank in
  `Errands:BankWants`, added to what this character's own queued crafts
  want of the same item (2026-12-01; it took the bigger of the two before,
  so the craft came up short). It goes once mailed (`Restock:Mailed` from
  `Errands:Sent`) or once the one who asked has enough (`PruneMyAsks`).
  Tested in `tools/test_restocksources.lua`.
- Tested in `tools/test_restock.lua`. Not yet seen in game.

## The Butler Bank window (Butler idea 8, 2026-11-26)

The owner said build it (2026-11-26, "build 1-10", mockup
butler-improve-8-live-bank). `UI/BankWindow.lua`: at a banker, a window in
the Butler Bags style beside Butler Bags, with a search, Group By (Item
Type or One Grid, kept for the session), Item Type headings in Butler
Bags' order with the empty slots last, Take N From Bank on the window
(`Errands:TakeFromBank`, shown with the count when
`Errands:WantedCount()` is above 0), and "Bag Slots:" along the foot as
the game's bank shows them (the owner, 2026-11-26: the first try's tab
icons showed as red question marks and did not match): each bank bag slot
after the bank's own container (`BankWindow.BagSlots`, every bag with a
`ContainerIDToInventoryID` slot), the bag's own icon and tooltip when
bought, a lock when not (Forever showed 2 bags and 6 locks), with the free
slots on the right. Off unless ticked: "Butler Bank:"
under BAGS on the General page, saved account wide as `bankWindow` (never
rename it; in `SETTING_KEYS`, so Restore Defaults turns it off), and only
with Use Butler Bags on too. Opened by `Errands:Arrived("bank")` once the bags are read,
closed by `Errands:Left("bank")`; the close gem shuts the bank too
(`BankWindow.CloseBank`: `C_Bank.CloseBankFrame`, `CloseBankFrame`, then
`C_PlayerInteractionManager.ClearInteraction`; none seen in game yet), as
The owner asked 2026-11-26. The foot's Game Bank button shows the game's bank
with a Butler Bank button under it to come back (`SwapToGame`, `SwapToButler`). The game's `BankFrame` goes under `ns.Veil`, never hidden.
Squares are `ContainerFrameItemButtonTemplate` on a holder carrying the bag
(as Butler Bags), made out of a fight only; spot kept as
`windowSpots["butler.bank"]`. Redrawn on `BAG_UPDATE_DELAYED`,
`PLAYERBANKSLOTS_CHANGED` and `ITEM_LOCK_CHANGED`, coalesced, only while
shown. Move to Bank stays on Butler Bags' own Bank heading.

A bank probe (PRs 370 and 380, gone since; what it found is under "The
bank" in `docs/FOREVER_API_FINDINGS.md`) showed Forever's bank is in tabs
(bag 6 on) and that bag -1 answers with items the game never shows, so
`Errands.BankBagIDs` leaves -1 out once `Enum.BagIndex.CharacterBankTab_1`
exists. That also takes them out of Butler Bags' Bank tab, the kept bank
copy and Take from bank. Tested in `tools/test_bankwindow.lua`.

Sort (the owner asked 2026-11-27, mockup butler-bank-sort, "Build it"): the
Bags window's gold Sort button at the top right, shown in One Grid only
(`BankWindow:UpdateSort`, greyed in a fight). Group By sits left of its
spot in both views, so the stepper never moves when the view changes, and
the search box narrows to fit (`LEAST_SEARCH`). A click runs
`C_Container.SortBankBags` (seen present by the bank probe) with the Bags
sort sound, quiet under Mute All Sounds, nothing in a fight. No new words.

Alt + right-click on a bank square opens Butler's item menu, as in Butler
Bags (a player found it did nothing there, 2026-11-28).
`BankWindow:AltClick` reads the slot fresh with `Bags.ReadSlot` (bank items
are not in `Bags.slots`) and both windows share `BagWindow.AltMenu`. Tested
in `tools/test_bankwindow.lua`. Not yet seen in game.

## The note stack's own spot (2026-11-26)

`UI/Notice.lua` (shared by all five) reads `windowSpots["shared.notice"]`
through `Notice.Spot`: the middle of the stack's top, in screen pixels.
Farmer's Move Windows writes it when the player drags the Notes box. While
it is set, every addon's notes stack there and leave the top shelf free.
Window Locations: Set Default clears it with the other window spots. Never
rename it.

## Mail targets on another realm or side (2026-11-28)

The bank alt, a kind's own character, a list's Mail to and a learned mail
habit are saved once for the account. On a character of another realm or
side they still made Mail rows to a character the game won't mail.
`Errands:Elsewhere(name)` is true when the name is only one of the
player's own characters on another realm or side (`Everyone.SameSide`);
another player's typed name is not held back. `Allowed` in
`Logic/Verdicts.lua` refuses a Mail verdict to such a name, whatever rule
gave it, and `STEPS.mailHabit` skips it. Tested in
`tools/test_mailelsewhere.lua`; the link above in `tools/test_mailversion.lua`.

## Vendor pop-ups on top (2026-11-28)

Two players saw the one window cover the game's stack split pop-up
(shift-click an item at a vendor) and another addon's buy pop-up. The owner
picked plan A from the mockup: no new words, no setting, no saved key
changed. `UI/SharedWindow.lua` is FILE_VERSION 18, the same in all five.
The window is still built at `HIGH` with toplevel. Docked at a place marked
`below` (only the vendor), `SharedWindow.Strata()` gives the vendor
window's own layer, read in a pcall: `MEDIUM` when it won't say or says one
not under `HIGH` (the stack split pop-up is `HIGH`). A local `Stack` sets it
from `Dock` and `Undock`, only when it changed (`frame.blackthornesStrata`),
so leaving the vendor, or moving beside the mailbox or the character sheet,
puts it back at `HIGH`. Clicking still brings it to the front of its layer.
Tested in `tools/test_sharedwindow.lua` (18). Not yet seen in game.

## Settings switches (2026-11-29)

The owner said yes to the Settings makeover (mockups
`settings-improve-1` to `5` in the project files); this is step 1, in all
five addons. Every check box on the Settings pages is a switch
(`Widgets.CreateSwitch`, the same calls as `CreateCheckbox`: SetChecked,
GetChecked, SetDisabled, `.checked`, onToggle). Settings passes no word
beside it (the old "On" and "Show" went). A settings row flips the first
switch made on it when clicked anywhere (`row.flipsSwitch`, `rowSwitch`,
OnMouseUp; right click does nothing). Rows that pick several things are
chips (`Widgets.CreateToggleChip`, same calls; `Widgets.PlaceChips`).
Two to four short choices show side by side in a pick bar:
`Widgets.CreatePickDropdown` takes CreateDropdown's calls and keeps the
drop-down for more choices, headers, a multi pick or words wider than
`Widgets.PICK_BAR_MAX` (150). A pick bar is as wide as its words and
ignores SetWidth, so even-width checks skip `isPickBar`. The art is the
goal arrow's `Media/Arrow/Pill*.tga` and the game's round mask; no file
was added. The widget block is the same in all five `UI/Widgets.lua`
files ("Switch, pick bar and toggle chips"); a fix to one belongs in all.
Steps 2 to 5 (page list, one switch a group, changed marks, fewer words)
build on these. Tested in `tools/test_switches.lua` (Tradeskills:
`tools/test_uifit.lua`).

## Keep Kept Items Out of Crafts (2026-11-30)

The owner asked for it, off by default: while on, this character's own
crafts leave its keep alone. Tradeskills does the counting
(`KeepHere:ForCrafts` there asks `Spare`), so its `Butler:FromBank` wants
less and Take from bank leaves the kept items too. Butler only shows and
sets the switch, on the Keep page under KEEP ON EACH CHARACTER.

One switch in both addons. Each saves `keepOutOfCrafts` and
`keepOutOfCraftsAt` in its account save (never rename) and reads the
other's, the newest winning:

```lua
_G.BlackthornesButler.KeepHere:OutOfCraftsSaved()  -- on, when set (0 for never)
_G.BlackthornesTS.KeepHere:OutOfCraftsSaved()      -- the same, Tradeskills'
```

Butler Settings: Set Default leaves the switch alone, like the other
choices the addons share (2026-12-01): the two keys are not in
`SettingsUI.SETTING_KEYS`. Clearing Butler's own on and when let an older
"on" in Tradeskills win again.

Tested in `tools/test_keepoutofcrafts.lua` (here) and Tradeskills'
`tools/test_keepbanked.lua`.

## Steady routes (2026-12-01)

Guided travel step 1 (the owner said build it, 2026-12-01, from the guided
travel mockup). `Logic/Travel.lua` FILE_VERSION 3, the same file in all
five. A plan worked out on the clock (every `REPLAN` seconds) keeps the way
you are on unless the new one saves a tenth of the trip or 30 seconds
(`Travel.SWITCH_SHARE`, `Travel.SWITCH_SECONDS`, `Travel.ClearlyFaster`).
The kept way is costed from where you stand (`Travel.FromHere`: its first
walk or the Hearthstone starts here, the rest as it was; each leg from
`Search` carries its `cost`, and the plan keeps `legs`). A zone change, a
landing, a new place or the first plan still plan fresh (`Travel.due`). No
new words, no new saved keys. Tested in `tools/test_travelsteady.lua`, the
same file in all five, which loads `Logic/Travel.lua` by itself.

## The tram and teleports on a trip (2026-12-01)

Guided travel step 2 (the owner said build it, 2026-12-01, from the guided
travel mockup and its words). `Logic/Travel.lua` FILE_VERSION 4, the same
file in all five, with `Data/Travel.lua`, `UI/TravelCard.lua` and
`UI/TravelMap.lua` (a teleport, like the Hearthstone, draws no line).

- The Deeprun Tram: `tools/make_travel.py` writes `tram = { map, ends }`.
  The Stormwind door is the tram map's corpse spot in the Map table (where
  a ghost who died on the tram is put, the door you go in by). The tables
  place no Ironforge door, so where you come out of the tram is kept,
  account wide, in `travelTram[end]` (never rename), and the tram joins
  trips once both doors are placed (`Travel:TramEnds`). Coming off it is
  never a crossing on foot. A plan holds while you ride (`Travel.OnTram`).
  `TRAM_COST` 150 seconds. Words "Take the tram to NAME", "Get on at the
  NAME station".
- Mage and Druid teleports: `teleports[spell] = { town, side, continent,
  north, west, zone }`, the "Teleport:" spells on the Arcane and Balance
  lines (SpellName, SkillLineAbility), side from the race mask, spot the
  town's flight master until the landing is seen (Darnassus has none and
  waits). Only spells known (`IsPlayerSpell`/`IsSpellKnown`) and castable
  now (usable, so the rune is in the bags, no cooldown), the side's own,
  read in a pcall. Where one really lands is kept in
  `travelTeleports[spell]` (never rename), seen after
  UNIT_SPELLCAST_SUCCEEDED like the Hearthstone. `TELEPORT_COST` 40. A
  kept plan that starts with a Hearthstone or teleport the new search no
  longer offers gives way at once (`Travel.StillOffered`). Words "Cast
  SPELL" (the client's spell name), "It takes you to NAME".
- Use Teleports: (`arrowTeleports`, on unless switched off, never rename)
  on the Map page under Guide Me, shared through `UI/SharedChoices.lua`
  (`Travel:SetTeleports`).
- Lifts are not in yet: the client tables place no lift, only road signs
  near some.

Tested in `tools/test_travelways.lua`, the same file in all five.

Where a Hearthstone or teleport lands (bug pass, 2026-12-10,
`Logic/Travel.lua` FILE_VERSION 9): the next zone change within
`LAND_WAIT` (15 s) of the cast, or of the end of the loading screen it
brought (`Travel:LoadingDone` on PLAYER_ENTERING_WORLD, for a screen up to
`LOAD_LONGEST`, 60 s, after the cast). A Hearthstone into the zone it was
cast in brings no zone change; before, the next one (a ride into the next
zone up to a minute later) was kept as where it lands. Tested in
`tools/test_travelhearth.lua`, the same file in all five.

## Walking around danger (2026-12-01)

Guided travel step 3 (the owner said build it, 2026-12-01, from the guided
travel mockup and its words). `Logic/Travel.lua` FILE_VERSION 5, the same
file in all five, with `Data/TravelZones.lua`, `UI/TravelCard.lua` and
`UI/SharedChoices.lua`.

- Zone levels: `tools/make_travel_zones.py` writes `levels[zone] = { low,
  high }` from the mobs in Farmer's `Data/Data_Harvested.lua` and
  `Data/Data_ClassicDrops.lua` (a tenth of the mobs at or under the low
  end, a tenth at or over the high end; zones with fewer than 4 mobs and
  the capitals get none), and `sides[city]` for the six capitals.
- A zone whose low level is 5 or more above yours counts twice as slow to
  walk through, 6 times at 10 above (`DANGER_LEVELS`, `DANGER_FULL`,
  `DANGER_MOST`). The zone path is a cheapest-path search over the borders,
  zone middle to zone middle (`ZONE_HOP` yards when the client won't place
  them); the zone you start in and the zone you walk to never count. A walk
  between two zones costs its straight line times how much longer the safe
  way is than the plain one (`Travel.ZoneWalk`: `ratio`, `path`, `around`),
  so with no way round a flight or boat wins. The arrow follows the safe
  path (`Travel:Toward`).
- The other side's towns: its flight masters (`TOWN_YARDS` round) and its
  capitals (round to the nearer edge of their map, the flight master inside
  left out). The part of a walk inside one counts `TOWN_COST` times
  (`Travel.TownsOnWalk`), and the arrow aims `PAST_TOWN` times its size
  past its edge, on the side nearer the straight line (`Travel.PastTown`).
  One you start or end in never counts.
- Worked out per level and side (`Travel:Danger`, kept in
  `Travel.dangerNow`), one zone's routes at a time; walks between flight
  masters and docks are kept until your level changes. Nothing new on a
  timer.
- The step box's grey line, between the small line and the step count
  (`trip.around`): "Goes around NAME (level X to Y)" when the safe path
  left out a zone the plain one crossed and is really longer, "Goes around
  NAME (other side's town)" while the arrow aims past a town.
- Walk Around Danger: (`arrowDanger`, on unless switched off, never rename)
  under Guide Me in Settings, in all five, shared through
  `UI/SharedChoices.lua` (`Travel:SetDanger`).

Tested in `tools/test_traveldanger.lua` (the same file in all five, loads
`Logic/Travel.lua` by itself) and `tools/test_stepbox.lua`.

## The corpse run and the minimap trail (2026-12-01)

Guided travel step 4 (the owner approved the plan and mockup 2026-12-01:
`Docs/handoff/guided-travel-plan.md`, `Docs/mockups/guided-travel-steps-1-6.html`).
Shared files: `Logic/Travel.lua` (FILE_VERSION 6), `UI/TravelCard.lua`,
new `UI/TravelTrail.lua` (in the TOC after `UI\TravelMap.lua`), test
`tools/test_travelcorpse.lua`, the same in all five.

- **Lead Me to My Body:** (`arrowCorpse`, on unless switched off, never
  rename). As a ghost, `Travel:Use` returns a trip with `corpse = true`,
  `line = "Your body"`, aimed at the body and with no `plan`, before
  anything else, even with Guide Me: off. Each addon's arrow `TripState`
  shows how far as the second line, and its pill takes the title "Your
  body" with a ghostly blue edge and rim (`COLORS.edgeGhost`, `rimGhost`).
  The step box hides (no plan). The body's spot: `C_DeathInfo.GetCorpseMapPosition`
  in a pcall, else the older `GetCorpseMapPosition`, on the continent's map
  then the map you stand on (`Travel.Corpse`). Nothing given, 0,0, or the
  other continent: no corpse run, the arrow carries on. `PLAYER_UNGHOST`
  and the corpse run itself set `due`, so the trip is worked out fresh the
  moment you are alive. `Travel:Guide` gives nothing for a corpse run.
  Not yet seen in game: the arrow check (`/farm arrow check`, `/beq arrow
  check` and the like) prints a "body's spot:" line from
  `Travel.CorpseCheck` to probe it.
- **Trail on Minimap:** (`arrowTrail`, on unless switched off, never
  rename). Pale gold dots with a dark ring on the minimap, every 25 yards
  (`TravelTrail.GAP`) for 200 yards ahead (`AHEAD`), while the arrow points
  (`state.mode == "point"`): at a trip's stop, else from `state.yards` and
  `state.bearing`. The dots lie on a line laid from where you stood to the
  aim, laid again when the aim moves 20 yards, you stray 40 off it or pass
  its end. Dots behind you fade over 30 yards; none within 6 yards of you.
  Placed again only when where you stand, the minimap's turn, zoom or
  shape changed (10 looks a second, at most 11 dots made once). Only one
  copy draws: `_G.BlackthornesTravel.trail = { by, at }`, held 0.5 s. No
  dots on a flight, in a dungeon, or while the addon's pill (or Equipment's
  small panel) is hidden.
- Settings rows on the Map page under Guide Me, after Walk Around Danger:,
  as switches; both in `SETTING_KEYS` and on the shared choices board
  (`UI/SharedChoices.lua`).

## Boat and zeppelin waits (2026-12-01, new timetable 2026-12-23)

Shared, the same in all five: `Logic/Travel.lua` (FILE_VERSION 11),
`Data/Travel.lua`, `tools/make_travel.py`, `tools/test_travelboats.lua`.

What was wrong: the loop was guessed from one ride (both rides plus a
minute at each dock) and never put right. A real save had 270 seconds after 11
rides for a loop of 356, so an hour after a ride the wait was random. The
search believed it and sent a player from Orgrimmar to Undercity by way of
Grom'gol. The docks were signs and flight masters, up to 320 yards from the
ship, so most boats could not be learned at all.

- **The loop comes from the client's tables.** `make_travel.py` works out
  each ship's loop from its path in TaxiPathNode: 30 yards a second, gaining
  1 yard a second each second (the game's own object cache gives these for
  both Orgrimmar zeppelins), along the smooth curve through the points, plus
  its waits. A path is cut at each jump or change of continent, and
  the first and last point of a piece only bend the curve. In
  `Data/Travel.lua` a ride is `{ a, b, kind, side, loop, there, back, turn }`:
  on board each way, and from leaving a until it leaves b.
- **Each ride has a dock of its own at each end**, where the ship stops
  (`undercity` and `undercitygromgol`), so the arrow leads to the right
  platform. A harbor's docks share its name.
- **A ride only says where in its loop the ship is.** Dock to dock must take
  what the tables say, within 20 seconds (`RIDE_SLACK`), or it was another way
  there. Kept in `travelBoats["a>b@realm"]` (never rename; realm is the number
  in your GUID): `leave`, `ride`, `loop`, `seen`, `at`. Read for 6 hours
  (`RIDE_FRESH`), since a server restart starts every ship anew. Rows with no
  realm are from older versions: never read, never deleted.
- With no fresh ride the step gives no time ("Wait times show after your
  first ride" only before the first), and a trip counts half a loop.
- **Never two ships in a row to a harbor one ship sails to**
  (`Travel.OneShip` in `Search`), even when the clock says it is sooner.
- **On board** (`Travel:RideTick`): carried with no speed of your own soon
  after standing at a dock. The trip holds, the step gives no time,
  no walk or border crossing is learned, and the trip is worked out
  afresh when it docks.
- Out at sea the client may name no zone. The trip used to be dropped there
  and its steps counted from 1 again; it is kept for 2 minutes
  (`NO_ZONE_KEEP`).
- **The newer ships** (FILE_VERSION 11): boats Stormwind Harbor to Auberdine,
  Feathermoon to the Forgotten Coast (Alliance) and Steamwheedle Port to
  Powderfuse Port (both sides), and a skycutter for each side to Zephras Isle
  (from Dalaran, and from Mulgore). A skycutter is a ship like the rest
  (`Travel.SHIPS`), with the words "Fly to ...".
- **One boat, three stops:** Menethil Harbor, Southshore, Auberdine and
  straight back to Menethil Harbor (path 11167), so it is three rides. The tables
  also hold its old path, 295, without Southshore; 11167 was made for this
  game and has the same two docks, so that is the one used.
  Its minute at the stop in between does not end the ride (`AtStopBetween`).
- **An island on its own continent** (`DATA.islands`, `ISLANDS` in the tool):
  a walk on or off costs `SWIM_COST` more, or the straight line over the
  water beats Feathermoon's boat every time.
- The newer ships, their docks and who may ride them come from the tables. None
  has been ridden to check yet.
- Not yet seen in game: whether `GetUnitSpeed` is 0 on a moving ship, and
  whether all layers of a realm share one loop. The arrow check prints "boat
  and zeppelin times known: N of 14".

## Learned paths (2026-12-01)

Guided travel step 6, the last approved one (plan and mockup as for step 5).
Shared: `Logic/Travel.lua` (FILE_VERSION 8), new `Data/TravelPaths.lua`
(in every TOC after `Data\TravelZones.lua`; full restart), test
`tools/test_travelpaths.lua` and tool `tools/make_travel_paths.py`, the
same in all five. No switch.

- Kept: `Travel:WalkTick` runs on the dock ticker's beat (2 s). While you
  walk (not on a flight, the tram, as a ghost or in a dungeon) it keeps a
  spot every 20 yards, the last 30; crossing into a bordering zone starts
  `overLine`, which takes 8 spots more. A move faster than 40 yards a
  second, a Hearthstone or a teleport ends the walk. `Travel:NotePath`
  thins each side of the line (6 yards), and keeps it account wide in
  `travelPaths["From|To"]` (never rename): `c`, `x` (first spot past the
  line), `t` (tunnel: the subzone name when 2 or more spots were
  `IsIndoors`), `r` (length against straight), `w` (walks), `a`, `p`
  (north, west, ...). Only 150+ yards end to end and at most 1.6 times
  straight; a straighter walk takes the place of the one kept.
- Only one copy keeps paths (`Travel.KeepsPaths`: newest FILE_VERSION,
  then first addon by name); the others read it through `Travel:Kept`.
- Followed: `Travel:Path(from, to)` reads that way or the other way back,
  the straightest of the saves and `ns.TRAVEL_PATHS`. `Travel:FollowPath`
  (from `Toward`) takes a path within 300 yards when going by it costs at
  most 1.5 times the straight way, and aims 40 yards ahead along it. Just
  past a line, the end of the path that brought you is followed too.
  Lookups are cached 5 s (`PathTries`).
- A walk into the next zone used to get no trip at all; now
  `WorthATrip` gives it one when a path is near and on the way, so the
  step box shows "Walk to NAME".
- Words: "Through the tunnel at NAME" (the subzone name as the client
  wrote it, so a shipped name is English) or "Along the road to NAME"
  (no second "toward NAME"). The arrow check prints "walking paths known".
- `UI/TravelMap.lua` was left alone: the world map line stays straight.
- Not yet seen in game: whether `IsIndoors` is true in Forever's tunnels.

## Tags from a merged release PR (2026-12-02)

The owner asked for a release to take one go-ahead. A merged release PR is
now the release: `.github/workflows/tag-release.yml` runs when a pull
request from this repository titled exactly "Changelog for X.Y.Z" merges
into main. It names the tag with `tools/release_tag.py` (the title matched
whole, anything else refused), runs `tools/check_release.py` (CHANGELOG.md
and `ns.RELEASED_VERSION` must say that version) and
`tools/check_private_files.py`, tags the merge commit `vX.Y.Z` and starts
`release.yml` for that tag (`workflow_dispatch`, since a tag pushed from a
workflow starts nothing by itself). `release.yml` is otherwise unchanged
and runs only for a `v` tag: the tests and the clear-to-post check still
come before any upload. A tag that exists is never moved. A tag pushed by
hand still works. So never title a PR "Changelog for X.Y.Z", or merge
one, before the owner's go-ahead. The same files are in all five addons; a
fix belongs in all. Tested in `tools/test_release_tag.py`.

## No Forever labels (2026-12-02)

The owner, 2026-12-02: the addons are made for Forever, so nothing is
tagged, labeled or sorted apart as "Forever" or "Forever's own". Butler
had no such label. `tools/test_noforeverlabel.lua` keeps it that way: it
fails on any quoted string in Core, UI or Logic that holds "Forever",
outside comments and the About note. The same rule and test are in every
addon.

## Sent to be broken (2026-12-04)

A player's report: Butler told one character to mail gear to the
disenchanter, and on the disenchanter the bank alt rule (When "Before
Everything" takes disenchant too) mailed it on to the bank alt. Nothing
remembered why it was sent; the Always disenchant list is per character,
and Your Disenchanter skips the character it names.

- Mail rows sent to be broken carry `forDisenchant` (Always disenchant to
  the enchanter, Your Disenchanter, and the best price being a disenchant
  done by the enchanter). Bought to disenchant is not tagged: Tradeskills'
  own mark already travels with it.
- When a mail Butler filled goes (`Errands:Sent`), what was attached is
  written down by `Verdicts:SentToDisenchant(to, items)` under the
  recipient's GUID (`Errands:KeyOf(name)`); a name with no GUID writes
  nothing. Saved account wide as
  `sentToDisenchant[GUID][itemID] = { count, at, held }` (never rename).
- On that character, the Your Disenchanter rule says Disenchant first
  (`Verdicts:SentHere`, reusing the best price words "Disenchant, about %s"),
  when it can break the item. Upgrades to wear now still win (Allowed).
- `Verdicts:SettleSent` runs on each bag change and Groups build: each
  copy fewer than `held` takes one off the count. Notes last 30 days
  (`MAILED_KEEP`). No GUID means nothing is read.
- Tested in `tools/test_senttodisenchant.lua`.

Only a finished read of the bags settles a note (2026-12-12): the window's
first draw after a login comes before the bags are read (`UI:Show` calls
`Refresh`, then `Bags:Fresh`), so `Bags:Carried` answered 0, a note with
`held` 1 fell to 0 and went, and the item was sent on to the bank alt
again. `Verdicts:SettleSent` does nothing while `Bags.stale` or
`Bags.scanning`. Tested in `tools/test_senttodisenchant.lua` (7).

## Butler Beside Item Name (2026-12-04)

A player asked on Discord to see Butler's answer at once, at the top of the
tooltip. The owner said build it from a mockup. With "Butler Beside Item
Name:" on (Tooltips page, `verdictTop`, off by default, never rename), the
answer ("Sell", "Auction", "Mail to NAME") goes on the right of the
tooltip's first line, beside the item's name.

- Colors come from the bag marks (`Marks.KINDS`: sell, mail, keep,
  disenchant, craft, quest), else Theme keys: `auction` (new), `rare` for
  Bank, `muted` for Wait and Look at It.
- The "Butler Says:" line stays in the block: it holds the price and, for
  mail, who and why.
- It shows whenever Butler's tooltip line is on and is not held back for
  Shift. Same items as the line: carried by the character playing.
- The game can't add a line above the name, so this is the one place
  Butler writes into a tooltip line it did not add. It writes only an empty
  right side (a right side someone else wrote is left alone) and takes its
  word off on OnTooltipCleared, only if the text is still its own.
- Code in `UI/VerdictTip.lua` (`ShowTop`, `ClearTop`, `TopColor`), called
  from `BlockLines`. `UI/TooltipBlock.lua`
  (shared by four addons) is unchanged. Tested in `tools/test_verdicttop.lua`.
- Mockup: the project's Docs/mockups/butler-verdict-top-tooltip/.

## Bronze Plate buttons (2026-12-04)

The owner picked style 4 of the button mockups for every button in all five
addons. `Widgets.CreateButton` draws it; the colors and painting live in
`UI/Theme.lua` (`bronzeTop`, `bronzeBottom`, `bronzeLitTop`,
`bronzeLitBottom`, `plateTop`, `plateBottom`, `plateShadow`;
`Theme.PaintPlate`, `Theme.PlateLabel`, `Theme.PlateSheen`), the same in
every addon.

- Main button (`opts.primary`): face fades from `bronzeTop` to
  `bronzeBottom`, 1 px `metal` edge with an `accent` top edge, a faint
  `accentHi` line inside the top, words `accentHi` with a black shadow.
  Under the mouse the face goes to `bronzeLit*`, the edge to `accent` and
  the top edge to `accentHi`. No glow, at rest or under the mouse.
- Other buttons: face `plateTop` to `plateBottom`, `border` edge, `accent`
  words; under the mouse the edge goes `accent` and the words `accentHi`.
- Held: the face drops a step darker (`Theme.PLATE_PRESSED`) and the words
  move down 1 px. Disabled words stay in their dim key.
- Danger buttons keep `loss` words and edge on the plain plate.
- A button with `opts.baseColor` (over the game world) keeps its flat face.
- The Blizzard window style still dresses buttons in the game's red with a
  gold label; nothing there changed.
- The old solid gold face with dark "ink" words, the bevel and the halo are
  gone from buttons. Switches and picked segments still use gold and ink:
  they are not buttons.


## One Settings window (2026-12-04)

The owner said build it (2026-12-04), from the one-settings mockups and
word tables. One window for every Blackthornes addon, 940 by 580, in the
house look: the name "Settings" in the top left corner (no plate), Find a
Setting in the title row, the minimize and close gems. Three columns:
All Addons and each loaded addon on the left, with the owner's emblem
under them; the picked addon's pages in the middle; that page's rows on
the right, one setting a row on dark glass, the control at the row's
right end, with the hand-drawn scroll bar.

- `UI/OneSettings.lua`, FILE_VERSION 1, is the same file in all five (a
  fix to it belongs in all five). Every copy signs up in
  `_G.BlackthornesOneSettings`; the highest FILE_VERSION builds the window
  (the first loaded on a tie). `ns.OneSettings:Join(key, entry)`,
  `:Open(addonKey, pageKey)`, `:Toggle()`, `:IsShown()`. The entry fields
  are listed at the top of the file.
- A page's rows are built by the addon that owns them, with its own
  widgets and words, the first time the page shows, through a kit:
  `kit:Section`, `:Row`, `:Switch`, `:Pick` (a pick bar for two to four
  short words, else a drop-down; `control.choose(value)` picks one),
  `:Button`, `:Confirm`, `:Stepper`, `:Box`, `:Note`, `:Custom`,
  `:Reload`. Each control reads its value again every time its page shows
  (`kit:OnSync`), so no Refresh list is needed.
- All Addons pages: Visual Styles, Panels, Arrows, Tooltips, Sounds,
  Sharing, What's New, About. A page with nothing on it is left out. The
  shared rows set every addon at once: each addon's `write` (the quiet
  writer it gives UI/SharedChoices.lua) and `set` (windowScale,
  oneWindow, resetWindows), the look choices through
  `SharedChoices:SetLook`, Mute All Sounds through `SharedChoices:SetMute`.
  One Window and Window Locations are written once
  (`OneSettings.ONCE`). Each addon adds its own section to Tooltips,
  Sounds and Sharing (`entry.parts`) and its "<Addon> Settings:" Set
  Default on Panels (`entry.restore`).
- Butler's rows read its own saved names through `entry.get`: Window
  Size from `windowScale` (kept as a fraction, 1 = 100%), Arrow Size
  from `wayArrowSize`. On Tooltips, Tooltip Lines sets every line at
  once and a chip under it turns each line (and Craft Details) on or off.
  No saved key changed name.
- The emblem: `Media/OneSettings/Disc.tga`, `Ring.tga` and `Center.tga`,
  made by `tools/make_emblem_art.py` from the owner's two pictures
  (never redrawn, only scaled). The ring turns once about every 50
  seconds by the game's Rotation animation, only while the window shows
  and Motion is Full (`OneSettings.MayTurn`).
- The one window's gear opens the All Addons pages here. Until an addon's
  own pages move in (steps 2 to 4 of the build), its entry in the left
  column holds one row that opens its old Settings. Step 5 takes the old
  pages out.
- Tested in `tools/test_onesettings.lua`, which also checks that every row
  of the old Tooltips, Sounds and Sharing pages has a place on the new
  ones.

### Butler's own pages (step 4, 2026-12-04)

`UI/SettingsOnePages.lua` builds Butler's six pages in the one window:
Errands, Keep, Order, Bank Alt, Gold and Panels (`ns.OnePages.PAGES`,
`ns.OnePages.Build(key, kit)`). It loads before `UI/Settings.lua`, whose
Join passes `pages` and `page`. Words are the Butler word table's; the
old Settings pages stay until step 5.

- Every row writes the key the old page writes. Greens on Your
  Disenchanter (Off, When It Pays, Always) writes the old
  `disenchantGreens` and `disenchantAnyPrice`, only the ones that change.
  No saved key changed name.
- The lists and pickers are the old page's own, drawn by `OnePages.copy`,
  a copy of SettingsUI with its own `controls`. SettingsUI's Sync
  functions, asked by name (a list's own clicks, /bbutler), draw the copy
  too. `RestockList` and `RuleOrderUI` are copied the same way:
  RestockList reads `self.settings`, and the order board's rows answer to
  `board.owner`.
- A list that grows moves the rows under it down (`Flex` in the file: it
  notes where every frame on the page sits once the page is built).
- When: the row's hover says what the picked choice does.
- Tested in `tools/test_onesettings.lua`: each page builds to its last
  row, every old row has a place, the folded and picked rows write their
  keys, a longer list moves the rows under it, and the Order page has its
  own board. The fake game's frames now answer `GetChildren`.

### The old pages out (step 5, 2026-12-04)

The old Settings window and its pages are gone: `UI/SettingsPages.lua`
(and its TOC line) and the page code in `UI/Settings.lua`. What stays in
`UI/Settings.lua`: `SETTING_KEYS`, `RestoreDefaults` (the "Butler
Settings:" Set Default on All Addons, Panels), the Window Locations
helpers, the list helpers and Sync functions that `OnePages.copy` draws
with (`CharacterPicker` through `SyncLists`), the game's AddOns options
entry, the slash commands, `WriteShared` and the Join.

- `SettingsUI:Show(pageKey)` opens the one window on Butler's pages, on
  the page named (`order`, `keep`) when there is one. `Hide`,
  `IsShown`, `Toggle` and `ShowAllAddons` ask the one window, and
  `Refresh` calls `OneSettings:Refresh()`.
- Settings is no longer a Butler tab window. The tab strip's Settings tab
  (`ButlerTabs:Open("settings")`) opens the one window, keeps the tab
  showing lit, and shows Your Bags when the one window would be empty.
  The Order button on the bags opens `SettingsUI:Show("order")`.
- `Widgets.FitStepper` (the bag and bank size steppers) moved from the old
  pages into `UI/Widgets.lua`.
- `UI/OneSettings.lua` is FILE_VERSION 3: `Window:Open` shows the window
  before it picks the addon and page. Butler's lists skip a hidden
  window, so on the first open they were drawn empty until the next
  change (guarded in `tools/test_keepacross.lua`). Version 2 moved Sister
  Addons to All Addons, What's New, and added `OneSettings:Refresh()`.
- Set Default still leaves `kindRules` and `bankAltKinds` alone, as the
  old pages did.
- Tests reach rows through `env.SettingsRows`, `env.SettingsControl`,
  `env.SettingsFind` (a chip or button by its words) and
  `env.ListControls` (the copy's list controls) in `tools/testenv.lua`.
  `tools/test_settingsscroll.lua` went with the old window.
- Long names on Characters That Get Them (2026-12-05): the professions,
  and the level and class on Mail Upgrades to Alts, sit beside the name
  when both fit, else on a second line under it, wrapped
  (`SettingsUI.PlaceDetail`). Before, they sat at the row's right end and a
  long name was drawn over them. Guarded in `tools/test_longnames.lua`.
- The window belongs to the copy of `UI/OneSettings.lua` that draws it,
  which can be another addon's. `UI/SettingsOnePages.lua` asks
  `DrawnWindow()` (`OneSettings.Drawer().api.Window`), never its own
  Window, and `FitScroll(kit)` grows the scroll with a list and keeps it
  where it was (Discord, 2026-12-05).

## Fewer extra lines on six screens (2026-12-04)

The owner approved these from mockups on 2026-12-04 and asked for them built.

- Bags: the foot reads `Free: N`, `Gold:` and `All Characters:` (labels
  muted, values bright; the free count keeps its warning color). Bag group
  heads say `Free: N`. The Alt + right-click line is the last line of a
  bag item's hover (`BagWindow:AddAltHint`), not a line under the bags.
  `Move to Bank` is in Title Case everywhere it shows.
- Bank: `Empty Slots` in Title Case; `Free: N` by the bag slots, on the
  empty group and in bag slot hovers.
- Right Now: a step's second line keeps one fact (`Worth:`, `Cost:`,
  `Free:`). Extra words go in the step's `hover` field, shown by `UI:Enter`.
  The bank step has no second line.
- Set Up Butler (`UI/QuickSetup.lua`): one-sentence intro, Title Case
  column names with the old grey lines on their hovers, switches
  (`Vendors:`, `Mailboxes:`, `The Bank:`, `Slim Bar:`), the Settings line on
  Later's hover. A column's line shows only "Blackthornes Tradeskills isn't
  loaded."
- Keep in Your Bags (`UI/RestockList.lua`): the "This character" note is
  gone; the section name's hover says "For this character only."
- Mail picker: `Last Mailed` and `Your Characters`. Rule Order: Title Case
  headings one size up, no Change the Order heading or help; the help is on
  Your Order's hover and the buttons sit at the top of the second column.

## The Polestar tab (2026-12-05)

The owner asked for it and said build it (2026-12-05). `Logic/Polestar.lua`
is the same file in all five addons (FILE_VERSION 1); a fix to one belongs
in all.

- Settings: All Addons > Every Arrow > "Arrow:" (deDE "Pfeil:") replaced
  "Use TomTom:". It lists Blackthornes and whichever of TomTom and Polestar
  are installed, and is hidden when neither is. Saved as `arrowBy`
  ("ours", "tomtom", "polestar"; shared through `UI/SharedChoices.lua`,
  written by each addon's WriteShared through `ns.Polestar:SetBy`). Unset
  keeps the old rule: TomTom when installed and `useTomTom` is not false.
  Polestar is never picked by default. `useTomTom` stays (never rename) and
  in step: `TomTomLink.IsOn` reads `arrowBy` once it is set, and
  `TomTom:SetOn` (the slash command) moves `arrowBy` too.
- With Polestar picked, each arrow driver calls `ns.Polestar:Take(state)`
  in place of `ns.TomTom:Take(state)` (same returns: shown, put away) and
  `ns.Polestar:Clear()` in place of `ns.TomTom:Clear()`. The place goes to
  one shared "Blackthornes" tab in Polestar's guide panel, one `goto` step
  per addon's place, newest first. Polestar plans the trip, draws its own
  arrow, and follows our tab only while it is the open tab.
- The arrow state skips our trip while Polestar wants the place
  (`ns.Polestar.Wants(target)` before `ns.Travel:Use`), so our step box,
  world map line and minimap trail stay away. `UI/TravelMap.lua` and
  `Logic/Travel.lua` did not change.
- Put away: the player closing our tab forgets the arrow (seen through
  `Polestar.Engine.TabIds()`). Our arrow put away (X, arrival, a newer
  Blackthornes arrow, a dungeon) takes its step out; the last step out
  closes the tab. A tab Polestar will not open (six tabs, logging in)
  leaves our pill and trip, and is asked again after 10 seconds.
- Polestar calls (GPL, nothing copied, all inside a pcall):
  `Polestar.Lookup.RegisterPlanner("blackthornes", build)`,
  `Polestar.Lookup.Guide("blackthornes", "1")` (opens tab
  `lookup/blackthornes/1`), `Polestar.API.ReplaceSteps` (API.version 1;
  another version counts as not installed), and `Polestar.Engine.TabIds`,
  `GetTabs`, `CloseTab`. Step coordinates are 0 to 100.
- The five copies share `_G.BlackthornesPolestar` (sources by addon folder
  name, `putAway`, `open`); the highest FILE_VERSION's functions run it.
- Read against Polestar 0.4.3.1. Tested with a fake Polestar in
  `tools/test_polestar.lua` (the same file in all five).
- Each place gets its own step key (FILE_VERSION 2, 2026-12-15). Polestar
  knows a step by its goals' verbs and ids: a goto's `location`, else its
  map. With the map alone, every place in one zone was the same step, so a
  place reached left the next one there checked off at once (Take Me There
  showed Polestar's check mark and 100%). `Board.Offer` names each new
  place (`source.place`: key, `time()`, count) and `Board.Steps` passes it
  as the goal's `location`. Read against Polestar 0.5.0.2
  (`Own.stepParts`, `Engine.ReplaceSteps` in Core/Engine.lua). Farmer's own
  Goals, Grind and Route tabs still key their gotos by map.
- On arrival with TomTom's arrow or Polestar up, only the once-a-second
  driver draws our hidden pill, so `ArrowUI.ARRIVED_GAP` (2.5 s) is how
  far apart two draws may be and still count as one stay; at 1 s the
  arrow never put itself away. Polestar picked but not loaded falls back
  to the old rule in `TomTomLink.IsOn` too, as the Arrow row shows it
  (both 2026-12-06, `tools/test_arrowaway.lua`).

No doubled minimap line (the owner, 2026-12-08): while `arrowBy` is "polestar", `UI/TravelTrail.lua` (shared) lays no trail dots (`TravelTrail.PolestarGuides`), since Polestar draws its own minimap line. Another pick brings them back. Tested in `tools/test_travelcorpse.lua`.

## The glass look with Blackthornes UI (2026-12-10)

Blackthornes UI is the sixth addon (its own repo): a glass bar along the
top of the screen and its own auction house. When it is loaded, or on and
loadable (it loads after the five), this addon draws in its smoked glass
look. Without it, nothing changes. The owner asked for this to be easy to
undo. It merged to main on his word (2026-12-11); to take it out, revert
that merge in each of the five.

- Round See-Through buttons (Farmer's `SeeThrough.Round`, Tradeskills'
  `GoldGoalUI.MakeRound`; the owner, 2026-12-10) turn into glass gems
  (`Glass.RestyleRound`): a grey disc in a thin ring, with a small ring
  whose left half is the house gold. A no-op in an addon without one.
- `UI/GlassLook.lua` (FILE_VERSION 9, the same in all five) loads right
  after `UI/HouseKit.lua`. `Glass.On()` decides once
  per session, the first time it is asked after the saved data loads. The
  player's pick of the Blizzard window style wins over glass.
- It works like `UI/BlizzardLook.lua`: it changes `Theme.colors` in place
  to the glass values (each with its own alpha, which `Theme.Unpack`
  multiplies into the caller's) and wraps the house pieces (`Titanforged`
  `Dress`, `Reach`, `Opened`, `StartGlint`; `Theme` `PaintPlate`,
  `PlateSheen`, `SetHalo`, `Recess`,
  `Fill`; `Widgets` `CreateTabStrip`; later `SharedWindow.AddSwap` and
  `FoldWindow.Add`).
  Each wrapper asks `Glass.On()` as it runs, so with the look off the house
  function runs as before.
- A window or panel on its own on the screen (parented to UIParent) gets
  its glass body when its flat `window` fill is made. The fill stays in the
  house code but paints nothing; its alpha and shown state go to the body
  (`Glass.Follow`), so Kills & Loot's See-Through still fades it. Its square
  `Theme.Border` lines go out. Panel gems (`Widgets.CreatePanelGems`) and
  Farmer's lock gem turn into glass gems.
- See-through palette keys (rows, hovers, borders, button faces) are mixed
  toward the glass body's middle with a raised alpha (`Tint`), so house code
  that paints a key's red, green and blue solid gets a dark grey, never
  solid white.
- Buttons are Bronze Plate in glass (the owner, 2026-12-10; follow the Bronze Plate pattern): a solid
  face, lighter at the top, smoked glass for plain buttons and bronze for
  the main one and for anything painted "on" through `PaintPlate` (a
  switch, a picked chip), lit under the mouse, a step darker held
  (`Glass.COLORS` `plateTop`, `plateBottom`, `bronze*`, laid over the same
  palette keys). The house paints the edges and the gold words with their
  black shadow (`plateShadow`). Never solid gold with dark words. Picked
  pick bar segments call `Glass.PaintPicked`.
- Below the bar (2026-12-10: the Your Run card sat over it): a window or
  panel on its own (any `Theme.Fill` on a frame parented to UIParent, and
  `Titanforged:Dress`) goes through `Glass.KeepBelowBar`. It adds
  `Glass.BarDrop(frame)` (how far Blackthornes UI's `BlackthornesUIBar`
  reaches down, plus `BAR_GAP`, 0 while it is hidden) to the top of the
  frame's clamp insets, now and on each show, keeping the house's own
  insets (it wraps the frame's `SetClampRectInsets`). Only frames clamped
  to the screen are held; anchors and saved spots are untouched.
  The frame's `GetClampRectInsets` answers the house's own insets, the
  ones `SetClampRectInsets` takes, and what the house asked for is kept on
  the frame (`frame.glassBelowBar`), shared by the five copies, so a frame
  two of them keep counts the bar once (FILE_VERSION 5, 2026-12-10).
  Before, it answered the game's insets with the bar in them, and Butler's
  tabs (`ButlerTabs:HoldTabsOnScreen` reads the one window's insets,
  `LetTabsGo` sets them back) added the bar once more on every visit:
  after seven the one window stopped a third of the way down the screen.
  Tested in `tools/test_glasslook.lua` (section 8b).
- The bar built after a panel (FILE_VERSION 6, 2026-12-12): a panel open
  at login (Kills & Loot, Goblin Gold) is built and shown before
  Blackthornes UI builds its bar, because that addon loads after the
  five. Read only as a frame showed, the bar was never counted for such a
  panel until it was closed and opened again. Each copy now keeps its
  frames in a weak list. `Glass.BarCame` runs once on
  `PLAYER_ENTERING_WORLD` (`Glass.barWatcher`): it hooks the bar's OnShow,
  OnHide and OnSizeChanged (`Glass.WatchBar`) and holds every kept frame
  again (`Glass.BarMoved`, which does nothing while the bar is where it
  was). Nothing is hooked without the glass look. The watcher is its own
  frame, as the file's `ADDON_LOADED` one is, because `ns.RegisterEvent`
  takes different arguments in the five addons.
- The bar moved (FILE_VERSION 7, 2026-12-14): Blackthornes UI's Unlock
  Bar lets the player drag the bar anywhere and leave it there. Only a bar
  whose top is at the screen's top (within `Glass.BAR_TOP_SLACK`, 2 units)
  counts in `Glass.BarDrop`: one left lower down holds no window under it.
  A drag fires no OnSizeChanged, so `Glass.WatchBar` also hears the bar's
  SetPoint (`hooksecurefunc`; Blackthornes UI sets it again at each drop),
  reads it then and once more on the next frame, and `BarAt` counts the
  bar's top too. Tested in `tools/test_glasslook.lua` (Unlock Bar section).
- In a fight (FILE_VERSION 8, 2026-12-15, from the speed and save
  check): a window holding a secure button (Pets' Feed button and Pet
  Strip, Butler's Bags, Farmer's fishing bars) is protected, and the game
  blocks an addon changing it in a fight. The bar can move in a fight
  (Blackthornes UI fits it again on UNIT_AURA), so `Glass.BarMoved`, a
  kept frame's OnShow and the house's own `SetClampRectInsets` skip a
  frame whose `IsProtected` answers true while `InCombatLockdown` does,
  and keep it in a weak list. `Glass.fightWatcher` (its own frame)
  listens for PLAYER_REGEN_ENABLED only while something waits;
  `Glass.FightOver` then holds each one below the bar as it is. A frame
  that isn't protected follows at once, as before. Tested in
  `tools/test_glasslook.lua` (in a fight). Not seen in game: whether
  Forever blocks SetClampRectInsets on a protected frame at all.
- The gems sit inside the window's top right corner (close at `GEM_X` in,
  middle at `GEM_Y` down; fold and swap left of it), where the house frame
  has them on its rim (2026-12-10: they sat over Butler's Bags button and
  Equipment's Settings tab). A window with a button or tab up there asks
  `Glass.GemRoom(frame)`: how far in from the right edge a button beside
  the gems starts, clear of all three plus `BESIDE_GAP`; 0 with the look
  off. Butler's Bags (`UI:PlaceBagsButton`) moves up beside the gems, in
  line with them, as mockup 11's Scan button sits; inside the one window
  the gems are put away, so `ButlerTabs` Bare calls `window:OnBare(bare)`
  and Bags goes back to the header row. Equipment's tab bar (`Gear:Lay`)
  stops its tabs `GemRoom` short of the right edge. Tradeskills' Scan
  Auctions (`UI:PlaceScanButton`) starts at least `GemRoom` in, at `GEM_Y`.
- A hanging tab strip's picked tab (2026-12-10: Your Bags looked
  see-through): the house paints it `header`, a faint tint meant to lie on
  a window, but a hanging tab is out over the world. `Glass.PaintTabs`
  runs after each `Select` and gives it the `window` glass the tabs at rest
  have, with a gold tint brighter at the top. Tabs inside a window keep the
  house paint.
- Corner, shadow and gem pictures are read from Blackthornes UI's own
  `Media` folder by path (`corner_fill`, `corner_edge10`, `shadow_corner`,
  `disc`, `ring`, `close_x`, `cross`). Without them the frame falls back to
  square corners and no shadow.
- The close gem (the owner's pick, 2026-12-10): a bold X from Blackthornes
  UI's `close_x` picture, drawn at `Glass.CLOSE_MARK` (0.66) of the gem so
  it spans 46% of it, on a calm red (`closeFill` 168, 62, 54 at 0.92) with
  no edge at rest and a gold edge under the mouse. With an older
  Blackthornes UI that has no `close_x`, its `cross` is drawn at 1.05 of
  the gem instead. Blackthornes UI's own close gem matches.
- The new look (2026-12-15, FILE_VERSION 9, with Blackthornes UI's new
  kit): buttons are square Bronze Plate in a thin gold edge with a bevel
  lit from above. `PaintPlate` gives a plain face a step lighter under the
  mouse and sinks it while held (darker at the top); the `PlateSheen` is
  the bevel's light line (warm on the main button); the
  `Widgets.CreateButton` wrap adds a dark line along the foot
  (`glassBevel`, faded with the face) and `Glass.OwnEdges` takes over the
  edges' `SetColorTexture`, so whenever the house paints them they come
  out gold at rest, brighter under the mouse (as far as the house's
  hover has got, `Motion:Value`), bronze's own round a bronze face and
  faded on a button that can't be pressed. A danger button, one waiting
  for its second click, one with an outline and one with a face of its
  own keep the house's edges. The `Widgets.CreateSwitch` wrap
  (`Glass.Switch`) puts out the pill and draws a groove with a diamond
  knob (Blackthornes UI's `knob_off` and `knob_on`), gold up to the knob
  when on; the house still moves the knob and says when it changes. With
  an older Blackthornes UI that has no knob art the house switch stays.
  The switch keeps Blackthornes UI's proportions: the groove a third of
  the track's height (a shade fading down inside its top), the gold a
  fifth, the diamond's art four thirds.
- A button that can't be pressed (the house's `disabled` or the game's
  `IsEnabled`, `Glass.Off`) fades its face, edge, top light line and gold
  words together to `Glass.DIM` (0.42), as Blackthornes UI's: `PaintPlate` keeps the
  main one bronze (`glassBronze` on the face), `Glass.DimWords` takes
  over the label's `SetTextColor` (the house would grey it), and the
  game's own Disable and Enable repaint through `Glass.Repaint`.
- The gems, with Blackthornes UI's `gem_light` and `gem_shine` art: a
  disc in the rim's color with the light in its body over it, a light
  inside the top, round the red one a thin dark ring two pixels out, and
  round a glass one its ring, two pixels wide, just outside it. Gems sit
  `Glass.GEM_GAP` (S(16)) apart, as the mockups', and `Glass.GemRoom`
  follows it.
  Without that art the disc is one flat color, as before.
- No new player words. No saved keys.
- Tested in `tools/test_glasslook.lua` (the same in all five): without
  Blackthornes UI nothing changes; loaded or loadable turns glass on; off,
  not loadable or missing leaves it off; the Blizzard style wins; the
  choice is read once; buttons are Bronze Plate; frames on their own keep
  below the bar; the picked hanging tab is solid; `GemRoom` clears all
  three gems. `tools/test_glassbags.lua` checks Bags beside the gems, back
  in the header inside the one window, and as before without glass. Equipment's
  `tools/test_glasssettings.lua` checks its Settings tab.

## Saved data let go of (2026-12-15)

The speed and save check found Butler's per-character tables never shrank.
Nothing is pruned by guess: a character not seen for months may be on
another realm or just resting. What goes:

- At login, gold notes (`goldSent`, `Funds:TrimSent`) and alt upgrade
  notes (`upgradeMailed`, `Verdicts:TrimMailed`) past 30 days, which no
  code reads any more (unclaimed mail went back).
- On the player's Forget Character on Tradeskills' Characters tab:
  Tradeskills calls `_G.BlackthornesButler.Jobs:ForgetCharacter(guid)` (in
  a pcall, `Recipes:TellButlerForgot`), which drops that GUID's
  `myCharacters`, `bankCopies`, `sentToDisenchant`,
  `classTrainingData.characters` and `.learned`, its `goldSent`, its
  `goldGoalsData.characters` note (Gold Goals' All Characters) and every
  `restockAsks` entry to or from it (2026-12-17: nothing else lets an ask
  go, so a holder kept mailing a character that was gone). Skipped
  spells and settings kept by name stay. It refuses the character playing,
  and does nothing while `UnitGUID("player")` won't read. Keep the name and
  `(self, guid)` shape: Tradeskills calls it.
- Clear Items lets go of gold notes under the GUID as well as the name.

Without Tradeskills there is no Forget yet; the tables are small.
Tested in `tools/test_savecleanup.lua`.


## Key Bindings sections (2026-12-16)

The game's Key Bindings page (a retail engine) makes one titled section per
binding `category`, titled with `_G[category]`, and draws a `header="..."`
line as a blank spacer, never as words. So with every addon on
`category="ADDONS"`, five rows read "Open or close the window" with no name
over them (a player's report). Each Blackthornes addon's Bindings.xml now puts
every key in `category="BINDING_CATEGORY_BLACKTHORNESBUTLER"`, with no `header`, and the
Lua sets `_G.BINDING_CATEGORY_BLACKTHORNESBUTLER` to the addon's name beside
`BINDING_HEADER_BLACKTHORNESBUTLER` (kept). A new key takes the same category.
`tools/test_keysections.lua` builds the page as the client does and checks
it. The same in all five addons; Blackthornes UI has no keys.

## Stays shut after a close on leaving (2026-12-17)

A player's video: the one window up on Butler, a vendor opened, Tradeskills
("Open By Itself At: Vendors") turned the window to itself, and when the
vendor closed the window came back on Butler. `SharedWindow.Left` kept
"go back to Butler" and Tradeskills' close came after it, so the go-back
ran anyway. Now any close that is not an addon's own close on leaving
(`Close(true)`) counts up `hub.closes`, and the go-back does nothing when
the count moved since `Left`. `UI/SharedWindow.lua` FILE_VERSION 20, the
same in all five; section 19 of `tools/test_sharedwindow.lua`. In
Tradeskills, `UI:OpenWithShop` also leaves the one window alone when it is
already up (`tools/test_stayclosed.lua`).

## Glass as the default look (2026-12-17)

The owner approved the mockups and the new words. Shared files copied as they are from Tradeskills' main: `UI/GlassLook.lua` FILE_VERSION 12, `UI/OneSettings.lua` FILE_VERSION 6, `UI/SharedChoices.lua` (a `glass` look kind) and `Media/Glass` (cut corner art and coins included). Never change them here alone.

- **Window Style** is Glass (`"glass"`, the default for a new save), Gold Frame (`"titanforged"`) or Game (`"blizzard"`). A saved pick is never changed. Every old save sees the shared one-time card once (Try Glass / Keep My Look); new players start in Glass. Colors shows only with Gold Frame (the shared file).
- **Butler's own parts** live in `UI/ButlerGlass.lua` (after `UI/GlassLook.lua` in the TOC; every function does nothing outside glass) and `UI/ButlerTabs.lua`:
  - The Butler, Bags and Bank windows name themselves in gold beside the small emblem (`ButlerTabs.DressOptions`, the shared `nameBeside`). The tabs run along the top row past the name (`ButlerTabs.Clear`, `TOP_Y`), Settings last, clear of the Bags button (`UI:TopRightRoom`) and the gems (`Glass.GemRoom`). The window grows by `ButlerTabs.TOP_BAND` (`ButlerTabs.Band()`); the Bags window's `BagWindow:Height()` counts it for the grip. Docked in the one window the tabs sit at `DOCKED_X`.
  - Money: `Items.GlassCoins` (coin pictures, coins of nothing left out, nothing is "0" and a copper coin). Chat lines keep the coin pictures, as the other addons' chat lines do (2026-12-21, `tools/test_chatcoins.lua`).
  - Headings are Title Case one size up (`HeadWords`, `HeadingSize`) with the family's open and shut mark (`HouseKit.FoldMark`). Item Type words are Title Case (`BagView.TypeWord`).
  - Slots get four 1 px lines inside the square (`SlotEdge`): rarity color from green up, else `border`. Bags' filter buttons are Bronze Plate (`Chip`). The grip sits inside the corner (`InnerGrip`) and the foot keeps `FOOT_ROOM` clear. Gold Goals rows are `GLASS_EXTRA` (4) taller. Set Up Butler drops its line under the name for a gold line under the top row.
  - Shared with the other addons and changed here first: `UI/TravelCard.lua` (the step box's glass body, the close gem inside its corner, the step line "Step 2 of 4, about 6 minutes" with the keys "about 1 minute", "about %d minutes", "%s, %s") and `UI/WayArrow.lua` (the pill's glass body; "arrived" and "faint copy" tint its rim). Copy both to the others word for word.
- **Tests:** `tools/test_butlerglass.lua` (Butler's parts), `tools/test_glassdefault.lua` (the card and Window Style). `tools/testenv.lua` sets Gold Frame and keeps the card shut, so other suites test the house look.

## Big files map (moved from CLAUDE.md, 2026-12-17)

Reading a huge file whole runs the session out of room. Sizes are
from 2026-11-16 and only grow. Find more with `find . -name '*.lua' | xargs wc -lc | sort -n`.

- Never read a file below whole. Use `grep -n` to find the spot, then read
  about 150 lines at a time (Read with `offset` and `limit`).
- Never read data tables or locale files whole. Grep them for one key.
- CLAUDE.md is big too. Grep it for a heading, then read that part only.
- Generated files (`Data/`) are written by their `tools/` script. Never edit
  them by hand, and never open them to see what they hold.

Data tables (generated, grep only): `Data/ForeverItems.lua` 1467 lines, 159 KB; `Data/ClassSpells.lua` 1538 lines, 87 KB.

Locale (grep one key, never read): `Locale/ruRU` 1151 lines, 112 KB; `frFR`, `deDE`, `esES`, `zhCN` are each about 1197 lines, 84 to 89 KB.

Code:
- `UI/MainWindow.lua` 2918 lines, 120 KB: the Butler window and its groups.
- `UI/Widgets.lua` 2082 lines, 77 KB: shared widgets.
- `Logic/Verdicts.lua` 2134 lines, 92 KB: the rules that decide each item.
- `Logic/Jobs.lua` 1512 lines, 62 KB: jobs on other characters.
- `UI/Settings.lua` about 1370 lines: saved keys, Set Default, the lists the one Settings window draws, slash commands. `UI/SettingsOnePages.lua`: Butler's pages in the one Settings window.
- `UI/BagWindow.lua` 1654 lines, 62 KB: the Bags window.
- `Logic/ClassTraining.lua` 1041 lines, 42 KB: class training.
- `Logic/Errands.lua` 914 lines, 38 KB: mailbox and bank errands.

Over 800 lines, same rule: `UI/WhatsNew.lua`, `UI/SharedWindow.lua`, `UI/SettingsOnePages.lua`, `Logic/Travel.lua`.

The same file lives in several addons: `Logic/Polestar.lua` (FILE_VERSION 2, the Blackthornes tab in Polestar; see "The Polestar tab (2026-12-05)" in Docs/claude-notes.md), `UI/SharedWindow.lua`, `UI/OneSettings.lua` (FILE_VERSION 4, see "One Settings window (2026-12-04)" in Docs/claude-notes.md), `UI/WhatsNew.lua`, `Logic/Travel.lua`, `Logic/ClassTraining.lua`, `UI/TooltipBlock.lua` (not Pets), `UI/GlassLook.lua` (FILE_VERSION 9, see "The glass look with Blackthornes UI (2026-12-10)" in Docs/claude-notes.md). A fix to one belongs in all.

## Settings polish in glass (2026-12-17)

GlassLook FILE_VERSION 14 and OneSettings FILE_VERSION 7, the same in all
five addons, from the approved glass mockups:

- The Settings window's three columns are wells of their own (`wellDeep`,
  a color only the glass look has, added by `Glass.Apply`). Rows are a
  shade lighter than the well; a picked row has the warm `glassActive`
  fill and its gold edge. A small B (the emblem's `Center` art) sits
  before "Settings", level with the name.
- A pick bar's picked choice has a thin gold line along its foot
  (`Glass.MarkPicked`, wrapped over `CreatePickDropdown`). Hidden when
  greyed out or when nothing is picked.
- The gold line under an open tab is as wide as its words plus
  `Glass.TAB_LINE_PAD` each side (`Glass.LineUnder`). A strip's gliding
  line (`Glass.ShortLine`) blends the gap it takes off from the old tab's
  to the new one's as the slide goes, so a slide never jumps at its start.
- `Glass.EMBLEM` is 20 (was 26), centred on `Glass.GEM_Y`.
- `Glass.TuckGrip` hides every BACKGROUND and BORDER region of a grip, so
  only its dots stay (the grip's `Theme.TopSheen` line read as a dash).
  Words at a window's foot keep `Glass.GripRoom()` clear of the right
  edge (Pets' version text).

## Easier to read glass (2026-12-18)

`UI/GlassLook.lua` FILE_VERSION 17, the same file in all five, with
Blackthornes UI's `UI/Theme.lua` to match. Every word in glass reads at
4.5 to 1 or more against what is behind it; `tools/test_glassread.lua`
holds that (its first part is the same in all five).

- Darker smoke (`bodyMid` 15,16,18), lighter greys (`muted` 190,183,170,
  `dim` 164,158,147, `mutedSeeThrough` 206,199,186), lighter red (`loss`
  255,124,110), a clearer stripe (`glassAlt` 0.06) and a softer picked
  fill (`glassActive` 0.12).
- The row under the mouse is one near-solid shade (`glassHover` and
  `rowHover` 43,44,46 at 0.95). Its gold wash is `Glass.HOVER_WASH` (0.05)
  in glass, 0.10 in the other looks. A picked row gets no hover light.
  A tint drawn under a row's hover is covered while the mouse is on it.
- Poor, rare and epic item names take a lighter shade (`Glass.QUALITY`)
  only on labels made by `Theme.CreateLabel` in glass: `Glass.LiftLabel`
  wraps SetText (color codes, Forever's named link colors `|cnIQ3:`, and
  the grey codes in `Glass.GREY_CODE`) and SetTextColor (the game's poor,
  rare and epic colors). GetText and GetTextColor answer what was given.
  A label made with CreateFontString directly does not lift. Icon rings,
  game tooltips and chat keep the game's colors.

## Clearer glass: word shadows, lit layers, rim light (2026-12-19)

`UI/GlassLook.lua` FILE_VERSION 18, the same file in all five, with
Blackthornes UI's `UI/Glass.lua` to match. Nothing changes without the
glass look. No new file, so `/reload` is enough.

- Every word from `Theme.CreateLabel` gets a soft black shadow 1 px down
  and right (`Glass.WORD_SHADOW` 0.6; the window's name and gold words
  `Glass.WORD_SHADOW_GOLD` 0.7). Words an addon makes its own way (an edit
  box, a hint) take it through `Glass.ShadeWords(label)`, which does
  nothing outside glass.
- Three steps of glass. `Glass.Sink(frame, opts)` sinks a list or well a
  step (`sunk` black 0.27, a soft shadow inside its top, a faint light at
  its foot unless `opts.lip = false`); every `Theme.Recess` and (where it
  exists) `Widgets.CreateScrollList` sinks; a scroll list's well is drawn
  on its parent (`opts.host`; it shows, hides and moves with the list, and
  sits on the list itself while the list is on a window's own glass), so
  words the parent shows over an empty list stay on top. Rows in a sunk scroll list take
  `sunkAlt`, `sunkHover` and `sunkActive` (`Glass.SinkRows`), and the well
  ends at the last row shown (`Glass.FitWell`). `Glass.Raise(frame, opts)`
  lifts a filter row or a heading row a step (`raised` white 0.036, a light
  line on top, a dark one at its foot unless `opts.foot = false`;
  `opts.to` runs it down to a list's top, `opts.rules` puts out the lines it
  stands in for). `Glass.Bands(toolbar, headings, list, rule, tight)` does
  both for a tab. `Glass.RaiseShown` puts a band out and back (a filter row
  that wrapped beside a pane). A tab strip's hairline is put out while a
  band shows right under it (`Glass.TidyRules`).
- The glass between is a shade darker (`bodyUpper` 17,18,21) under a short
  top fade (`Glass.BODY_FADE`, at most a fifth of the window).
- The gold rim lights the glass just inside it (`rimGlow`, `rimGlowSide`,
  `rimGlowFoot`); at a cut corner the two lights meet on the slant.
- Every new piece joins the window's body (`Glass.Follow2`), so See-Through
  fades it with the glass, and the rim light goes out with the rim inside
  the one window. Each walk up a frame's parents stops after 16 steps. A
  frame's own SetScript drops hooks on it, so the top fade and the bands
  hook through `KeepHook`, which hooks again after each SetScript.
- `tools/test_glassread.lua` holds every word at 4.5 to 1 inside a sunk
  list and on a band too, the sunk stripe at 1.14 and the picked row at
  1.2 against both neighbours. `tools/test_glasslook.lua` checks the new
  pieces, their fade and the tab line.
- Here: the wells sink through `Theme.Recess` and the search box shades its words. No heading rows, so no bands.

## Disenchant on Butler Bags (2026-12-20)

The owner picked a Disenchant button on Butler Bags' Disenchant heading
(over a button that opens Tradeskills' Disenchanting page). It is a second
secure button, `BlackthornesButlerBagDisenchant`
(`Disenchanting:BagButton`), sharing the main window's setup (`Ready` in
`Logic/Disenchanting.lua`): the spell, PreClick aiming at
`Disenchanting:Next()`, nothing aimed after. `BagWindow:PlaceDisenchant`
puts it left of the heading's price, like Fill Mail and Move to Bank, only
on Your bags, only in What To Do, and only while the group has items. Its
hover is the "Next: %s." line only. Just before a fight it is hidden, its
aim emptied and handed back to UIParent; after the fight Butler Bags draws
again and it comes back. Never Show, Hide or move it in a fight
(`PlaceDisenchant` returns at once). Tested in
`tools/test_bagdisenchant.lua`.

Placed against the heading since 2026-12-27. It was placed against the
heading's price, a label. The game refuses a secure button placed against a
label or a texture ("Cannot anchor protected frames to regions"), so from
1.41.0 to 1.45.3 every draw with something under Disenchant raised an
error, the button never came up, and the foot and scroll bar were not drawn
after it. `BagWindow.PlaceOnHeading` puts all three heading buttons left of
the price by its width. `tools/testenv.lua` refuses such a place for a
frame that is or holds a secure button, and `check_bug_patterns.py`
(`secure-anchor-region`) looks for the line. The button guards the window
out of a fight, so `BagWindow:SecureClose` asks a square instead while the
button is in there. Asked for in a fight, the button comes when it ends.

## Gem marks (2026-12-21)

One family of marks on every small round gem, the same in all five
addons and in Blackthornes UI. Each mark is a white picture over the whole
gem, drawn on a grid of 24 squares with one stroke (the close X's weight,
3 squares) and round ends, and tinted by the code: the gem's own dark ink
in the house look, the close X's white (`gemMark`) in the glass look.

- **The art** is written by `tools/make_gem_marks.py` (the same file in
  all five) into `Media/Frame/`: `MarkFold` (the fold bar; stood on its
  end with `HouseKit.Upright` it is the plus's upright), `MarkRing` (the
  See-Through ring), `MarkLockOpen` and `MarkLockShut` (Farmer's panel
  lock: one body, keyhole cut clear, the open shackle lifted with its right
  leg free). Blackthornes UI's `tools/make_glass_art.py` draws its own
  copies from the same numbers. Never draw them by hand, and never give an
  old file name a new meaning: a new state gets a new file.
- **Gaps were measured** at the gem's smallest size: the shut shackle's
  hole stays clear down to a gem 14 px across (`LEG` 3.25), and the open
  lock's gap is clear at every size. Change a number there only after
  measuring again.
- **`HouseKit.HasArt(name)`** asks once whether the client has a file. A
  client not restarted since the art came lacks it, and every caller then
  draws the mark it drew before (the plain bar, the padlock of blocks, the
  half that brightens, the one eye). `HouseKit.Mark(button, name, r, g, b)`
  draws a mark or answers nil.
- **State, not the click.** The lock shows how it is now (shut while
  locked). The See-Through button is an empty ring while off and the ring
  with its left half in `accent` (never `accentHi`; dark ink on the gold
  gem, see the next section) while on
  (`HouseKit.SeeMark` and `HouseKit.PaintSee`; the ring is
  `round.seeRing`, never `round.ring`, which is the glass gem's own edge).
- **In glass** (`UI/GlassLook.lua` FILE_VERSION 19 on) every grey gem gets a
  smoky dark disc just under it (`foldBacking`, black at 0.45, 1 px wider
  each side) so it reads over bright ground; the red close gem has none.
  Old See-Through buttons without `seeRing` keep the thin glass ring.
- **Tests:** `tools/test_gemmarks.lua` (with the art, without it, and in
  glass). The test runner shares one Lua state: a suite that stops halfway
  leaves its fakes behind and others fail after it.
- Butler's bag marks (`tools/make_mark_art.py`, `Marks.tga`) are a
  different set; the gem marks' script is `tools/make_gem_marks.py`.

## The next marks in the family (2026-12-21)

Look only: every mark keeps its box, its spot, its clicks and its colors,
unless a line here says otherwise. The art is written by
`tools/make_gem_marks.py` (the same file in all five) into `Media/Frame/`.
Every caller asks `HouseKit.HasArt` and draws the old mark on a client not
restarted since the art came.

- **`ChevronDown`, `ChevronRight`:** an open V at the family's stroke. The
  down one is every drop-down's arrow (`Widgets.CreateDropdown`, 12 across,
  its middle where the four bars' middle was). Sort and trend triangles stay
  triangles.
- **`MarkSwapJoin`, `MarkSwapSplit`:** the swap gem (`UI/SharedWindow.lua`
  FILE_VERSION 21): one window with its rail filled in, two tall windows.
  Their edges are 2 squares, not 3: at 3 the insides close up at the
  smallest size and the pair reads as 00. No corner is more than 8.5 squares
  from the middle: the mark is 22 across, and the glass gem under it only
  16.3.
- **`MarkLockShutSmall`, `MarkLockOpenSmall`:** the padlock with no keyhole,
  for a gem 17 across or less (Farmer's `PanelLock.SMALL`): the gold gem 16
  across, and every glass gem, 16.3 across. `UI/GlassLook.lua` (FILE_VERSION
  20) asks for the padlock again after it sizes the gem.
- **`UpgradeArrow`:** better gear, or a gain. Never use it for a sorted
  column, and never use the sort triangle for a gain.
- **Open and shut** is one mark in all five: the family's bar in gold while
  open, the same bar stood across it while shut (`HouseKit.FoldMark(parent,
  colorKey)`: a 14 across frame with `:SetFolded(folded)`, nil without the
  art). Every heading or row that folds uses it. A side panel's or a strip's
  arrow, which slides something out, is a chevron, not this.
- **A typed "+", "-" or "x" on a button** is drawn by `HouseKit.Sign`, which
  `Widgets.CreateButton` and the search box's clear x call. The label stays
  and holds the spot and color; give it another word and the word shows. So a
  new button still types the sign, and never measures the label for one.
- **`MarkSearch`** is every search box's glass (`HouseKit.SearchArt`), from
  the same numbers as Blackthornes UI's. **`MarkCheck`** marks a picked line
  in the right-click menu (`UI/RowMenu.lua`). A done check in words is the
  travel arrow's `Media/Arrow/Check`, never the game's.
- **`UpgradeBadge`** is `UpgradeArrow` in a dark edge, for an item's icon
  (`HouseKit.UpgradeBadge(texture, colorKey)`; false without the art).
- **See-Through in the gold look:** a button beside the gold lock and fold
  gems is a gold gem too (`HouseKit.SeeMark(round, size, { gem = true })`,
  `HouseKit.LightSee` for the mouse), its ring and half in their dark ink.
  The half reaches a little under the ring so no light line shows between
  them. The glass look draws its own gem and quiets this one
  (`round.seeGem`).
- **Tests:** `tools/test_iconfixes.lua` pins the new pictures, the old names
  and each fallback; `tools/test_gemmarks.lua` the gems.
- The Pick button at the mailbox wears `ChevronDown` in gold. The main
  list's headings and Gold Goals wear `FoldMark` in every look.
- **Bag squares** (`BagWindow.ShowMark`, `BagWindow.OWN_MARKS`) wear Butler's
  own marks through `Marks.Draw(texture, kind, r, g, b)`: quest, better gear,
  mail, vendor, a check for a goal or a craft, and the lock in `accentHi` for
  Keep. The backup swords are still the game's. The bank's shut slots wear
  the same lock in `muted`.
- **Butler's own marks** (`tools/make_mark_art.py`, `Marks.tga`): every cell
  is a filled shape, its parts 4 units of 32 or wider and its cuts about 3
  (one pixel at 12 across on a small screen). Before, some were thin
  outlines. The cells, their order, colors and sizes are the same; `check`, cell 14,
  came after. The coin's
  line is thinner than the other cuts: a wide one made a target of it. The
  upgrade cell is the family's `UpgradeArrow`.
  `tools/test_marks.lua` counts each cell's white pixels.

## Butler review upgrades (2026-12-22)

The owner picked all of these from mockups.

- **Butler Bank's Take N From Bank** (`BankWindow:UpdateTake`) is on the
  window whenever `Errands:WantedCount` is above none, however the bank is
  grouped. Glass: top right, in line with the gems. The other looks have the
  search and Group By there, so it sits at the foot, left of Game Bank, and
  the bag slots shrink for it (`takeFoot`).
- **Restock takes from the bank:** at the bank a low line's button is Take N
  (`Restock.RowAction`, `Errands:TakeCount`). `Errands:CountSlots` picks
  whole stacks, smallest first, and splits the rest off one more
  (`step.take`, `KeepHere:Split`, into `Errands.RoomFor`'s place), so it brings out exactly what is short.
  At the bank the rows count what it holds now (`Errands:BankTotals`, one read for all of them).
- **Butler Bags:** the search box names the tab it looks in
  (`BagWindow.SearchHint`), a search with no match says so on Bank and
  Everyone, and in glass Group By sits beside the search so the filter
  buttons have a row to themselves. The other looks keep Sort there.
- **Right Now** wears the list's coin, letter and bank marks
  (`UI.NowMark`), dim while a step waits. Its bank button says Move to Bank;
  off the card it says how many (`UI:PlaceErrands`).
- **Bags Full** says Pick Up: and Throw Away:, and its height follows its
  words (`Swap:SetSay`).
- Buttons and list headings are in Title Case.

## Speed and memory cuts (2026-12-22)

- `Data/ForeverItems.lua` keeps vendor prices as text, 256 item IDs to a
  line, and reads a line when one of its items is asked for.
  `Data/ClassSpells.lua` makes a class's list when that class is asked for.
  Look one up (`SELL[itemID]`, `CLASS_SPELLS[class]`); `pairs()` finds only
  what was asked for before (`SELL_COUNT` is the number of prices). Both are
  written by their `tools/` scripts. Equipment's `ClassSpells.lua` is still
  the plain table; `Logic/ClassTraining.lua` is the same in both and reads
  either.
- `Bags.ReadSlot(bag, slot, old)` hands `old` back when nothing in its key
  changed, so a read of the bags makes new tables for changed slots only.
- `BagWindow:Paint` leaves a square alone while it would show the same
  thing (`drawn`). Anything new a square shows must join that comparison.
  A square's OnShow forgets it (`DrawAgain`).
- Measured in the fake game, 80 items: 5.25 MB before any window opens,
  now 4.62; a loot with Butler Bags open 1.85 ms, now 1.55, and 4 calls to
  the game's square functions, not 400; a bag event that changed nothing
  0.32 ms, now 0.20, and 73 KB of throwaway memory, not 160.

## Fewer asks and lighter reads (2026-12-25)

- Tradeskills weighs prices and queues for each `Butler:Advise` and
  `CraftFor`, and that is most of the time a Butler window takes to open.
  `Sisters:Ask("ts", entry)` and `Sisters:CraftFor(id, carried, entry)` use
  an answer again for `Sisters.SOON` (1 second), while `Verdicts.version`
  and `forgot` stand and as many are carried. Only an entry
  `Verdicts:Judge` has given a `judgeKey` gets this; anything else is asked
  plainly. A verdict still waiting on the client drops its answer
  (`AskAgain`).
- `Sisters:CraftWants(entry)` is all the bag window's marks need from
  Tradeskills. It is remembered from the verdict's own answer for as long as
  the verdicts stand.
- An entry in `Bags.slots` never changes; a slot that changed gets a new
  one. So `judgeKey`, `judgeCount` and `marksKey` are kept on it.
- `Verdicts:Groups` sorts numbers, not entries, and `groupCache.rowOf` holds
  each entry's row (`Verdicts:KeptRow`).
- `BagWindow` puts a square in place only when its size or spot changes
  (`placed`, forgotten by `DrawAgain` with `drawn`).
- `Jobs:Lines` asks for the spells to train now only
  (`Jobs:TrainingLines(true)`); the other characters are looked up once a
  draw, for Later.
- `Logic/ClassTraining.lua` (the same in Equipment) keeps another
  character's realm and side for the session once both are known
  (`keptSides`). A missing or half answer is asked for again.
- `Restock:AsksHere` reads everyone's counts only when there is an ask.
- `Data/QuestItems.lua` and all of `Data/ClassSpells.lua` are text read when
  asked for, written by their `tools/` scripts.
- `Items.INSTANT` and `Items.NUM_SLOTS` are the call lists asked for most.
  A list written inside a call that runs for every item is thrown away each
  time.

## Mail Upgrades Within (2026-12-23)

A player asked: a level 30 piece was mailed to a level 5 alt. Settings has
"Mail Upgrades Within:" under "Mail Upgrades to Alts:": 5 Levels, 10
Levels, 20 Levels or Any Level. Saved as `altUpgradeReach` (5, 10, 20 or
"any", account wide, never rename it). Everyone starts on 10; anything it
can't read counts as 10.

- `KeptAltUpgrade` says Keep ("Kept until NAME is level N") while the alt
  is more than that many levels under what the piece needs
  (`Verdicts:LevelsShort`). Gear with no level need always goes. A level
  nobody knows gives "Kept until NAME logs in".
- The alt's level is Equipment's `alt.have`; an older Equipment sends
  none, and then Butler's own gold goals record answers, if it has one.
- **Held gear is never sold, broken down, auctioned or thrown away.** Its
  verdict is "keep", and its `extra` and its row carry `heldFor` (the
  alt's name). Anything new that sells or throws away by itself must go by
  the verdict, or skip what has `heldFor`. Always Sell and the player's
  other own marks still win.
- Only as many copies as the alt wears are held (`extra.count`), as with
  mailed upgrades; the rest get their own verdicts. Both are
  counted for each version and alt, so while both are in the bags a
  better version is never sold because a weaker one came first. `upgradeMailed[itemID]` keeps the alts mailed
  before the last one in `others` (never rename it).
  Held ones have a row of their own beside copies kept for other reasons.
- Equipment asks `Verdicts:PickAlt(alts, itemID)` when a piece helps more
  than one alt (`{ { key, gain, level, have } }`, best first): the first one
  within the limit, else the closest. It skips the one playing and anyone
  held back from the item, and answers nil while upgrades aren't mailed.
- Tradeskills asks `Verdicts:HeldForAlt(itemID, bag, slot)` for its Sell
  list: how many copies to hold, why, and for whom; nil for none.

Each piece is still judged once per change, with no new timer or bag scan.
Any mix of older and newer Equipment and Tradeskills works; an older
Tradeskills may still list held gear. Tested in
`tools/test_upgradelevels.lua`.

## Sell Common Gear Drops (2026-12-23)

"Sell Common Gear Drops:" on the Errands page (`sellCommonDrops`, account
wide, off to start, never rename it): common (white) armor and weapons this
character looted go under Sell as "Common drop". The player still clicks
Sell. The rule is `commonDrops`, after `bankAlt` and before `sellBelow`, so
every keep and every pick of the player's wins.

- **What counts as a drop** (`Logic/Drops.lua`): an item doesn't say where
  it came from, so the chat line does. Only "You receive loot"
  (`LOOT_ITEM_SELF`, `_MULTIPLE`) counts, with a loot window open or shut
  for at most 3 seconds, and never at a vendor, at a mailbox or just after a quest
  reward. A line that can't be read, or isn't clearly loot, counts nothing.
  Loot won on a roll after the window shut is missed for that reason.
- **The count** is `BlackthornesButlerCharDB.commonDrops[itemID] = { n, has }`
  (each character, never rename them): `n` drops, and `has` copies in all in
  the bags at the last look, so copies that left while Butler wasn't loaded
  come off at the next login. A new item is added only while the switch is on.
  Copies that leave the bags come off it first, whatever took them, also
  while the switch is off. So a copy the player had, bought or made is never
  sold for being a drop. When in doubt the count is too low.
  `Drops:Count(itemID)` is the number to ask; it reads the bags themselves
  (once a frame), as `Bags:Carried` is old while Butler's window is shut.
  The bags are also read as a loot window opens, so a new drop is told from
  the player's own copies of it.
- **At the auction house** copies that leave don't come off the count: they
  were listed, and Tradeskills lists only what Butler doesn't sell. Without
  this, listing one's own copy had the drop listed next. One put on there
  does come off. Any other visit, or loot, ends this too, as Forever can
  leave out the close event.
- **Kept answers.** Other gear going on or a level drops the answers for
  followed items (`Drops:JudgeAgain`), as a drop can be an upgrade now.
- **Judged by Equipment.** Only `noUse == true` lets the rule sell, and only
  while `Equipment.Butler.SAYS_NO_USE` is true (`Verdicts.CanJudgeDrops`).
  Never read a missing `upgrade`, or `sell`, as no use: `sell` follows
  Equipment's own Sell Coins setting. No answer yet is Look at it, asked
  again every 2 seconds while someone looks, 4 times at most, then the usual
  rules take it. The same while Equipment says `loading`: other gear it
  weighs the drop against isn't loaded.
- **Left to the other rules:** at least 1 gold more at auction after the
  cut than at a vendor (`Verdicts.DROP_AUCTION`), an upgrade for an alt while
  "Mail Upgrades to Alts:" is on (also with the rule moved first), and a copy
  worn or enchanted since it dropped.
- Copies past the count are judged again with `pastDrop` (Groups), as if
  the rule weren't there. `extra.drops` is the count.
- Without Equipment, or with an older one, the row is dimmed in Settings
  and on the Order page and the rule does nothing.
- Tradeskills asks `Verdicts:DropsToVendor(itemID, bag, slot)` for its Sell
  list, so the same gear isn't listed at auction: how many copies to hold,
  and why; nil for none. It looks at every copy in the bags, not only the
  slot asked about, and counts the ones in an equipment set, kept here or
  held for an alt besides, as Tradeskills takes the biggest hold. One
  Butler mails to an alt now is in the number only beside one it sells.

The bags are looked at only while a drop is being followed, once after a
burst of changes, and as a loot window opens. Tested in `tools/test_commondrops.lua`. Not seen in the
real game: the chat lines for quest rewards, vendor buys, mail and crafts,
and whether chat can be read in a dungeon.

## Shared speed savings (2026-12-25)

Shared, the same in all five: `Logic/Travel.lua` (FILE_VERSION 13),
`UI/TravelTrail.lua`, `UI/GlassLook.lua` (FILE_VERSION 21) and
`tools/test_sharedspeed.lua`.

- **One copy of the travel tables.** Each addon ships the same
  `TRAVEL_DATA`, `TRAVEL_ZONES` and `TRAVEL_PATHS`. As `Logic/Travel.lua`
  loads, `OneCopy` compares its own with the first loaded addon's (kept in
  `_G.BlackthornesTravel.data`) and takes that one when every value is the
  same, which frees about 77 KB in each addon after the first. An addon with
  other values keeps its own. Read these tables, never write to them.
- **The minimap trail makes nothing to throw away at rest.** It looks ten
  times a second. `TravelTrail:Step` reads the clock only once there is an
  arrow to draw for. `Read` in both travel files passes on the answers of
  pcall without a table, and `Travel.Number` and `Travel.Readable` run
  functions made once. A minute with no arrow up went from 108 KB to clean up
  to none in each addon (fake game).
- **No throwaway functions in glass labels.** Every label in the glass look
  passes through `Glass.LiftColor` and `Glass.LiftText`. The small functions
  they run inside a pcall are now made once, when the file loads. One redraw
  of Pets' Pet tab leaves 90 KB to clean up instead of 142 KB (fake game).
