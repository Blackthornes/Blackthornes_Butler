# Change checklist

Things we got wrong before, each with what sets it off. Before a PR, run
`python tools/checklist_for_change.py` and it prints only the items this
change touches (usually a handful). Make sure of each one, or say in the PR
why it does not apply.

When something slips through anyway (a fix that passed the tests but not the
game, a reviewer's catch), add an item here in the same PR as the fix, if the
miss can be spotted from a diff. Take an item out when the code it guards is
gone. Keep each item short: the full story lives in Docs/claude-notes.md.

Fields: `Files` is matched against each changed path, `Lines` against each
added or removed line (both are regular expressions; either one matching is
enough). `Check` is what to make sure of. `Why` is the miss behind it.

## A file shared by all five addons
Files: ^(UI/(SharedWindow|WhatsNew|SharedMinimap|About|HouseKit|TooltipShift|FoldWindow|BlizzardLook|SharedChoices|TravelMap|GlassLook|OneSettings|TravelCard|TooltipBlock)|Logic/(Travel|ClassTraining|Polestar)|Core/SisterNote)\.lua$
Check: Make the same change in each sister addon that has this file, and bump
  FILE_VERSION when the file has one. The number lives in the file only.
Why: Fixes landed in one addon only, and the newest copy loaded first won.

## Dragging or placing a window
Lines: StartMoving|StopMovingOrSizing|ClearAllPoints|KeepSpot|SetUserPlaced|OnDragStart|OnDragStop
Check: Nothing places the window while it is dragged, a spot is saved only
  on the drop, and it stays on screen. The fake game cannot show a drag, so
  the PR says "Not checked: dragging in game".
Why: The one window snapped back under the cursor mid-drag (2026-11-16),
  with every test green.

## The one window's size or place
Files: ^tools/test_windowonscreen\.lua$
Lines: SharedWindow\.(Fit|Room|Reach|KeepOnScreen|Settle)|one:SetHeight|one:SetWidth|OnSizeChanged
Check: All of the one window stays on screen: its height is capped to
  `SharedWindow.Room` and `KeepOnScreen` moves it up when its bottom would
  leave the screen. Keep the `OnSizeChanged` hook and the move in `Fit`;
  `tools/test_windowonscreen.lua` must pass.
Why: The window hung off the bottom four times (last 2026-12-01). Each
  fix capped only the height, so a low saved top, or an addon that grew it
  without asking, ran it off the screen again.

## A saved key
Lines: muteSounds|muteSoundsAt|windowSpots|oneWindowDockSpots|formerCharacters|retiredInto|SavedVariables
Check: Never rename or drop a saved key. Old saves must still load: read the
  old shape, write the new one, delete nothing.
Why: Renamed keys lost players' data; old records are kept on purpose.

## Who is playing
Lines: UnitName\(\s*"player"|GetUnitName|GetRealmName|UnitGUID
Check: A character is its GUID, never a name. A GUID that will not read
  means write nothing and offer nothing for an alt. Use the one test for
  "same character" in this addon, and refuse an errand aimed at the one
  playing.
Why: Errands were sent to the character playing, and a reload wiped alts'
  saved gear (2026-10-11).

## A sound
Lines: PlaySound
Check: Every PlaySound and PlaySoundFile asks ns.Muted() first, fallbacks too.
Why: Mute All Sounds must quiet every sound in all five addons.

## Reading the client
Lines: \bC_[A-Za-z]+\.[A-Za-z]+\(|\bGet[A-Z][A-Za-z]+Info\(
Check: Client values are read inside a pcall. Inside an instance some come
  back as secret values that raise when touched. Never assume an API exists
  on Forever: note what the probe shows in docs/FOREVER_API_FINDINGS.md.
Why: Forever is a retail engine with classic rules; several calls are
  missing or locked in dungeons.

## Events, timers and redraws
Lines: RegisterEvent|OnUpdate|C_Timer\.(After|NewTicker|NewTimer)
Check: Register through ns.RegisterEvent. Coalesce bag, loot, cast and skill
  bursts. Nothing on a timer rebuilds a whole list when one thing moved, and
  hidden windows skip the work.
Why: Hitches while crafting and a once-a-second minimap redraw (2026-10-09).

## Walking a table that may change
Lines: \bpairs\(
Check: If anything inside the loop can add to or clear the table being
  walked, walk a copy instead.
Why: "invalid key to next" when a worker started another worker (2026-11).

## Player words
Lines: L\[\s*"|L\.Format\(
Check: Plain, warm, sixth grade, no em-dashes, hype or questions
  (`python tools/check_house_rules.py`). New words need the owner's yes. deDE and
  the other locales change with the English.
Why: The writing rule holds for every word a player reads.

## A call between the addons
Lines: _G\.Blackthornes|BlackthornesTS_API
Check: Calls between addons stay stable and run inside a pcall. A change to
  one is made in both repos together, after reading its section in
  Docs/claude-notes.md.
Why: A sister addon reading an old name breaks silently.

## The TOC, or a file added, removed or renamed
Files: \.toc$
Check: The reply says the game needs a full restart, not /reload. A new
  file is listed in the TOC in the right load order.
Why: A /reload does not pick up new files.

## A release version
Lines: RELEASED_VERSION|^## \d+\.\d+\.\d+
Check: ns.RELEASED_VERSION in Core/Init.lua matches the newest version in
  CHANGELOG.md (`python tools/check_release.py`).
Why: A checkout must show the real version number.

## Generated data
Files: ^Data/
Check: Data files are written by their tools/ script, never by hand.
Why: Hand edits were lost at the next fold-in.

## Vendor prices from the client tables
Files: ^(Data/ForeverItems\.lua|tools/make_forever_items\.py)$
Check: Read from the newest build-N folder, and ForeverItems.BUILD names
  that build. When the game changes a price again, pin it in
  tools/test_foreveritems.lua.
Why: The table was a month old and kept 2g 50c for Golem Heart after the
  game made it 50s (2026-12-14).

## Defaults and settings
Lines: [Dd]efaults?\s*=|DEFAULTS
Check: Big new features start off. Never change a setting the player
  already chose.
Why: Standing rule from the owner.

## Errands to a character (Butler)
Lines: IsMe|SendMail|SetSendMailMoney|Logout|errand
Check: Ask Errands:IsMe right before any errand that names a character, and
  refuse the one playing (tools/test_notme.lua).
Why: Butler filled a mail to itself (2026-10-11).

## Names on screen (Butler)
Lines: Ambiguate|ShortName|:sub\(1,
Check: Never shorten a character's last name. Grow or wrap to fit.
Why: Standing rule from the owner.

## This realm and side (Butler)
Lines: GetRealmName|UnitFactionGroup|faction
Check: Butler works with this realm and side only.
Why: Standing rule.

## Private files (Butler)
Lines: WTF|SavedVariables|token|apikey|api_key
Check: Never commit saved variables, tokens or anything from the owner's machine
  (tools/check_private_files.py).
Why: Keep his data safe.

## A window's height (Butler)
Lines: :Need\(|GetScreenHeight|ScreenRoom|SetHeight\(.*[Nn]eed
Check: A window keeps its size and scrolls when its content is tall. A list
  that grows with the player's items never makes the window taller, and
  nothing asks `ButlerTabs:Need` for more height than `ButlerTabs.MostHeight`.
  Try it in the one window too, where the plate and buttons go on top.
Why: Settings asked for its fullest page's height, so a long Keep Across
  list stretched every Butler tab off the bottom of the screen (2026-11-18).

## Two values from one call
Lines: local \w+, \w+ = [^,]+ and [\w.:]+\(
Check: `local x, y = thing and Call()` keeps only the first value, so `y` is
  always nil. Declare the locals, then `if thing then x, y = Call() end`.
Why: The trip line never drew on the world map: y was nil and the draw
  raised inside its pcall, in all five addons (2026-11-20).

## A pcall's answers in a table (Butler)
Lines: \{ *pcall\(|unpack\(
Check: Never `local r = { pcall(fn, ...) }` and then `unpack(r, 2)`. Return
  `ns.Items.Answers(pcall(fn, ...))` (or `Items.Call`), which hands every
  answer on as it came.
Why: A table loses its length when an answer in the middle is nil and the
  last ones are too. The loot window's locked and quest flags and a mail's
  days left could read as nil (2026-11-24).

## A hover that draws its list again (Butler)
Lines: onEnter|onLeave|:Enter\(|:Left\(|list:Refresh\(\)
Check: A list leaves and enters the row under a still mouse every time it
  draws. So a row's enter or leave that draws the list again must not be
  able to ask for that draw a second time from inside it: go through one
  guarded draw (`UI:DrawForReason`). Test it with the mouse resting on the
  row (`IsMouseOver` true) while the list draws.
Why: Opening a row's reason drew the list, which left the row (closing it,
  a draw) and entered it (opening it, a draw), without end. The game hung
  with "script ran too long" (2026-11-26).

## A look on a timer asks no sister for whole tables (Butler)
Lines: OnUpdate|LOOK|Holdings\(
Check: Code that runs every few frames (an OnUpdate look, a ticker) never
  calls `Holdings()` or anything that reads every character's bags, bank
  and mail. Read it once (a visit, a click, an event) and keep the answer.
Why: The name picker's look asked Tradeskills for every character's
  holdings five times a second at the mailbox (2026-11-27).

## A menu row that asks a sister to act (Butler)
Lines: ClearFor|ClearCall|Sisters:Unqueue|Sisters:Forget|Sisters:ClearQueueFor
Check: Offer the row only when the sister said it has something to act on
  (a flag on the step or job, such as `inFlight` or `canClear`). A row
  that can answer "nothing" closes the menu, says nothing and leaves the
  job there.
Why: Forget This Mail and Clear Their Queue showed on jobs they could not
  clear and did nothing (2026-12-04).

## Running a game window's own click handler
Lines: MailFrameTab_OnClick|_OnClick\(|:Click\(\)|\.Click,
Check: Our code never runs a game window's tab or button handler when that
  window already shows what we want, and never in controller mode: those
  handlers hand the controller's focus over, and from our code that focus
  carries our name. `tools/test_mailfill.lua` holds the Send Mail tab to it.
Why: Filling a mail clicked the Send Mail tab for the player; with a
  controller, jump and interact stopped once the mailbox closed (2026-12-05).
## Reaching the one Settings window from an addon
Lines: OneSettings\.Window|OneSettings and ns\.OneSettings
Check: The window belongs to the copy of OneSettings.lua that draws it
  (`OneSettings.Drawer().api`), often another addon's. Ask that copy's
  Window, never this addon's own, and test it with another copy drawing.
Why: Tradeskills' lists grew the page but not the scroll when Butler drew
  the window, so the last rows could not be reached (Discord, 2026-12-05).
  Tests had only one copy loaded.

## An arrow's timer, or which arrow shows the place
Lines: PutAwayOnArrival|ARRIVED_HOLD|ARRIVED_GAP|arrivedAt|arrowBy|useTomTom
Check: Act it out three ways: our pill showing, TomTom holding the place,
  and Polestar holding it. While another arrow holds the place the pill is
  hidden and only the driver draws, a little over a second apart. Whatever
  reads `arrowBy` must agree with `PolestarLink.ArrowBy`.
Why: The arrow never put itself away on arrival with TomTom or Polestar,
  and the Arrow pick read TomTom while our pill showed (2026-12-06), with
  every test green.

## A rule that keeps an item for one use
Lines: STEPS\.[A-Za-z]+\(self, c\)|return "keep"
Check: Say how many copies the rule needs (`extra.wear`, `extra.count`
  with `altLevel`, `keepHere`) and test it with four copies in the bags:
  the spares go on down the rules.
Why: Recipes You Can Learn kept every copy of a pattern, where one is
  learned and the rest used to sell (2026-12-06).


## A button gets a new name
Lines: SetText\(L\["|label = L\["
Check: Search the code for hovers and lines that name the button by its old
  words, and change them with it, in every language.
Why: The Train row's button became Take Me There and its hover still said
  Show the way (2026-12-07).

## Items that leave a character
Files: Logic/Restock\.lua|Logic/Errands\.lua|Logic/MailFill\.lua
Check: Anything mailed or taken from the bank for another character stops
  at what the giver holds past `KeepHere:OnCharacter` (bags and bank
  together, so Tradeskills' Keep on Hand copies in the bank count), less
  what other asks already promised. Test two characters asking one giver
  who keeps some, and a giver whose kept copies sit in the bank.
Why: Two restock asks each mailed 10 from a giver keeping 30 of 40
  (2026-12-07). A restock job mailed Keep on Hand copies away because
  `KeepOnHand:Here` counts only the bags (2026-12-08).

## A new Always list
Lines: Choice\(c\) ~= "
Check: The step gives way to this character's craft queue
  (`Sisters:Ask("ts", entry)` `need`), as the Always sell, mail and
  auction lists do.
Why: Always Bank moved items the craft queue needed, and Take From Bank
  offered them back (2026-12-07).

## Hiding pieces to show again later
Lines: bareRim|Bare\(
Check: Run the hide step twice in a row, then the show step: every piece
  comes back. A second hide must keep the first list, not a new empty one
  of pieces it finds hidden already.
Why: The Butler window laid into the one window twice kept no rim pieces,
  so it came back on its own without its rim (2026-12-10), with every test
  green.

## Something in a window's top right corner
Lines: "TOPRIGHT"|SetRoom\(
Check: In the glass look the gems sit inside the window's top right
  corner, not on its rim. A button or tab there starts
  `Glass.GemRoom(frame)` in from the right edge (in line with the gems at
  `Glass.GEM_Y` for a button), and goes back where it was when the gems
  are put away inside the one window.
Why: The glass gems sat over Butler's Bags button and Equipment's Settings
  tab (2026-12-10).

## A see-through color out over the world
Lines: "header"|hanging
Check: In the glass look `header`, rows and hovers are faint tints made to
  lie on a window. A piece that hangs outside the window (a hanging tab)
  needs a solid key such as `window` under any tint.
Why: The picked hanging tab was painted `header`, and the world showed
  through Butler's Your Bags tab (2026-12-10).

## A wrapper over a game call
Lines: \.SetClampRectInsets = |\.Set[A-Z][A-Za-z]+ = function
Check: Code that wraps a frame's Set call so it changes what the game gets
  also wraps the matching Get, so the Get answers what the Set was given.
  Read, changed and set back, the value must stay the same.
Why: The glass look added the bar's room to every clamp inset set, but
  the game's GetClampRectInsets answered with the bar in it. Butler reads
  the insets and sets them back, so each visit to Butler moved the one
  window's highest spot one bar further down (2026-12-10).


## Something of Blackthornes UI's read as a frame shows
Lines: rawget\(_G, Glass\.BAR\)|BlackthornesUIBar
Check: Blackthornes UI loads after the five, so its bar is not built when
  a panel open at login is. What is read from the bar is read again once
  the world comes in, and when the bar shows, hides, changes size or is
  moved (Unlock Bar: a drag ends in SetPoint and fires no OnSizeChanged).
  Only a bar along the screen's top keeps windows below it.
Why: Panels open at login were built before the bar, so nothing held them
  below it until they were closed and opened again (2026-12-12).
## A page of the item menu
Lines: function UI:Show\w*Menu|function UI:ShowMailBox|menu\.\w+ = UI\.MenuRow
Check: The page hides every row the other pages show (the jobs line's,
  the item's, the keep page's), and a new row is hidden by every page
  but its own. Open each other page first, then this one.
Why: Add Rule in Settings showed the jobs menu's rows over its own box,
  with Save showing through, after a jobs line was right-clicked
  (2026-12-10).

## A note settled against what the bags hold
Lines: Bags:Carried|Bags\.slots
Check: A saved note is changed from the bags only after a finished read
  (`Bags.stale` and `Bags.scanning` both false). The window draws once
  before the first read of a login, when the bags look empty.
Why: Notes of what was mailed to the disenchanter were wiped at the first
  window open after a login, and the items went on to the bank alt
  (2026-12-12).

## State forgotten when the mailbox closes
Lines: MAIL_CLOSED|Left\("mail"\)|sendCall|Funds\.waiting
Check: A mail already sent (`Errands:SendUnderWay`) keeps its state past
  the close, until the game says it went or failed. Test Send, then the
  close, then MAIL_SEND_SUCCESS.
Why: Closing the mailbox right after Send lost the gold note, and the same
  gold was offered again (2026-12-12).

## Something saved for the whole account and shown on a character
Lines: ns\.db\.\w+ = name|namePickerLast
Check: A name or record saved account wide keeps the realm and side it was
  written on, and is shown only there (`Everyone.SameSide`).
Why: The name picker's Last Mailed showed a character from the other side
  and another realm (2026-12-12).

## Sharing one item's stacks in Verdicts:Groups
Lines: keepHere = |wear = |altLevel = |upgrade = true|enchanting = |self:Judge\(entry,|KeepHere\.Plan|allotted\[|rowsByKey
Check: A rule that keeps or sends a number of copies is counted for a copy
  judged again too, and the copy carries what it is already past (`noAlt`,
  `pastKeep`, `pastWear`, `pastDrop`, `pastMark`). A number kept here holds in every rule order,
  and each Mail row goes to one character. Add the new case to
  tools/test_groupshares.lua, with more copies than every number together.
Why: The counting broke three times: spare recipes (2026-12-06 and
  2026-12-12), a keep below an alt rule and mixed Mail rows (2026-12-14).

## A box that saves when it lets go of the keyboard
Lines: HasFocus\(\)|OnEditFocusLost|ClearFocus\(\)
Check: The box saves to the list, row or item it was filled for, never to
  whatever is picked when it lets go. A click on a picker or button leaves
  the keyboard in the box.
Why: A list's Keep Here number typed for Herbs was saved on Cloth when
  Cloth was picked before Enter (2026-12-14).

## A number guessed once and used for hours
Files: ^(Logic/Travel\.lua|Data/Travel\.lua|tools/make_travel\.py)$
Check: A guessed length (a ship's loop, a respawn) is never run forward for
  hours, since a small miss grows each time round. Take it from the client's
  tables, or stop using it after a while. A spot that stands for a thing (a
  sign for its ship) is checked against where the thing itself is.
Why: A zeppelin's loop was guessed at 270 seconds for 356, so its wait was
  wrong within the hour and sent a player the long way round (2026-12-23).

## A number that repeats the size of a list
Lines: PER_COLUMN|SlotAt|NearestSlot
Check: A drag's reach comes from the list's real length, not a column size
  set when the list was shorter. A test walks every slot, and a plain click
  on each one changes nothing.
Why: The second column of the Order page grew past the first, so a rule
  could not reach the last slots and a click there moved it (2026-12-25).

## An answer that comes after a wait
Lines: Bags:Fresh\(|InCombat\(\)|PLAYER_REGEN_
Check: What a late answer puts on screen checks the fight and the vendor
  again when it comes. What greys in a fight greys on PLAYER_REGEN_DISABLED
  itself, when InCombatLockdown still says no, and comes back on
  PLAYER_REGEN_ENABLED by itself.
Why: The trash can came up in a fight that started while the bags were read,
  and Sort on Butler Bags stayed grey after one (2026-12-25).

## Asking the auction house what an item is
Lines: GetItemCommodityStatus|GetItemKeyInfo
Check: GetItemCommodityStatus takes an item in the bags (an ItemLocation) and
  raises on an item ID. The test's fake must refuse what the game refuses.
Why: Buy Quest Items offered Buy for things sold one at a time, since the
  pcall hid the error and the fake took an ID (2026-12-25).

## Chat that says something was done
Lines: AUCTION_HOUSE_SHOW_ERROR|COMMODITY_PURCHASE_|onDone\(|leftOver
Check: The words count what came (the bags or the purse), not what was asked
  for, and an answer that comes late still counts.
Why: Buy said "bought 60" for a buy the game refused, and one slow sale was
  saved as "blocked" for good (2026-12-25).

## Placing a secure button
Lines: Secure\w+Template|PlaceOnHeading|PlaceOnLine|BagButton|bagButton
Check: A secure button, and any frame that holds one, is placed against a
  frame, never a label or a texture, for SetPoint and SetAllPoints alike.
  The fake CreateFrame in its test keeps the template, so testenv.lua can
  refuse what the game refuses.
Why: Butler Bags raised an error whenever something was under Disenchant,
  while its test asked for that very place and passed (2026-12-27).
