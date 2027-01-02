# Fury's Quality of Life: code notes

Longer explanations of how the code works. They used to sit in the code as comments;
the code keeps a short line and the full text lives here. Grouped by file, in file order.

## ActionBars.lua

Above `local QOL = FurysQualityOfLife`:

```text
Fury's Quality of Life - both bars
Idea from Fancy Action Bar+ by Incanus, dack_janiels, nogetrandom and andy.s (credited in the
settings, README and ESOUI page). Our own code.

A movable two-row action bar: the front bar on top, the back bar under it, and an arrow
pointing at the bar you are on. The quickslot sits on the left. On the right are both
ultimates, the front one on top and the back one under it. Your ultimate points show
once, beside the two ultimates, and each ultimate can show its own cost; a ready ultimate
gets a thicker frame (not only a green one). Each ultimate icon is shaded from the
top and brightens from the bottom up as your points near its cost, like the game's own bar;
The quickslot does the same while its cooldown runs, and its count matches the cost.
Every slot shows how long its effect has left.
Werewolf form and other special bars show in the top row while they are up.
Toggles that are on play the game's gold swirl, a ready ultimate its green loop.
Skill styles (the icon of the style you equipped, like the game's Skills window),
toggles that are on get a gold frame with a glow and the game's own gold swirl, and a
Timer look choice (Current stays the default).
It only shows: your keys still fire the game's own buttons, so a back-bar skill or the
back-bar ultimate needs a bar swap first (the game decides that, not addons). With "Hide the
game's action bar" on, ours is the only one you see.
```

Above `local T = QOL.Theme`:

```text
No dark strip under the cost any more; the number's thick outline keeps it
readable over bright art. Instead each ultimate gets a fill shade, the way the game's own
keyboard bar shows it: a dark shade over the top of the icon, as tall as the share of
points you still need, with a bright line at its lower edge. Ready: no shade.
The quickslot gets the same fill (it brightens as its cooldown ends) and its count
the same size and corner as the ultimate cost.
```

## ActionBarsPaint.lua

Above `local function Seen(slot)`:

```text
Keeping it up to date
The bars are read ten times a second, but most of the time nothing on them changes.
Each slot remembers what it last showed (slot.seen), and only what is different is sent to
the game: an icon is set once, not ten times a second.
```

Above `local function Unusable(index, bar, active, isUltimate)`:

```text
Can this slot be used right now? The same test the game's own buttons use: not enough
magicka/stamina, no target, out of range and the like. On the bar you are not on only the
cost counts (the rest would say "no" for every skill there). An ultimate short only on
points stays bright, like the game's own; its frame shows when it is ready.
```

Above `local dim = not active`:

```text
Brightness is set with the icon's color only: SetColor also sets the alpha, so dimming
with SetAlpha was undone by it. The bar you are not on is always dimmed and greyed;
unusable is darkened the way the game's own bar shows it; both together darker still.
Timers and points stay bright: they are separate labels.
```

## ActionBarsRefresh.lua

Above `local special = current ~= HOTBAR_CATEGORY_PRIMARY and current ~= HOTBAR_CATEGORY_BACKUP`:

```text
A special bar the game swaps in (werewolf form, Volendrung and other
temporary weapon bars, the wisp in Lucent Citadel) shows in the top row while it is up, and the back row hides; when
it ends, both rows come back. Before, both rows stayed on your normal skills, dimmed.
Any bar that is not your front or back bar counts (Lucent Citadel's wisp form too), as long
as it holds a skill, so an empty bar the game switches to never blanks the top row.
```

## Alerts.lua

Above `function QOL.Alert(text, soundKey, ms, level)`:

```text
Plays the sound (a key from ALERT_SOUNDS) and shows the text for `ms` milliseconds.
Drawn by the shared file (LibFury, T.Alert), so it looks the same in every Fury
addon. level colors the short line under the text: "info" (violet, the default), "good",
"warn" or "bad".
```

## Armory.lua

Above `local QOL = FurysQualityOfLife`:

```text
Fury's Quality of Life - armory style
Idea from Armory Style Manager by @CyberOnEso, @Dekakaruk and loosej (credited in the
README and ESOUI page). Our own code.

The game's Armory saves your gear, skills, champion points and outfit, but not the rest of
your look. With this on, saving an armory build also saves (for this character) what you have
out: costume, hat, hair, skin, polymorph, markings, jewelry, personality, mount (and random
mount), non-combat pet, and with their own switches your title, group finder role and the
skill styles on the skills slotted on both bars.
Loading that build puts them back one at a time: each waits until the game confirms it, and
nothing is changed while you are in combat. A pet or mount you can't use where you are (a
house, Cyrodiil) goes back when you next arrive where you can. A build saved where the game
hides your pet still keeps that pet.
A chat line says what was saved or put back. With their own switches, the armory screen
(keyboard) shows icons of what the open build keeps, and a lock so it can't be saved over.
The title is saved by its name, so unlocking a new title can't shift it.
Its own switch shows "Current build: <build>" at the top of the armory screen (keyboard):
the build whose skills and gear match what you have on now, or UNK when none does. It is one label laid over the screen's empty strip under the
title, made by us and anchored to the game's window: nothing of the game's is replaced.
```

Above `function QOL.ArmoryMoved()`:

```text
Armory style lives here, in Quality of Life, and nowhere else. Fury's Armory Toolset had its
own copy from 2026.12.16 until 2026.12.22.01; from .02 on it has none.
  An OLDER Armory Toolset that still runs its copy (it has RefreshStyle): this steps aside as
  before, so the two never run at once. Every switch reads as off and nothing is written.
  A newer one: this runs. Its settings and saved looks are brought back once (ArmoryBringBack).
```

Above `local function ActiveHidden(kindType)`:

```text
In a house (and Cyrodiil/Imperial City) the game hides your non-combat pet,
and GetActiveCollectibleByType then answers "no pet". The pet still counts as active: the
game's Collections window shows its check mark from IsActive (collectibletile_keyboard.lua).
So when the quick read says none, ask each owned pet (or mount) the same way.
```

Above `local function Store()`:

```text
Backups: one packed text per backup, so they load fast:
"id,x,y,z,pitch,yaw,roll,itemId,collectibleId;...". The last two tell what the item is, so a
backup still knows an item that was picked up and placed again (its id changes then), and can
take a picked-up one out of your bags. Backups from 2026.12.22.11 have no such fields.
The last KEEP_AUTO automatic ones per house, plus the ones you save with a name.
```

## HouseEditorSaves.lua

Above `function HE.RestorePlan(entry, place)`:

```text
What a restore would do. place = false leaves picked-up items out instead of placing them.
Returns { moves, back, again, fromBags, lost, lostNames }:
  back = items still placed that return to their spot; again = items that were picked up and
  placed again since (found by what they are, the nearest one first); fromBags = items that
  come out of your bags, bank or chests; lost = items found nowhere (lostNames says which).
```

Above `function HE.SaveCopy(name, list)`:

```text
Copies (sv.heCopies, one list for every house): packed like a backup, plus four numbers per item
for the preview: the middle and bottom of its box seen from its own spot, and its widest side.
mid = the middle and lowest bottom of the copy, reach = its farthest item, me + heading = where you
stood and looked at saving. Placing turns the whole copy by how much your view differs from then.
Only the owner may place (decorators only move what is there). A furniture limit or a missing
permission is not asked for again; HE.Refusal() gives the game's words for the first refusal.
```

## ArmoryList.lua

Above `local ICON_SIZE = 30`:

```text
On the armory screen (keyboard): what each build saved, and a lock
Idea from Armory Style Manager (icons for the saved look, lock against overwriting).
Our own controls are laid over the empty right side of the open build's header; the
game's controls are not moved, hidden or replaced.
```

## ArmoryNames.lua

Above `local ROLE_WORD = { [LFG_ROLE_TANK] = "Tank", [LFG_ROLE_HEAL] = "Heal", [LFG_ROLE_DPS] = "DPS" }`:

```text
Name suggestions (the keyboard armory build settings dialog)
Made from what the build holds, in the short forms players use: its role (Tank, Heal, DPS),
the classes its slotted skills come from (Arc/DK/NB) and its main gear sets by their
nicknames (Null/Spat/Slime), cut down to fit the game's name limit.
```

## ArmoryScreen.lua

Above `local BACK_FIELDS = {`:

```text
Back from Fury's Armory Toolset. From 2026.12.16 to 2026.12.22 Armory Toolset
ran Armory style with its own copy of these settings (FurysArmory_SV.style, the same field
names), so what was changed there since is newer than what is here. Once, the first time both
addons are on and Armory Toolset no longer has its copy running, its values are copied back.
Armory Toolset's saved file is only read. Called when the player arrives (every addon has
loaded by then).
```

## AutoDeconstruct.lua

Above `local QOL = FurysQualityOfLife`:

```text
Fury's Quality of Life - Auto deconstruct (bank and crafted gear)
When the player opens a deconstruct screen (a smithing station, an enchanting table or a
deconstruction assistant) whose Select all tick is on, everything Select all would pick from
the backpack is deconstructed, a batch at a time within the game's limits, through the game's
own deconstruct call. By default a pop-up asks first. It has its own best quality (Fine to
start), never above Select all's. Auto refine, when it runs too, goes first.
```

## EventWrits.lua

Destroy event writs, moved out of Automation.lua: which items count, the destroy run, and the pop-up
with the list that the key bar entry and the key show first (QOL.AskDestroyEventWrits). The key bar
entries themselves are in Automation.lua.

Above `local EVENT_WRIT_IDS = {`:

```text
Destroy event writs: one press destroys every holiday charity writ
in your bag (Deep Winter, Imperial, New Life, Witches Festival). Known by item id (the ids as
WritWorthy lists them, credited on the ESOUI page only); a master writ whose English name says
"Charity Writ" counts too, for new ones. Locked items are left alone. Bag only, never the bank.
```

## UiTweaksMenus.lua

UI tweaks on the game's menus: quick menus (fade times of every scene's fragments), the smaller key
bar, and no camera turn (uiNoTurn, QOL.RefreshUiTurn). The camera swing to the character's front is
FRAME_PLAYER_FRAGMENT on a scene; it is taken out of the scenes "inventory", "skills", "questJournal"
and put back when the switch goes off. While an item preview runs (post hook on ITEM_PREVIEW_KEYBOARD's
SharedPreviewSetup until its "EndCurrentPreview" callback) the scenes have it again. The game's camera
setting CameraFramingTransitionEnabled does not stop the turn (tried in game).
Menus don't stop what you are doing (uiKeepActions, QOL.RefreshUiActions): END_IN_WORLD_INTERACTIONS_FRAGMENT
gets its own Show that only calls EndPendingInteraction; the game's Show comes back when the switch goes off.
Never swap the fragment itself: AddFragment puts it last in the scene, after MAIL_INTERACTION_FRAGMENT, and
EndPendingInteraction then cancels RequestOpenMailbox (the mail window stayed empty until 2027.01.01.08).
Taller Add-Ons list (uiTallAddons, QOL.RefreshUiAddons): post hook on ADD_ON_MANAGER:OnShow. The window's
place is read at its first showing, then ZO_AddOns keeps its bottom and grows up until its title is 50 under
the screen's top; the two art textures stretch with it. The list gets the extra height itself only while it
has one anchor (the game's layout); an addon that ties the list to the window with two anchors is followed.

## UiTweaksHud.lua

UI tweaks on the screen you play on. So far: the compass frame turns red in combat (uiCompassRed,
QOL.RefreshUiCompass), by coloring the three frame textures of ZO_CompassFrame on the combat event. A soft red glow around it comes from LibFury's Theme.Halo (made with the first fight). Dark backs (uiDarkBacks,
QOL.RefreshUiDark): one black texture per tooltip, pop-up box and the performance meter, in the lowest
draw layer, hidden again when the switch goes off. A pop-up gets its back when ZO_Dialogs_ShowDialog runs. Every back is SetExcludeFromResizeToFitExtents(true): tooltips are resizeToFitDescendents, and a child anchored to them without it gives "Too many anchors processed" (Albert, Jan 1 2027; the game marks its own BG the same way). The five shared window backgrounds (PANELS) get one too; it is marked furyBack so that Taller lists' FitArt leaves it alone. uiDarkLevel (0 to 100, 90) is the sheets' alpha. Short numbers (uiShortFooter, QOL.RefreshUiShort): the free-slot labels' own SetText is wrapped (his filter addon replaces ZO_InventoryManager:UpdateFreeSlots and writes the line 50 ms later, so a hook on that function lost); a post hook on FENCE_KEYBOARD:UpdateHagglingLabel writes the percent; off = the wrap passes the text through.

Dark backs or Taller lists at a station another addon replaced: UiTweaksHud.lua QOL.WatchStations hides every part of
the shared panel backgrounds (game art + our sheet) while the
scene's marker control (STATIONS) is hidden, looked at every 250 ms while the station scene shows. Taller Add-Ons list reads the window, its list and
the room its buttons need at the first OnShow (ReadAddons), then lifts the title to 50 and grows the list to the
screen's bottom; draw tier HIGH so the chat is under it.

Taller lists, windows it doesn't name (UiTweaksLists.lua FindWindows): at every SceneStateChanged SHOWING the scene's
fragments are looked through once; a control at the game's ZO_RightPanelFootPrint spot (RIGHT of GuiRoot, y 32, 690
high) that is not in BACKGROUNDS / WINDOWS / FIXED is kept in `found` and placed like WINDOWS. Jan 1 2027: 48 of the
game's 49 footprint windows are named (the 49th, ZO_Market_Currency_Keyboard, has nothing to grow).

Loot window fits the loot (uiLootFit, QOL.RefreshUiLoot): post hooks on LOOT_WINDOW. After UpdateList the
game's empty rows (its row type 2) leave the list, ZO_Loot gets the height of its rows (at most ten) and the
art stretches; after SetUpLootItem a row gets an own label with value x count; AnimateNextShow is undone, so
the window shows without its slide. Its place: GameWindows.lua, WINDOWS entry "loot" (home + place functions,
put back after every LOOT_WINDOW_FRAGMENT:Show, because the game anchors it to the crosshair prompt each time).

## Automation.lua

Above `local QOL = FurysQualityOfLife`:

```text
Fury's Quality of Life - fewer pop-ups and small chores
Ideas from Bandits User Interface (secretrob and Hoft), "Automation". Our code is written from
scratch; none of theirs is used. Ten features, each with its own switch, all off to begin with:
  Delete mail notification       delete an empty mail without "Delete this mail?"
  Leave group notification        leave a group without "Leave group?" (still asks in instances, its own switch)
  Large group notification        invite a fifth player without the warning; hide the large/small group chat line
  Travel to group leader          no "Travel to group leader?" prompt when you join a group
  Friends notification            no "has logged on/off" chat lines for friends
  Wayshrine confirmation          travel at once from a wayshrine (from the map too, its own switch)
  Locked item confirmation        CONFIRM typed in for you when you improve, retrait or enchant a locked item
  Looting while sneaking          the game's Auto Loot Stolen is on only while you are hidden
  Close books                     books, notes and letters you find in the world close at once
  Close motif books               the book page of a crafting motif you learn closes at once
  Open all and Fillet all         two buttons on the inventory screen; Auto fillet
  Destroy event writs             a third button there

Off means off: nothing is hooked or registered until a switch is first turned on. The game's
dialog functions can't be unhooked again, so the one shared hook only looks the dialog's name up
in a small table and lets everything else through.
```

Above `local function OnDialogShown(name, data)`:

```text
A SECURE post-hook. The old ZO_PreHook/ZO_PostHook replaced the game's
ZO_Dialogs_ShowDialog with addon code, so every game dialog ran "untrusted" and protected
calls inside them failed (house preview: "private function 'OpenMarket'"). Now the game's
function stays its own: after a box we skip has opened, we do the action and close it again
in the same frame (no choice callback), so it is never drawn.
```

Above `local hiders, chatHooked = {}, false`:

```text
Chat lines hidden. The line is stopped where the game hands an event to whatever chat
formatter is registered, not by wrapping the game's own formatter. Chat addons such as pChat
put in their own formatter after login (they replaced our wrap, so the lines came back), and
this way it works whoever formats the line. One pre-hook, made the first time a switch is on;
with the switch off it lets everything through.
```

Above `local MOTIF_WINDOW_MS = 2000`:

```text
Close motif books: learning a crafting motif from the bag opens its book page.
The game also sends EVENT_STYLE_LEARNED for it. A book that opens within 2 seconds of that (in
either order) is closed the way the game's own Exit key does it, back to the bag. Every other
book from the bag stays open. Goes by the event, not the title, so any language works.
```

Above `local HIDDEN = {`:

```text
Looting while sneaking: the game's own
"Auto Loot Stolen" setting is turned on while you are hidden (crouched with the eye closed, or
invisible) and off again the moment you are not. Unlike Bandits it is also put back to off when
the switch is turned off, at every load (fixing one left on by any addon) and at logout, so it
can't stay stuck on. With the switch on, the game setting is ours: on only while hidden.
```

Above `local SKIP_NAME = EVENT_NAME .. "SkipDialog"`:

```text
Skip the first dialog (.05 Deconstruct in, Guild bank + Guild store out, .06 Fence and Launder in): talking to a banker, merchant and so on opens what they offer at once, one switch
per service (all off to begin with). Not when they have a quest for you, and never while Shift is
held. When a person offers more than one switched-on service, the first in this list wins.
Registered only while at least one switch is on.
```

Above `local FENCE_WORDS = { "fence", "hehler", "perista", "receleu", "купщик", "盗品商", "销赃" }`:

```text
Which switched-on services this person offers, as switch -> option number.
A fence (the assistant too) has ONE store option, "Store (Fence)", that opens the
fence window with Sell and Launder tabs (option type 600 = shop, caption "Fence", seen in game).
A store whose text or the person's caption names a fence (word per game language), or that sits
next to a Launder option, is a fence: the Merchant switch stays out, Fence opens it on Sell, Launder opens it on the Launder tab (or picks a separate Launder option where there is one).
```

## AutomationRuns.lua

Above `local RUN_NAME = EVENT_NAME .. "Run"`:

```text
Open all and Fillet all: one item at a time, waiting until the game has handled each one.
Addons can only use items outside combat. Stops in combat, at the free bag slots you pick, or
when the button is pressed again. An item that doesn't open is skipped (named in
the last line) instead of stopping the run, and a runebox whose collectible you already own is
left alone, like the game's tooltip "Already in your collection".
```

Above `local BONUS_NAME = EVENT_NAME .. "AutoBonus"`:

```text
Bonus containers: one of the ticked containers landing in the bag is opened a
second later, once you are out of combat and not talking to anyone or using a station, and only
while the bag has more free slots than "Stop when free bag slots drop to". Registered only while
the switch is on.
```

## Bind.lua

Above `local QOL = FurysQualityOfLife`:

```text
Fury's Quality of Life - Stickerbook bind
Idea from AutoBind by ShinyBones (credited in the README and on the ESOUI page). Our own
code.
A set piece goes into your Set Collection when it becomes bound to you. Gear that binds on
equip only unlocks once you bind it, so this finds those pieces in your bag and binds them,
after one pop-up: "Bind 4 set pieces for your Set Collection?". Bound items can't be traded
or sold to other players any more, which is why it asks first.
Only pieces you don't have in your collection yet, not locked, not stolen, and not already
bound; items you looted in a group that can still be traded are left alone, so a group mate
can still ask for them. Of the same piece only one is bound, the lowest quality. Nothing
better than the "Best quality to bind" setting is touched (starts at Epic).
With "Bind when looted" on, new pieces are bound as they land in your bag, without asking.
Dungeon drops bind on pickup but stay tradeable with the group for 2 hours, and the game only
adds them to the Set Collection once bound. "Also bind group loot you could still trade"
(starts off) binds those too. The game's own Bind action works on them the same way.
```

Above `local queue = {}`:

```text
A piece that lands in
the bag while a loot window is still open can be refused by the game without a word. Binding
now waits until the loot window is closed, checks that each bind took,
and tries again (up to 3 times) when it didn't.
```

## Callouts.lua

Above `local QOL = FurysQualityOfLife`:

```text
Fury's Quality of Life - chest and heavy sack callout
Idea from Lockpick Notifier by Rednas (credited in the README and on the ESOUI page), with
heavy sacks added. Our own code.

Addons can't send chat by themselves, so this only fills the group chat box: you press Enter
to send it, or Escape to drop it.
  Chests: when you finish picking a chest's lock (opened, or the time ran out), the group chat
          box opens with "Chest found (Advanced)". In group dungeons and trials, and with its
          own switch also everywhere else while you are in a group. It waits for the
          lockpicking screen to close, so typing never gets in the way of the pick.
  Sacks:  when you loot a Heavy Sack while you are in a group, the box opens with
          "Heavy sack here". Reads the English name, so it needs the game in English.
Never while you are already typing, and once per chest or sack.
The sack callout used to
open the chat box the moment your crosshair touched a sack, so your running keys went into chat
before you even reached it. Now it waits until you actually loot the sack. Looking at a sack only
starts listening for loot, nothing else.
Only counted loot that came in
within 1 second of the crosshair last showing the sack, and stopped listening 2 seconds after.
Searching a sack takes a moment and the crosshair goes blank meanwhile, so the loot came too
late. Now it keeps listening until the crosshair lands on something else (or 8 seconds pass),
and /qol sackdebug prints each step in chat.
A sack looted in a fight
used to be called out when the fight ended, which in a dungeon could be many seconds later.
Albert's pick: a sack looted while you are in combat is never called out.
A sack
used to be remembered by the exact spot you stood on, and only for a minute, so one step or a
look away called it out again. Now every spot where a sack was called out is remembered until
the next loading screen, and a sack seen from within SACK_SAME_CM of one is the same sack.
Never during a fight either. The chat box opening mid-fight sent your next key presses
into chat instead of to your skills. A sack you look at in a fight is called out when the fight
is over, if your crosshair is still (or again) on it.
```

## Charge.lua

Above `local QOL = FurysQualityOfLife`:

```text
Fury's Quality of Life - auto charge weapons with soul gems
Idea from Auto Recharge (and repair) by XanDDemoX and Baertram (credited in the
README and ESOUI page). Our own code.

When an enchanted weapon you have on (front bar or back bar) drops to the charge you pick
(20% unless you change it), it is charged with a filled soul gem from your bag. Ordinary filled
soul gems go first, the smallest one that fills it; "Crown soul gems first" turns that around.
Nothing happens in combat or while dead: it waits until the fight is over or you are back on
your feet. When a weapon needs a charge and there is no filled soul gem, an optional warning
says so (once, until you have gems again or change zones).
```

## ChatNotes.lua, ChatNotesEvents.lua

The Chat log feature (QOL.SV().notes). The game writes ChatLog.log at once, line by line: `time channel,name,text`.
It has no account, only guild SLOT numbers (12-16 guild, 17-21 officer), bare item links and no system lines. These two
files save what is missing; the Windows side joins both by time. Saved in the same file as every setting, so it reaches
the disk at a logout, quit or /reloadui, never in between.

- `noteLines`: a list of texts, oldest first, all accounts together. 14 days, 25,000 lines at most (a saved file with
  about 300,000 texts can't be read by the game any more).
- `noteEnd`: when the last stretch of play ended. The next login turns it into an E line.
- `noteSkip[account] = true`: accounts left out. `noteGuilds`, `noteGuildsTime`: what the last G lines said.

One text a line: `seconds;KIND;part;part;...` (seconds since 1970, UTC). Only the last part may hold a ";".
Data in links is what stands between `|H0:` and `|h`, the same as in the game's log. Names are in the game's language.

```text
S;account;server;character          play starts (login or reload)
X;                                  play starts on an account that is left out (no name)
E;                                  play ended
G;slot;guild name                   the guilds of the account, at the start, when they change and once a day
N;quality;link data;name            the name of a linked item, collectible, achievement or ability
M;text                              a system message
+;text                              the rest of the line before it (cut at 1,500 bytes)
L;count;quality;link data;name      loot (link data empty: a quest item)
C;change;reason;name                gold and other currencies; reason = CURRENCY_CHANGE_REASON_...
R;in;difficulty;;zone               into a dungeon, trial or arena (1 normal, 2 veteran)
R;out;;;zone    R;start;;;trial     R;failed;score;;trial
R;done;score;milliseconds;trial     both empty for a Group Finder dungeon
K;damage;who;attack                 you died
A;achievement;points;name   A;collectible;;name   A;lead;;name   A;motif;page;style
V;level;level;   V;champion;points;   V;research;trait;item
P;zone                              you arrived
W;with;account;character            already in the group; also joined and left. W;in;; and W;out;; are you
I;got;received;from;gold;cod;subject    a mail you opened; may come again after a reload: same received time
J;count;quality;link data;name      an attachment of the mail before it
I;sent;seconds;to;0;0;
U;joined;account;;guild   U;left;account;;guild   U;rank;account;rank;guild
Q;started;name   Q;done;name
```

## OwnChat.lua

Chat times and copy (QOL.SV().ownChat), the first part of our own chat. The game's formatter for channel lines is still
the one that writes the line (`gameLine`); ours is registered in its place, hands it the text with right-click links in
it and puts the time in front. The other kinds of lines (system, friends, groups, libraries) go through their own
formatter first and get the time too. Nothing is registered while the switch is off at login.

Another chat addon: one that writes the whole chat (OtherChat, by its global) registers its formatter when you arrive. A
second later `Settle` looks for it; there = `StepAside`: `active` is false, our functions hand everything through
unchanged, and the lines saved since login go. Who holds the formatter says nothing: Loot Log takes ours 0.75 s after
arrival, calls it and adds to the line (so .10 and .11 wrongly stepped aside). An unknown addon that does write the lines
itself is noticed by a chat line that passed none of our functions (`reached`, OnWritten). `below` is the writer we found,
`gameLine` the one at file load, used for lines brought back.

One history: ChatWindows.lua fills its windows from the same saved lines (OwnChatSince, OwnChatLines) and saves none of
its own while this is on; what a window had saved before our first line still comes first. The main chat goes back as far
as the windows (chatWinHours) when they are on, 1,000 lines a tab.

How a line looks (ChatStyle.lua): Style.Line takes the game's finished line, which ends with the words, and changes what
stands before them: the player link, brackets, guild number, short form. If the line ends some other way it stays
as the game wrote it. Colors are the game's own channel colors only. pChat's, `chatLook.colors[channel]` = the words' color as
pChat shows it, are written into them by Style.Paint, once per character (`chatLook.painted`), as the game keeps chat colors per
character. The color picker changes the game's color, and that list too for the characters still to come.

What the words do (ChatWords.lua): ClickableText calls Words.Start for a line and Words.Mark for its plain parts. A web address
is our own link with a third part, `|H1:fqolchat:<line>:u<n>|h`; the address itself is kept in `addresses` by line number, since a
long one is cut into several links. Your words match whole words in Latin letters, anywhere in other scripts. `chatTabTalk
[account][tab name]` = "kind;guild id;player", written by a hook on SetChannel, used by one on HandleTabClick.
Offline test: test-chatwords.lua in the project files (build-qol-own-chat).

Copy window (ChatCopy.lua): reads the saved lines through QOL.ChatStore. KeyOf gives each line the tick it belongs to; a page is
cut by the length of the SAVED lines (a shown line is at most TAG_BYTES longer), so turning ticks draws only one page. The
search looks in the player name and the words of the ticked lines, not in the time or channel. SetSelection is fed bytes; not seen
yet whether the game counts characters there. chatGuildNames[id] holds guild names for the other accounts.
Offline test: test-chatcopy.lua in the project files (build-qol-own-chat).

Login: a fade does nothing before the chat is on the screen, so WakeUp waits for that and then gives the chat what the mouse gives
it when it passes over (enter, a second later leave). Confirmed in game with .20.

Darkness (chatDark) above 0: the background control gets SetInheritAlpha(false), so the window's fade (its alpha rests at the
game's Minimum Transparency, 0.84 on Albert's) no longer thins it; windows that match do the same (QOL.MainChatDark).

ChatLook.lua: size, fades and darkness of the main chat window. Size and fade: the game limits the chat's size (container.system.maxContainerWidth/Height); LiftLimit runs before its
CalculateConstraints, and SavedSize puts back what the game saved (container.settings). ChatTextFade gives stay and fade
seconds, 0 and 0 = never, for the main chat and ChatWindows.lua. FadeBack asks the game's FadeOut again with our delay;
"never" is a delay of a day. Darken paints an even black background above 0 and keeps the old look to put back.
The main chat can only be grabbed by a tab: the space beside the tabs lets the mouse through to the world (seen by Albert).
So the first visible tab never drags off (ChatTabs.lua CanTakeOff), the game moves the chat with it.
Menus (chatInMenus): the screens that tuck the chat away share MINIMIZE_CHAT_FRAGMENT; its Show is answered with OnShown alone, so
no scene is touched. Our windows follow the main chat's Minimize, which then never comes. The screens with a keyboard that
have it (read in the game): gameMenuInGame (Esc menu, Settings), championPerks, stats, store, market, tradinghouse,
armoryKeyboard, restyle_station_keyboard, outfitStylesBook, dyeStampConfirmationKeyboard, crownCrateKeyboard, tribute,
Scrying, antiquityDigging, helpTutorials, helpEmotes, hud_editor_keyboard, the housing furniture + path screens, Tomes, timed
activities, Endless Archive summary + buffs, adventure zone, trial progress, gift, seal and ESO Plus screens, screenAdjust.
Same chat on all characters (chatSame): chatShared[server .. account] = { spot, size, rest, tabs, colors }, written at
EVENT_PLAYER_DEACTIVATED and read once at login, before the old lines come back. Last character played wins. Per account and
server because a tab's guild channels go by guild slot. ChatTabs.lua ChangeChatTabs keeps the windows from following the renames.
New lines below (chatNewLines, ChatLook.lua): the router's FormattedChatMessage callback, like ChatWindows.lua; a text buffer's
scroll position is 0 at the bottom. Travel (chatTravel, ChatWords.lua): added after CHAT_SYSTEM:ShowPlayerContextMenu, with the
game's own text and JumpTo functions.
FIT: measured on pictures with the game's own chat window (its background control is bigger than the art looks) against the same
chat with PerfectPixel, which sets its own anchors and art; only the game's art gets these insets.
SetChatRest: after a login the main chat rested at alpha 0 while GetChatContainerColors said 0.84 (seen on a screenshot,
.12), so the game's SetMinAlpha is called once with its own saved value; it repaints the background with alpha 1.

`chatLines[account]`: a list of texts, oldest first, 14 days, 10,000 an account, 25,000 together (checked at login).

```text
seconds;kind;guild id;from;account;text     kind: S system, G guild, O officer, else the game's channel number
+text                                       the rest of the line before it (cut at 1,500 bytes)
```

Coming from pChat (TakeOverPChat, only on the button): reads `pChat.db` and PCHAT_OPTS, which exist only while pChat is
loaded. `chatLook`: time (format, "" = none), timeColor, hours are used, and names, colors, fades and darkness (ChatStyle.TakeOver, ChatLook.TakeOver); `later` holds copies of pChat settings under
their own names for parts that come later (colours: 2 x channel = name part, + 1 = text). Its lines go in by time, twice
does no harm. pChat notes each account's guild ids (guildNames), so guild lines of other accounts find their guild.
The button and its note are in the settings only while pChat is ticked in the addon list (SettingsChat.lua PChatOn), and no text a
player reads names pChat or PerfectPixel: they stand in the credits only.

Links `|H1:fqolchat:<number>|h` (the time: `|H1:fqolchat:<number>:t|h`) hold at most 100 bytes of words, longer texts
get several: with 319 letters in one link the game dropped the first 236. They count from 1 at each login (`clickable`), are never saved here, and ChatWindows.lua and
ChatNotes.lua take them out of what they save (WithoutLineNumbers). NPC lines are not saved.

## ChatWindows.lua

Above `local QOL = FurysQualityOfLife`:

```text
Fury's Quality of Life - Chat windows (torn-off look, tab menu)
Extra windows, each showing one of your chat tabs, that you can move and resize (the settings list the first three).
A window COPIES its tab: it listens to the finished chat lines the game hands out (the same lines
the main chat gets, already formatted by the game or by a chat addon) and adds the ones whose
channel that tab shows. The main chat changes only for tabs that were dragged off.
Dragged-off tabs (ChatTabs.lua): chatWinTorn[name] = true hides the tab's BUTTON in the main chat, the game keeps the
tab with its channels, so nothing is lost when the addon is off. The gap is closed by moving the next tabs' anchors; both
ways the game could lay out the row are handled (each tab on the one before, or all on the chat window), again after every
PerformLayout. Renaming or removing the tab in the game's menu is followed by comparing the tab names before and after.
While a tab is held the game moves the whole main chat with it (seen in game, .19): KeepChat stops that and puts the chat back,
and the game's OnMoveStop handler runs once more afterwards so it saves the old spot.
Offline test: test-chattabs.lua in the project files (build-qol-own-chat).
History: each tab's lines are kept for the hours you pick (1,000 lines at most per tab, per account)
and put back in the window after a reload or login. Saved text loses the line numbers a chat addon
puts in it (WithoutLineNumbers): they count anew at a reload and then point at other messages.
The game's own chat scroll bar
(ChatWindows.xml, same art and sizes), with its jump to bottom arrow. Like the main chat, the tab turns
gold when lines come in while you are scrolled up, and the bar hides when every line fits.
The game's own tab button on top,
the main chat's background color, opacity and font size, read again each time you hover a window.
Right-click the tab for the game's own tab menu (Create New Tab, Options...) for that tab.
Off means off: nothing is made or registered until the switch is first turned on.
The windows no longer belong to the game screen only. Like the main
chat they stay up behind menus (inventory, map, settings), and hide only while the main chat is
minimized. They followed the game's "minimize the chat" scenes (the Esc menu is
one), but Albert's main chat stays up there, so they now follow the main chat itself: hidden
while it is minimized, back when it comes back.
Background darkness: above 0 an even black texture takes the place of the game's art (57% dark, faded at the
top), on the window and not on the fading frame, so the idle fade cannot wash it out.
Match the main chat (chat windows and loot history): the files and colors are read from ZO_ChatWindowBg
(GetCenterTextureFileName and friends), compared once a second while a window matches and copied again when they changed,
so pChat, PerfectPixel and the game's sliders are all followed. No hook: SecurePostHook refuses a control ("table
expected, got userdata"). The edge size cannot be read: art that is not chat_bg_* is copied without its edge.
The color getters give the alpha times the window's current fade (measured on screenshots: 0.84 at rest became 0.84 x 0.84
= 70%), so Unfaded() divides it out.
PerfectPixel paints 63% black there at
every login; the game's Social settings page then sets the center color back to full (its Minimum Transparency
slider calls SetMinAlpha when it is only shown), so the main chat turns dark until the next reload.
```

## Werewolf.lua

Ideas from Lykeion's Aware Wolf (credited in the README and ESOUI page). Our own code.

- While a switch is on, only the werewolf state and arriving somewhere are listened to. Everything else starts when you
  turn into a werewolf and stops when you turn back. The hooks are made once, at first need, and return at once after that.
- Hold to confirm: the game notes the key going down (ZO_ActionBar_OnActionButtonDown) and asks
  ZO_ActionBar_CanUseActionSlots when you let go. Saying yes to the hook there drops the press. The button is told it is up,
  or it would stay drawn as pressed. LibFury's rotation bar hooks the same question; either one may drop a press.
- The game's trail names the key (ACTION_BUTTON_3). A gamepad asks once per press with no "down" before it, so it is left alone.
- Two switches share this: Pounce, and the ultimate that turns you back. HELD says which skill belongs to which.
- Pounce turns into Carnage close to the enemy, the ultimate into Rampage at full Fury. Both have ids of their own and are not
  held. The id on the key and the id it works as right now are both looked up, in case the game changes only one of them.
- Feeding prompt: hidden for some seconds (wolfHungerWait) after each direct hit while in combat, then the game looks at the synergy again.
  It is known by its icon, because the game gives addons no id for the synergy on offer.
- Feeding Frenzy first: the game's own priority for one synergy. Set in wolf form only, and taken back after it, so in human
  form the order is the game's.

## CloudrestSwap.lua

Above `local QOL = FurysQualityOfLife`:

```text
Fury's Quality of Life - Cloudrest bar swap
Idea from AdvancedLockWeaponSwap by andy.s and Immortalized007 (credited in the
README and ESOUI page). Our own code.

In Cloudrest, Voltaic Overload punishes every bar swap while it lasts. When it lands you swap
once, to your less important bar; after that one swap, the bar swap is locked until Voltaic
Overload fades, so a second swap by habit can't happen.

How the lock works: the swap key asks whether the skills window is open; there it only flips
the bar being edited, and that flip asks ACTION_BAR_ASSIGNMENT_MANAGER:CanCycleHotbars().
While locked, both answer so the key does nothing. The skills window answer is only changed
for the few seconds of the lock and put back right after.
Off means off: events only inside Cloudrest with the switch on; the hook is made on first use.
```

## CombatLog.lua

Above `local QOL = FurysQualityOfLife`:

```text
Fury's Quality of Life - combat log
Idea from Easy Stalking by muh (credited in the README and on the ESOUI page). Our own code.

The game's own encounter log (the /encounterlog command) writes every hit, heal and buff of a
fight to Documents\Elder Scrolls Online\live\Logs\Encounter.log, for tools such as Combat
Metrics websites. Each zone change, this turns it on in the kinds of places you picked
(dungeons, trials, arenas, the Endless Archive, houses, battlegrounds, Cyrodiil, Imperial
City) and turns it off again when you leave, but only a log this addon started: a log you
started yourself is left alone. Dungeons, trials and arenas each have a normal/veteran
choice (both, veteran only, normal only). It turns on by itself, or asks each time.
Plus a key, /qol log, and a small "LOG" marker on screen while it records.
```

## CommandCenter.lua

Above `local QOL = FurysQualityOfLife`:

```text
This addon's tile in Fury's Command Center (an optional addon): one light for anything in
this addon that needs you. It looks only at the features you turned on:
  queue alert on:           a group finder queue is waiting for you to accept
  fishing alert or bait on: no bait left in your bag
  lock buttons on:          something you are wearing is not locked
A second tile, "Combat log on", lights while the game's combat log records.
The Command Center counts it every few seconds. Without it installed, nothing here runs.
```

## CraftOrder.lua

Ten files, in load order:

- CraftOrderCOD.lua: which part of the tip a mail asks for.
- CraftOrderGlyphs.lua: reads glyphs, compares them, finds their runes.
- CraftOrder.lua: reads an order, keeps the accepted ones, shares the crafted pieces out.
- CraftOrderMail.lua: mails them.
- CraftOrderQueue.lua: what is left to make, and the requests to LibLazyCrafting at an open station.
- CraftOrderNeeds.lua: materials of a pasted order, and why a station could not make a piece.
- CraftOrderAsk.lua: the pop-ups (question at a station, "Order ready", mail without C.O.D.) and the button row.
- CraftOrderStops.lua: the way through an order, stop by stop, and what to do now.
- CraftOrderPanel.lua: the small panel that shows it.
- CraftOrderWindow.lua: the window (pending orders, divider, completed orders), and the choices for an order
  by its stage.
- CraftOrderNew.lua: the New order pop-up.
- CraftOrderGuide.lua: Start here, eight steps from the Discord order to the C.O.D. mail.

Above `local QOL = FurysQualityOfLife`:

```text
Fury's Quality of Life - Crafting order
Reads the one-line order code that the Fury's Crafting Discord bot posts and has each piece
made through LibLazyCrafting. Paste the Discord message into the box, press Add.

The code: LSC1;@name;CP160;quality;style;tip|piece|piece...
  w1-w3 = slot,weapon,set,trait,enchant[,quality,style]   weapon 1 axe ... 7 dagger, 8 bow,
          9 inferno, 10 ice, 11 lightning, 12 resto, 13 shield
  a0-a6 = slot,weight,set,trait,enchant[,quality,style]   head, shoulders, chest, hands, waist,
          legs, feet; weight 1 light, 2 medium, 3 heavy
  j0-j2 = slot,set,trait,enchant[,quality]                necklace, ring, ring
set = game set id (= LibLazyCrafting set index), trait = ITEM_TRAIT_TYPE, enchant = the enchant
id of LibLazyCrafting's glyph list, quality 1-5, style = game style id (0 = crafter's choice).
  g,slot,enchant[,quality]                               a glyph by itself; the slot is not used
A piece's own quality/style win over the header's. Level "CP160" or a plain level ("50").

How: LibLazyCrafting makes the item link of each piece (getItemLinkFromParticulars) and crafts it at the
station. It is optional: without it the window says what is missing. Without an open order nothing is
built or registered until the window opens.

Accepted orders are the queue: they are saved, the library's own requests are not. At every station our
requests are taken back and sent anew from what is left, and switched off when the station closes, so a
request that can't be made never holds up another addon. Only the account that took the order makes it.

Gear is made without its glyph. order.begun keeps the unique id of the new piece; it is then improved,
and its glyph is made at any enchanting table and put on by the library. A glyph that already lies in the
backpack is used first. order.made = finished once, so a piece that is sold or traded is not made again
unless "Make lost pieces again" is pressed. Orders from before order.gear existed only get their loose
glyphs made; their gear was queued in another addon.

COD (CraftOrderCOD.lua): every mail asks for its pieces' share of the tip, the last mail for the rest. It goes by pieces,
not by mails, because nobody knows how many mails an order takes when pieces are finished on
different days. order.cod keeps what was asked, with the amount the crafter typed when they changed
it. An order partly mailed without order.cod (plain mail, or a build before the split, whose first
mail had the whole tip) is never offered COD. A tip with less gold than mails: 1 gold each until it
is used up, then plain.
```

## Crux.lua

Above `local shownOn = {}        -- label -> the count it shows, 0 when hidden`:

```text
Puts the crux count on `label` when the skill uses crux and you have some. Used by our
Both bars too. Returns true when it shows.
The label is only touched when the number on it changes (this is asked ten times a
second for every slot of the Both bars).
```

## Dungeons.lua

Above `local QOL = FurysQualityOfLife`:

```text
Fury's Quality of Life - Dungeon A to Z
Idea from DungeonOrder by KrykiZZ (credited in the README and on the ESOUI page). Our own code.

The game sorts the dungeon list of the group finder once, when the UI loads. With the switch
on, the normal and veteran dungeon lists are put in A to Z order by the game's own dungeon
names, so it works in every game language. Random dungeon entries stay at the top, as they
are now. With the switch off again, the game's own order comes back.
A second switch shows dungeons that come with a DLC or chapter in gold.
A third adds "(daily)" after today's three pledges (Pledges.lua).
```

## Fishing.lua

Above `local QOL = FurysQualityOfLife`:

```text
Fury's Quality of Life - fishing
Four comforts, each with its own switch:
  Bite alert   a sound and a flash on screen the moment a fish is on the line
  Right bait   when you look at a fishing hole, the bait that fits its water is chosen, and
               of the baits that fit, the one you have the most of
  Bag warning  a line and a sound when the bag is nearly full at a bite
  Rare fish    a callout when a rare fish lands in the bag

How the bite is seen: the game uses up one bait at the moment a fish bites. The bait can be
in the backpack or in the craft bag, so it is watched two ways: the count of the chosen bait
is read several times a second, and bag changes of a bait are listened for. Either one
dropping by one while the game world is on screen (no menu open) is the bite.
/qol fishdebug prints what both see while it is on, to check this in game.
```

Above `local function BestBait(water)`:

```text
Right bait
The bait to use for a water: of the baits that fit, the one with the most in the bag. With
none of them, Simple Bait if there is any. Returns lure index, name, count, isSimple.
For a water that takes any bait: Simple Bait first, then the bait with the most in the bag.
```

## Food.lua

Above `local QOL = FurysQualityOfLife`:

```text
Fury's Quality of Life - food: eat again before the food buff runs out, and reminders to eat
when you arrive somewhere without one.
Idea for the auto eat from Wizard's Wardrobe by STUDLETON, ownedbynico and JN_Slevin
(credited on the ESOUI page and README). Our own code.

Auto eat only eats what you chose. It follows your food buff: when the buff gets low (or has
run out), it eats the food that gives that same buff, a food it saw you eat. Eat a different
food and it follows the new buff. With no buff it knows of, or none of that food left, it eats
the default food picked for the Group Finder role (foodTank, foodHealer, foodDps: item ids, 0 =
none). Without one it reminds you to eat, 3 times at most after each load screen.

Your own food counts only in the role you ate it in, once the new role has a default food. Going
in or out of a dungeon or trial forgets it, so each run starts fresh; with Everywhere else ticked,
only when the role has a default food.

Where to eat: one check box per kind of place. "When a fight starts without food" works in every
place: first the key in the fight (FoodKey.lua), and without a bite it eats once that fight is over.

Which buffs count as food: LibFoodDrinkBuff (a required library) knows nearly every
food and drink. A food the addon saw you eat counts too.

Experience drinks and buffs (Psijic, Aetherial and Mythic Aetherial Ambrosia, experience
scrolls, event experience buffs) are never food. A food is only learned from really eating it
(one left the bag while you were not at a merchant, bank, mailbox or the like).

Eating uses the game's UseItem, which addons may only call outside combat. So it never eats
in combat, while dead, or more than once every 5 seconds; after a fight it eats at once.
```

Above `local XP_BUFFS = {`:

```text
Buffs that raise experience gained. They last as long as a food buff and some come from a
drink (the Ambrosias), but they are not food. The numbers are the game's ability ids for:
Psijic Ambrosia, experience scroll, anniversary cake, the three Crown experience scrolls,
Mythic Aetherial Ambrosia, Aetherial Ambrosia, and the Jester's Festival experience pie.
```

Above `local warnedAt = 0`:

```text
After each load screen, without a food buff: a reminder, then again every few minutes (you
pick how often), 3 at most, until you eat. Never in a fight or while dead: then it waits.
The No food warning gives them in dungeons, trials and the like, with a flash and sound;
Auto eat gives them wherever it eats, as a chat line.
```

## FoodKey.lua

```text
Tested in game Dec 31 2026: in combat SelectSlotItem (fill a wheel slot) is refused, outside it
works through CallSecureProtected; SetCurrentQuickslot works in combat, and the food is eaten with
the quickslot key.

Which slot: the food is looked up on the wheel first, wherever you put it. If it isn't there it goes
on a free slot, and foodWheel[character] = { slot, id } remembers that one. Only that slot is ever
filled again (another role's food), and only while our food is still in it. A full wheel is left alone.

Checked every 2 seconds by Food.lua's Tick, not while the mouse is free (you may be sorting the wheel),
and at once when a food is picked or the box is ticked. Turning the box off leaves the food there.

Auto eat waits while the food is your quickslot, so it can't eat a second one beside your key press.
```

## FurysQualityOfLife.lua

Above `FurysQualityOfLife = {}`:

```text
Fury's Quality of Life
Small comforts for everyday play, each one a switch on the settings page. Every switch starts
turned off, so the addon does nothing until you pick what you want.

Features so far:
  SelectAll.lua  a Select all button on the deconstruct screens
  Fishing.lua    a bite alert, the right bait for each fishing hole, bag warning, rare fish
  Alerts.lua     the shared sound-and-flash alert, the queue alert and accepting the ready check
  Locks.lua      lock or unlock everything the character is wearing
  Dungeons.lua   Dungeon Finder in A to Z order, DLC dungeons in gold
  CombatLog.lua  the game's combat log on in the places you pick, off when you leave
  ChatNotes.lua  chat log: what the game's own chat log leaves out; ChatNotesEvents.lua the events
  OwnChat.lua    chat times and copy: time, history and right-click copy for the game's chat
  ChatCopy.lua   chat times and copy: the copy window
  ChatWords.lua  chat times and copy: web addresses, words that light up, sounds, repeats, channel per tab
  ChatStyle.lua  chat times and copy: names, brackets and guild numbers of a line, the game's channel colors
  ChatArt.lua    chat windows: the game's background art and the look of the main chat
  ChatTabs.lua   chat windows: tabs dragged off the main chat and back
  ChatLook.lua   chat times and copy: size, fades and darkness of the main chat window
  GroupNames.lua @names in the group window and leaderboards
  Callouts.lua   chest and heavy sack callouts in the group chat box (you press Enter)
  WhoPulled.lua  who pulled, in your own chat window
  RunSummary.lua  score card at the end of a dungeon, trial or other instance
  GroupShare.lua  sends your damage and healing to your group (LibGroupCombatStats), when its switch is on
  ActionBars.lua our own two-row action bar: both bars, both ultimates, timers (the slots and the window;
                 ActionBarsPaint.lua what each slot shows, ActionBarsRefresh.lua the redraw and on / off)
  Crux.lua       the crux count on skills that use crux
  Stacks.lua     stack tracker: crux, Bound Armaments, Molten Whip, Grim Focus, Flame Skull, Fetcher Infection
  Armory.lua     your look saved and put back with each armory build
  Bind.lua       bind set pieces for the Set Collection
  GameSettings.lua  game settings the menus don't show
  Food.lua       eat again before the food buff runs out; warning when you arrive without food
  FoodKey.lua    a fight without food: the food is your quickslot for 5 seconds, a pop-up names the key
  Repair.lua     repair your gear with repair kits
  Charge.lua     charge your weapons with soul gems
  Pets.lua       put your pet and companion away in trials and other group content
  Reminders.lua  research and riding reminders for this character
  Automation.lua fewer pop-ups (mail, leave group, large group, travel to leader, wayshrine, locked items),
                 friend chat lines, looting while sneaking, close books
  AutomationRuns.lua  Open all and Fillet all, bonus containers and fish as they land, the buttons under the bag
  Stickerbook.lua  Stickerbook queue: tick the dungeons with missing set pieces, quests or pledges
  CloudrestSwap.lua  Cloudrest bar swap: one swap during Voltaic Overload, then locked
  Werewolf.lua   hold to confirm, feeding prompt, Feeding Frenzy first; only in wolf form
  ChatWindows.lua  up to three extra windows, each a copy of one chat tab, with history
  HudPiece.lua   one movable piece on the game screen, shared by the next three
  GroupFrames.lua  group frames (tanks, healers, damage; trials in two columns) and group companions
  ResourceBars.lua your health, magicka and stamina with numbers and percent, name, CP and progress
  SidePanel.lua  side panel: assistant (by kind), companion, role, normal/veteran (SidePanelButtons.lua the
                 other buttons, SidePanelLayout.lua the panel itself and on / off)
Ideas from Kyzderp's Derps by Kyzeragon (credited on the ESOUI page only):
  QuestTracker.lua  hide the quest tracker in trials
  Rapport.lua    a chat line when your companion's rapport changes
  GearCheck.lua  gear check on arrival: empty slots, set pieces, mundus, armor weight for your role; Link my gear (/flinkgear)
  QuickPicker.lua  a clickable box for each slot of the quickslot wheel
  Tome.lua       claim Tome challenge points at once
  (bonus containers opened as they land: Automation.lua)
```

Above `local START_INTRO = GetString(SI_FURYSQUALITYOFLIFE_SMALL_COMFORTS_FOR_EVERYDAY_PLAY_EVERYTHING)`:

```text
The main window: Start here and the settings in one. Pick a feature on the left; on the
right, what it does comes first and its settings right under it. Each part of the guide below
names the box of the settings page it belongs with (box), and a title when a feature has more
than one part. "Overview" is the first entry of the menu. The window itself is T.SettingsWindow
in LibFury; its gear opens the game's settings page.
```

Above `local function Help()`:

```text
Slash commands
The troubleshooting commands (binddebug, chargedebug, fishdebug, fooddebug,
lightsdebug, rundebug, sackdebug, stickerdebug, armorycheck, writcheck) still work but are
no longer listed here; the README has them.
```

## GameSettings.lua

Above `local QOL = FurysQualityOfLife`:

```text
Fury's Quality of Life - hidden game settings
Idea from Advanced Game Settings by @code65536 (credited in the README and on the ESOUI
page). Our own code.

A few of the game's own settings that its menus don't show on PC: the frame rate limit,
skipping the logos at start-up, detail texture maps and the game language. They live in the
game's UserSettings.txt, so they are the same for every character and stay set even if this
addon is turned off. Nothing here changes until you change it: the settings page shows what
the game has now.
(The background frame rate limit and the energy-saving screen dim used to be hidden too; the
game now has them under Settings > Video > Display.)
```

## GameWindows.lua

Above `local QOL = FurysQualityOfLife`:

```text
Fury's Quality of Life - the game's own windows in Move my windows
Every
window of the game's own Edit HUD (Esc menu, Beta) shows as a box here too, read from the
game's list (HUD_MANAGER). A drop saves through the game's own Edit HUD save, the same way its
editor does, so the two always agree. Right-click a box: back where the game had it. The
banner's "Game windows" button shows or hides all game boxes (saved: sv.moveGameHidden).
... "I only see them in trials". The game's Edit HUD (Esc menu) moves
most game windows, but not these three, so Move my windows shows a box for each:
  prompts  ready checks, votes, group invites, "Revive @name" (ZO_PlayerToPlayerArea's prompts)
  revive   the round revive bar while you are revived or revive someone
  death    the panel with the soul gem and wayshrine buttons when you die
Drag a box and the game's window goes there. The place is saved against the screen's edge or
center the game uses for it, so it holds at any screen size. Nothing is changed (and no event
is listened to) until you move one; Reset places puts them back where the game had them.
```

## GearCheck.lua

Above `local QOL = FurysQualityOfLife`:

```text
Fury's Quality of Life - Gear check
Idea from Kyzderp's Derps by Kyzeragon ("Anti-Spud"; credited on the ESOUI page only). Our own code.

When you arrive in a group dungeon, trial or arena (and, with its own tick, when the queue pops),
one small pop-up lists anything about your gear that looks wrong. Nothing wrong: nothing shows.
What it checks, each with its own tick:
  empty gear slots (the back bar only once it is unlocked, and not with the Oakensoul Ring)
  sets short (2 to 4 of 5, 1 of 2) or over (6 of 5), on the bar where the set does best;
  with a mythic on, one set one piece short alone is normal and shows nothing
  no mundus stone (asked from the game, every client language)
  armor weight for your group finder role:
    tank: fewer than 4 of 7 armor pieces heavy; damage or healer: 4 or more heavy ("tank gear?");
    otherwise, Stamina highest wants mostly medium, Magicka highest mostly light (4 of 7 or more)
Never in a fight: it waits for the end of it. One check per arrival: a reload inside doesn't
count as arriving. At a queue pop the game's ready check is on screen, so it says it in chat and
with a short flash instead of a pop-up.
Off means off: nothing is registered until the main switch is on.
```

## GearSets.lua

Above `local QOL = FurysQualityOfLife`:

```text
Fury's Quality of Life: gear sets at the bank.
Albert ("I would like this in QoL ... I don't want people to have to get the whole armory addon
just for this feature"): the gear sets, carry kits and groups of LibFury (LibFury.Gear), with
the small side window at the bank (Wear, Take out, Store), the right-click Add to a gear set and
Gear keys 1 to 5. The same list Fury's Armory Toolset shows, when it is installed. The work and
the windows are LibFury's; this file only turns it on and off. Off means off: LibFury listens to
nothing while no addon has it on.
```

## GroupFinder.lua and its parts

The parts share the table `QOL.GF`. Read the one for what you are fixing:

- `GroupFinderListings.lua`: what a listing says (roles, titles, hidden words), read from the game.
- `GroupFinderRows.lua`: the rows, their tips, right-click menu and applying.
- `GroupFinderWindow.lua`: the window, its icons and menus, and the pop-up for a new group.
- `GroupFinderTools.lua`: the strip beside the game's Create / Edit panel (saved listings, repost).
- `GroupFinder.lua`: searching, events and turning it on and off. It loads last.

Above `local QOL = FurysQualityOfLife`:

```text
Fury's Quality of Life - Group finder window
fit to QoL and Fury's theme. Idea from GroupFinder+ by
@Atharti (credited on the ESOUI page only). Our own code, written from the game's own API.

A tiny window on the HUD that lists the game's group finder listings as they post, so you can
join without opening the group finder. No title bar, no backdrop: a top row of icons (category,
Normal/Veteran, your role, groups found, role column heads) and one 18 px row per group.
Double-click a row to apply (the game's own apply dialog), right-click for more.

The search is the game's own: the same filter and the same search manager the game's Group
Finder uses (nothing of the game's is hooked). While the game's Group Finder is open we leave the
search alone; when it closes we put our category back and search again.
Off means off: nothing is made or registered until the switch is first turned on.
```

Above `local gameLongSearch`:

```text
The board searches at login and every 30 seconds. When the server
answers one slowly, the game puts "This is an unusually long search." in its corner alerts, though
you never opened its Group Finder. While the board is on, that one line stays quiet unless the
game's own Group Finder is open. The game's handler is put back when the board is turned off.
```

Above `local DRAFT = GROUP_FINDER_GROUP_LISTING_USER_TYPE_GROUP_LISTING_DRAFT`:

```text
Listing tools: a strip that floats beside the game's own Create / Edit panel of
the Group Finder (left of it, nothing put inside the game's window). Saved listings with
"Last listing" first, Fill in, Repost, Save, Delete, and color buttons for the title and the
description. Every listing you post is kept as the last listing; the Repost key posts it again.
```

## GroupFrames.lua

Above `local QOL = FurysQualityOfLife`:

```text
Fury's Quality of Life - group frames and group companions
Idea from Bandits User Interface by secretrob and Hoft (credited on the ESOUI page and in the
README). Our own code.

Group frames: one row per group member, tanks first, then healers, then damage. Each row has
the role icon (in the role's color, so it never depends on color alone), the @name, CP or
level, and health in points and percent; the bar is filled in the role's color. Out of support range the
row fades; a dead member's bar turns black with a skull and "Dead", with an optional sound.
Up to 4 members: one column with two lines per row. 5 to 12 (trials): two columns of 6.

Group companions: every companion in your group (yours too), with its owner's @name beside
its name, level and health. Solo, your own companion. A downed companion's bar turns black.
Its rows are also read again every half second while a companion is shown (2026.12.25.11): Albert's
bar stood still in a fight, and why the game's health events were not enough is not proven.

Nothing runs while both are off: no events, no controls are made until one is turned on.
```

Above `local HORN_ICON = "esoui/art/icons/ability_ava_003_a.dds"`:

```text
A horn icon on
every member who has a horn buff right now.
It looks for the horn buffs themselves. Before, any raised max
magicka or stamina lit it (sets, other buffs), so it showed with no horn up. Buff ids: War Horn
38564, Sturdy Horn 40221, Aggressive Horn 40224 (cast 38563/40220/40223), the same ids
LibCombat and Hodor's Reflexes use.
Idea from Bandits User Interface's group buff icons (credited on the ESOUI page).
```

## GroupNames.lua

Above `local QOL = FurysQualityOfLife`:

```text
Fury's Quality of Life - @names in the group window and leaderboards
Idea from Group User ID by @Jarva and @Masteroshi430 (credited in the README and on the
ESOUI page). Our own code.

On PC the group window and the leaderboards show character names. With these switches on
they show @names instead, whatever the game's own name setting says, and hovering the name
shows the character name. Three switches: the group window, the leaderboards (trials,
arenas, Endless Archive, battlegrounds, Tales of Tribute, Cyrodiil), and the Alliance War
Emperor list.
Each one wraps the game's own row setup: the game fills the row first, then only the name
is swapped.
```

## HouseEditor.lua

Above `local QOL = FurysQualityOfLife`:

```text
Fury's Quality of Life - House editor, the work (round 2)
Moves placed furniture exactly: one item, a group, a layout pattern, the helpers quick setup,
and backups of where everything stands. The window is in the other HouseEditor files.
Nothing here runs or is registered until the feature is on and you are in a house where you
may edit (HouseEditorKeys.lua starts it).

Game facts used:
  HousingEditorGetFurnitureWorldPosition(id) -> x, y, z in cm, y is up
  HousingEditorGetFurnitureOrientation(id) -> pitch, yaw, roll in radians
  HousingEditorGetFurnitureLocalBounds(id) -> min/max x, y, z in METERS, from the item's own spot
  HousingEditorRequestChangePositionAndOrientation(id, x, y, z, pitch, yaw, roll)
  HousingEditorRequestItemPlacement(bag, slot, x, y, z, pitch, yaw, roll) places from a bag
  HousingEditorRequestCollectiblePlacement(collectibleId, x, y, z, pitch, yaw, roll)
  HousingEditorRequestRemoveFurniture(id) puts an item away
  EVENT_HOUSING_FURNITURE_MOVED / _PLACED / _REMOVED tell when the game has done it
  GetPlacedFurnitureLink(id, style) -> item link, collectible link; the one that does not apply is ""
  GetCollectibleIdFromFurnitureId(id) is only right for a collectible: for an item it gives the low
  half of the furniture id (seen in a real saved backup: 384 of 408 items)
Yaw turns around the up axis: a spot (x, z) turned by a becomes
(x cos a + z sin a, -x sin a + z cos a), and an item turned with it gets yaw + a. Your view
heading h looks toward (-sin h, -cos h); your right is (cos h, -sin h).
```

Above `local queue, at, moved, failed, missing, onFinish`:

```text
Requests: one at a time. The next one goes out when the game says the last one is done (or
after WAIT), never sooner than PACE. A refused request is tried again. Every batch can be undone.
A request m: a move { id, x, y, z, p, yw, r }; kind = "place" { itemId or collectible, x .. r }
(the item comes out of a bag; m.newId is its id once it stands); kind = "remove" { id }.
```

## HouseEditorMarks.lua

Above `local QOL = FurysQualityOfLife`:

```text
Fury's Quality of Life - House editor, marks in the world
A ring on the floor around every picked item with its number above it, a gold ring around the
item the Item tab works on, and dashed rings that show where a layout would put things before
anything moves. Own textures (Art/HERing, HEDash, HENumbers). Nothing is built until the first
mark is asked for, and the small timer that turns the numbers toward you runs only while a
number shows.

Game facts used: a texture control with Create3DRenderSpace() is drawn in the world;
Set3DRenderSpaceOrigin takes WorldPositionToGuiRender3DPosition(x, y, z) (world cm in, meters
out); Set3DLocalDimensions is its size in meters; a pitch of 90 degrees lays it flat. Labels
cannot be drawn in the world, which is why the numbers are a picture (1 to 64, 8 by 8).
```

## HouseEditorWindow.lua and its parts

The parts share the table `HE.UI` (`U` in the code). Read the one for what you are fixing:

- `HouseEditorParts.lua`: what every tab is made of (buttons, boxes, rows, the status line).
- `HouseEditorNudge.lua`: the nudge buttons, and the small window that has only those.
- `HouseEditorLinks.lua`: what is linked to an item (moves along, keeps its place), and Snap. No window.
- `HouseEditorArrange.lua`: where the Helpers tab puts each helper (horseshoe, storage wall, row). No window.
- `HouseEditorItem.lua`, `HouseEditorGroup.lua`, `HouseEditorLayout.lua`, `HouseEditorHelpers.lua`,
  `HouseEditorBackups.lua`, `HouseEditorCopies.lua` (Other house): one tab each.
- `HouseEditorWindow.lua`: the frame, the tab bar, the How do I tab, and when the window shows.
- `HouseEditorKeys.lua`: entering and leaving a house, the keys, and turning it on and off. It loads last.

A tab puts its builder in `U.makers.<tab>`; the window calls it the first time it is made.

Above `local QOL = FurysQualityOfLife`:

```text
Fury's Quality of Life - House editor window (round 2)
Seven tabs: How do I (what to press for the common jobs), Item (one item, exact numbers and
nudges), Group (pick many, move them together), Layout (lay the group, or items straight from
your bags, out in a pattern), Helpers (assistants and storage in front of you), Backups and Other house (copies).
A small window with only the nudges takes its place when you want to see the house.
Works in any house where you may edit furniture. It opens beside the game's housing editor
(when that choice is on), from its key, /fhouseeditor, and the side panel button in houses you
own. It shows only on the game screen and the housing editor, never over menus.
Nothing is built or registered while the feature is off; while on, only a zone check runs
until you enter a house where you may edit. The work itself is in HouseEditor.lua, the marks
in the world in HouseEditorMarks.lua.
```

## HouseLights.lua

Above `local QOL = FurysQualityOfLife`:

```text
Fury's Quality of Life - House lights
Turns every light and other on/off furnishing in the house you are in on (or off), one at a
time, paced so the server keeps up. Our own code.

How it knows "on": a furnishing with more than one state names each state (the same names the
game shows when you preview it). A state named like the game's own "On" is on, one named like
"Off" is off. A furnishing with exactly two states and other names (Lit/Extinguished, Turned
Up/Turned Down) is on in its first state. With three or more states: when all but one share a
name (Inactive, Active, Active) the odd one is off; a Dueling Mat is on at the range
picked in the settings (sv.houseMatRange) and off at Inactive (at any other range the light switch counts it as off); anything else (weather, time of day) goes back to its first state either way. Needs the owner's or a decorator's rights; the game's own words say why when not.
Nothing runs until you press a button, a key or type the command.
```

Above `local DUELING_MAT_IDS = { [10589] = true }`:

```text
The on and off state indexes (0-based, as the game counts states); off is nil when the
furnishing has no plain off state. "On" counts as any state that isn't off, so a light with
several on stages (dim, bright...) counts as on in each of them.
Dueling Mat, by its furniture data id.
```

Above `if IsDuelingMat(furnitureId) then return QOL.SV().houseMatRange, numStates - 1 end`:

```text
Stages that all differ. Dueling Mat: on = the picked range
(0 all, 1 close, 2 mid, 3 far), off = Inactive (4, last). Everything else (Sacred Hourglass of Alkosh, Kynareth's Icon of Storm
Control): back to its first state for both on and off, so the house keeps its own weather
and time of day.
```

Above `local function DebugLine(id, numStates)`:

```text
/fqol lightsdebug: every furnishing here with more than one state, its state names, which one
it is in now and the on/off states House lights picked, so a furnishing that misbehaves can be
looked at. Furnishings with three or more states come first and all show; two-state
ones fill up to 30 lines.
```

## HudPiece.lua

Above `local QOL = FurysQualityOfLife`:

```text
Fury's Quality of Life - one movable piece on the game screen
Shared by Group frames, Group companions, Resource bars and the Side panel. Each piece is a
top-level window that only shows on the game screen (with or without the mouse cursor), never
in menus, with the shared "Unlocked: drag to move" frame from LibFury (T.Hud) while it may move.

local piece = QOL.HudPiece(name, keys, defaultAnchor)
  keys           the saved field names: { x = "...", y = "...", move = "..." }
  defaultAnchor  { point, relativePoint, offsetX, offsetY } against GuiRoot, used until moved
piece.Show(on)        adds or removes the piece from the game screen
piece.Place()         puts it where it was saved and applies the move switch
piece.DragFrom(c)     a drag that starts on child control c moves the whole piece (while unlocked)
The place is saved as the window's top left corner, in pixels from the screen's top left.
It was the center, so a window that grows or shrinks (group frames: 12 sample
rows while moving, 1 row solo) moved away from where you put it. An old center is turned into
the corner once, at the size the window has then.
```

## LeadSources.lua

Above `local QOL = FurysQualityOfLife`:

```text
Fury's Quality of Life: where each antiquity lead drops
Source: UESP, "Online:<Zone> Antiquities" pages, the lead= field of each antiquity
(https://en.uesp.net/wiki/Online:Antiquities_by_Zone, Apocrypha added), read 2026-12-09. UESP text is licensed
CC BY-SA 2.5 (https://creativecommons.org/licenses/by-sa/2.5/); this list is an adaptation of it
and is shared under the same license, credited on the addon page. Texts live in lang/en.lua (LEADSRC ids).
MAINTENANCE: after a new DLC, read those pages again and add the new antiquity ids.
```

## Locks.lua

Above `local holder, fragment, lockButton, unlockButton`:

```text
The two buttons on the inventory screen, under the weapons of the "Equipped" panel on the
left (keyboard interface). Shown only while their switch is on.
The buttons sit on a small window of their own, shown with the inventory screen. Up to
They were children of the game's character window (ZO_Character), and with them there
the stats panel on the right didn't show and other addons' icons on the gear slots got stuck.
```

## LootHistory.lua

Above `local QOL = FurysQualityOfLife`:

```text
Fury's Quality of Life - Loot history (.14: hover UI error fix)
A small window that lists what you get, like a chat tab: newest at the bottom, mouse wheel scrolls
back, item names are links (hover for the tooltip). It lists the same things the game's own loot
list does: new items in your bag or craft bag, quest items, gold and other currencies. Group
members' loot is a separate switch. The lines are kept (per account) through reloads and logouts.
Hiding the game's own list is the game's own setting (Settings > Gameplay > Items > Loot History),
switched from our box so it stays in one place. Its "Match the main chat" uses the shared compare in ChatWindows.lua.
Off means off: nothing is made or registered until the switch is first turned on.
```

QOL.WindowSpots() lists the chat windows and Loot History that are on (name, place, size), and
QOL.MoveWindows(spots) moves them at once. Fury's Account Sync calls both for its settings profiles.

## MoveMode.lua

Above `local QOL = FurysQualityOfLife`:

```text
Fury's Quality of Life - Move my windows (shared through LibFury)
One mode for every window Quality of Life puts on the game screen. It replaces the separate Move
switches: QOL.StartMoving() closes the settings, opens the game screen with the mouse cursor
("hudui", the game's own cursor mode) and unlocks every window that is turned on. A banner on top
has Done. Done, Esc or the cursor key go back to the game screen without the cursor; then
everything locks and the settings you came from open again. Opening another menu instead
(inventory, map...) only locks them.
The old saved fields (barMove, groupMove...) still drive each window; they are only ever on while
this mode runs, and are turned off at every load.
One Esc (or the cursor key) now ends the whole screen and opens the settings again.
It also opens with the cursor every time. Both fixes are, which this build needs.
```

## Pets.lua

Above `local QOL = FurysQualityOfLife`:

```text
Fury's Quality of Life - pets and companions away
In the places you pick (trials, group dungeons, arenas, the Endless Archive), your vanity pet
and your companion are put away when you ARRIVE. They come back out when you leave for anywhere
else. Pets wait for the end of a fight.
Only on arrival. For 10 seconds after arriving, one
the game brings out by itself while loading is put away too; after that, what you summon
stays. Dismissing really dismisses, so a companion the game only hid in a full group can't
pop back out on its own. Only your own companion: addons can't touch other players'.
```

## Pledges.lua

Above `local QOL = FurysQualityOfLife`:

```text
Fury's Quality of Life - today's Undaunted pledges
The game tells addons nothing about today's pledges until one is in your quest journal, so
this keeps the calendar itself. Each Pledge Master hands out their own dungeons in a fixed
order, one a day, the same for every player. The order comes from UESP's page
"Online:Undaunted Pledges" (https://en.uesp.net/wiki/Online:Undaunted_Pledges, CC BY-SA 2.5).
Idea for the "(daily)" tag from Bandits User Interface by secretrob and Hoft (credited).

WHEN A NEW DUNGEON COMES OUT: add it at its place in Urgarlag's list (as UESP shows it), then
set ANCHOR to a day you know and the three pledges of that day. Check: /qol pledges.
```

## QuestTracker.lua

Above `local QOL = FurysQualityOfLife`:

```text
Fury's Quality of Life - Quest tracker in trials
Idea from Kyzderp's Derps by Kyzeragon (credited on the ESOUI page only). Our own code.

The game's quest tracker (top right) is hidden while you are in a trial, and, with its own tick,
in group dungeons and arenas too. It comes back the moment you leave. It only hides it: your
tracked quest stays the same. Off means off: nothing is registered while the switch is off.
```

## QuickPicker.lua

Above `local QOL = FurysQualityOfLife`:

```text
Fury's Quality of Life - Quickslot picker
Idea from Kyzderp's Derps by Kyzeragon (quickslot keys) in the look Albert liked from Bandits
User Interface by secretrob and Hoft ("little stacked boxes of everything you had on your wheel
and you could click on the box you wanted"); both credited on the ESOUI page only. Our own code.

Small boxes on the game screen, one for each slot of your quickslot wheel, with the item's icon
and count. The current quickslot has a violet frame. Click a box to make it your quickslot. It
only PICKS the slot (the game's own SetCurrentQuickslot); you still use it with your own key, so
it never uses an item for you. Clicking needs the mouse cursor, like the side panel.
Off means off: nothing is made or registered until the switch is on.
```

## Rapport.lua

Above `local QOL = FurysQualityOfLife`:

```text
Fury's Quality of Life - Companion rapport
Idea from Kyzderp's Derps by Kyzeragon (credited on the ESOUI page only). Our own code.

One chat line each time your companion's rapport changes, that is when it likes or dislikes
something you did: "Mirri liked that: rapport up 45 (1,250, Friendly)." The words "up" and
"down" carry the meaning; the color is only extra. Off means off: nothing is registered while
the switch is off.
```

## Reminders.lua

Above `local QOL = FurysQualityOfLife`:

```text
Fury's Quality of Life - reminders: research and riding lessons, for the character you
are on. Fury's Character Toolset
keeps its own alerts for all characters; these are the small one-character version.

Research: a craft is named when it has an empty research slot AND traits still to learn, so a
craft with every trait learned is never named. Riding: a lesson is ready when the wait is over
and speed, stamina and carry are not all maxed yet.

When: once at login (a few seconds after the loading screen), when research finishes while you
play (the game's own event), and when the riding wait runs out (one timer for that moment).
How: each box has "Show it on screen as a pop-up" (on to begin with): a small game pop-up with
an OK button. Unticked, a chat line instead. Never shown in combat: it waits for the fight to end.

Off means off: nothing is registered until one of the two switches is on.
```

## Repair.lua

Above `local QOL = FurysQualityOfLife`:

```text
Fury's Quality of Life - auto repair with repair kits
Idea from Wizard's Wardrobe by STUDLETON, ownedbynico and JN_Slevin (credited in the
settings, README and ESOUI page). Our own code.

When a piece of gear you have on drops to the durability you pick (25% unless you change it),
it is repaired with a repair kit from your bag. A Crown Repair Kit (from the Crown Store)
repairs everything you have on at once; the ordinary kits (Petty to Grand) repair one piece
each. You choose whether Crown Repair Kits go first or only when the ordinary kits are gone.
Group repair kits are never used. Nothing happens in combat or while dead: it waits until the
fight is over or you are back on your feet. When gear needs a repair and there is no kit, an
optional warning says so (once, until you have kits again or change zones).

With "Gear in your bag too", damaged gear in your backpack (gear you took off) is repaired
with ordinary kits as well; a Crown Repair Kit only repairs what you have on.
With "Repair at merchants", talking to a merchant who repairs pays gold to repair everything,
worn and in your bag, at any durability, and a chat line says what it cost.
```

## ResourceBars.lua

Above `local QOL = FurysQualityOfLife`:

```text
Fury's Quality of Life - resource bars
Idea from Bandits User Interface by secretrob and Hoft (credited on the ESOUI page and in the
README). Our own code.

Your own frame: class icon, character name and champion points (gold) on top; then health,
magicka and stamina, always in that order, each with "current / max" on the left and the
percent on the right; under them a thin bar for your progress to the next champion point
(below level 50: to the next level). With "Hide the game's resource bars" on, ours are the only
ones on screen. Nothing runs while it is off.
```

## ItemQuality.lua

UI tweaks, "Item quality": the mark in lists, the line in item tooltips and the quality colors.

- **Colors.** The game keeps one shared color object per quality (plain, bright, dim). Only those objects are changed, so every list, store and addon that asks for them follows. GetInterfaceColor is never replaced: code that reads it directly keeps the game's colors. The game's own values are kept before the first change and put back when the switch goes off.
- **The sets** were chosen by simulating each type of color blindness (Machado 2009) and measuring the distance between every pair of qualities (CIEDE2000). Smallest distance, game colors first: green-blind 4 and 21, red-blind set 25, blue-blind set 24. Without any color vision only brightness is left and seven grays come close (5), so that set needs the mark. Generic is the game's set with a dark green epic and a red legendary.
- **Lists.** Each row type's setupCallback gets a hook after it, which also works when another addon wrapped that callback. The label remembers its plain text and our text, so a setting can change without running the game's row code again. Lists the game builds at the first opening (guild store, quickslots) are picked up then.
- **Tooltips.** Each method that fills an item tooltip gets a hook after it, and the item link comes from the same values. The tooltips of worn gear are filled inside the game, which only reports the slot, so their line is added once both are complete.
- **Not covered:** names in chat links, the large name in a tooltip (the game draws it, with its own color) and the Crown Store.

## RunSummary.lua

Above `local QOL = FurysQualityOfLife`:

```text
Fury's Quality of Life - Run Scorecard. Our own code.
A run is your time in one instance (dungeon, trial, arena, Infinite Archive, any instance but a
house or a battleground). It ends when you leave, when a trial is complete, or when a Group
Finder activity is complete. Then a score card shows (or waits for /fqol lastrun):
  - completion time, fight time, kills, deaths for each person (and where they died)
  - damage and healing for each person with their share of the group, averaged over fight time
  - a section for every boss fight (each wipe its own attempt) with damage per person, your
    share of the boss's health and the deaths in it
  - your own numbers, counted by QoL itself: damage done, biggest hit, critical hits, damage
    taken and hits blocked, time dead, experience
Groupmates' damage and healing come from LibGroupCombatStats (optional): each player's own
meter shares one number about every 2 seconds, per fight. Players who don't share show
"not sharing", and the shares count only the players who share.
Off means off: nothing is registered until the switch is turned on, and inside an instance only.
The run in progress is kept in saved settings (runNow), so a reload carries on with it.
```

## SelectAll.lua

Above `local QOL = FurysQualityOfLife`:

```text
Fury's Quality of Life - Deconstruct select all
A button next to the big item slot on every deconstruct screen of the keyboard interface:
blacksmithing, clothing, woodworking and jewelry stations, the enchanting table (extraction)
and the deconstruct-anything screen that assistants such as Giladil the Ragpicker open. One
click puts every item of the list on screen into the slot, through the game's own "add this
item" call, so the game's limits and its confirm pop-up stay in charge. It only selects:
nothing is deconstructed until the player presses the game's Deconstruct key.
Refine all on the Refine tab of the four smithing stations, a tick per screen,
six more kinds of item to leave out, best quality per kind (gear, jewelry, glyphs) and an
optional chat line with links of what went in.
```

Above `local TRAITS = {`:

```text
Traits to keep. One entry per trait name; armor, weapon and jewelry traits that
share a name (Nirnhoned, Infused, Training, Intricate, Ornate) are one. No companion
traits.
The key is what is saved (sv.keepTraits[key] = true), so it never depends on the game's language.
```

## Settings.lua and its parts

One file per group of the settings page: `SettingsCombat.lua`, `SettingsGear.lua`, `SettingsGroups.lua`,
`SettingsPopups.lua`, `SettingsUpkeep.lua`, `SettingsWorld.lua`. Each has one function per box,
`B.<Box>()`, that returns the box. `SettingsParts.lua` has the short makers they use (a switch, a
note, a sound list). `SettingsKinds.lua` sorts every box into the six kinds of help: one row per feature, with
the saved field behind each small button named in its KINDS table (a box that is in no row lands in the last kind,
whole). Its INFO table holds what each row's card tells besides the settings: how it works, slash commands, keys.
A new command or key goes there (and, unless it is for troubleshooting, in COMMANDS in `FurysQualityOfLife.lua`), a
feature without settings gets a box with no switch: every feature has to be in the window. `Settings.lua` loads last and puts the page and the window together from those kinds.

A new box: add its function to the file of its group, and its name to `QOL.GROUPS` and to the box
list in `Settings.lua`. The order of that box list matters: the Start here guide reads it.

Above `QOL.GROUPS = {`:

```text
The features in six groups, on this page, in the main window's menu and in the Start here
guide. Inside a group the boxes are sorted A to Z by the shared code. A feature that is in no
list lands in the last group.
A sixth group, "Pop-ups and prompts", for everything that answers or hides a
question or a line of the game's; Loot history and Sneak auto loot are with Gear and bags.
```

## SidePanel.lua

Above `local QOL = FurysQualityOfLife`:

```text
Fury's Quality of Life - side panel (one Assistant and one Companion button, load fix, Tools button, Emotes button, buttons A to Z)
Idea from Bandits User Interface by secretrob and Hoft (credited on the ESOUI page and in the
README). Our own code.
A seventh, House lights, between Emotes and Role, only in a house where you may
change the lights. An eighth, QoL Features (a menu of this addon's windows).
A small upright bar of six buttons on the game screen, A to Z: Assistant (a menu of the kinds
you own: banker, merchant, ragpicker, armorer, smuggler), Companion (a menu of the companions you
own), Difficulty (normal or veteran; click to switch, when you are allowed to), Emotes (your
favorite emotes), Role (your group finder role; click to pick another) and Tools (a menu of the
tools you own from Collections > Tools).
The buttons work with the mouse cursor out (the game's "show cursor" key, or any menu key).
Nothing runs while it is off.
```

Above `local function BackToGame()`:

```text
Assistant and Companion buttons: the icon of the one you have out; click for a
menu of every one you own (read from the game's collections, so new ones show up by
themselves). Pick one to summon it; picking the one that is out sends it away. The game says
why when one can't be summoned where you are.
After a pick, put the cursor away and go back to the game (as the game's own summon does).
Not while Move my windows is on: that keeps the cursor for dragging.
```

Above `QOL.ASSISTANTS = {   -- A to Z (2026.12.12.07)`:

```text
Assistant button: the menu lists the KINDS you own (banker, merchant, ...). Picking a kind
summons your assistant of that kind (the one picked in the settings, else the first you own);
picking the kind that is out sends it away. An assistant the game added after these lists
were made still shows, under its own name.
```

## SidePanelLayout.lua

Above `local TOOLS_FALLBACK_ICON = "EsoUI/Art/Inventory/inventory_tabIcon_tool_up.dds"`:

```text
Tools button: the tools you own from the game's Collections > Tools page
(Antiquarian's Eye and the like), A to Z with their own pictures. Pick one to use it; the game
says why when one can't be used (cooldown, wrong place). Tools is a page of the collections
book, not a collectible type, so the page is found through the Antiquarian's Eye, which is
always on it (the page exists whether you own the Eye or not). New tools show up by themselves.
```

Above `local FEATURES_ICON = "FurysQualityOfLife/Art/Icon.dds"`:

```text
QoL Features button: one menu of Quality of Life's own windows,
A to Z, so nobody needs to know a slash command. A window shows only while its feature is on.
The combat log line says whether the log is on now; picking it switches it. The tip also has
today's and tomorrow's Undaunted pledges.
```

Above `local EMOTES_ICON = "EsoUI/Art/Help/help_tabIcon_emotes_down.dds"`:

```text
Emotes button: there are far too many emotes for one menu, so the menu holds
only your favorites, A to Z, then "All emotes..." which opens the game's own Emotes window
(Help > Emotes, every emote by category). Right-click an emote there for "Add to side panel
favorites" (or "Remove ..."). Right-click a favorite in our menu to take it off.
Favorites are saved by emote id (sv.emoteFavs), one list for all characters.
```

## Stacks.lua

Above `local QOL = FurysQualityOfLife`:

```text
Fury's Quality of Life - stack tracker
Idea from the Stack Tracker of Combat Metronome by Darianopolis and barny (credited in the
settings, README and ESOUI page). Our own code.

One small row per class stack you turned on: a square box per stack that lights up with the
skill's icon, filling in from the bottom as the stack comes in, framed gold when all are full.
A row shows while its skill is slotted on either bar (or while you have stacks). Optional:
the time left as a number and as a bar, a warning (red, pulsing, a sound) when it is about to
run out, and a pulse or a sound when the stacks are full. Movable and sizable.
```

## Stickerbook.lua

Above `local QOL = FurysQualityOfLife`:

```text
Fury's Quality of Life - Stickerbook queue
Idea from Dungeon Queue 4 Stickerbook by tim99, votan and Antisenil (credited in the
README and ESOUI page). Our own code.

A drop-down next to the filter of the Dungeon Finder's dungeon list. Tick one or more lists
(the game's own multi-pick drop-down) and the dungeons they cover get ticked; you press Join
yourself.
Everything comes from the game itself, so new dungeons need no update:
  sets      the Set Collection: each dungeon has its own category, named like the dungeon
  quests    completed quests of the dungeon type, by the zone they were done in
  pledges   today's Undaunted pledges, from the pledge calendar in Pledges.lua
Off means off: nothing is made or hooked until the switch is first turned on.
```

Above `local QUEST_PLACE = {`:

```text
Dungeons with a completed dungeon quest (the quest that gives the skill point). A finished
quest reports the zone it was given in, which for most dungeons is the outside zone, plus a
point of interest: the dungeon itself. So a dungeon counts as done when its own zone id, or
its name, matches either one. 2026.12.08.11 matched by zone only, and that
ticked every dungeon.
Dungeon quests the game files with no place, or under the wrong dungeon (English quest name
-> dungeon). Found from Albert's /qol stickerdebug output and the zones in his skill point
list. The two Solstice quests are matched by name only (foundry -> Black Gem Foundry).
A new dungeon whose quest shows "(Zone /)" in /qol stickerdebug goes here.
```

## Surveys.lua

Above `local QOL = FurysQualityOfLife`:

```text
Fury's Quality of Life - Survey maps
Moved here from Fury's Inventory Ledger on Albert's word: "it needs to be in QoL".
Idea from Survey Zone List by bulton-fr (credited on the ESOUI page and in the README only).
Our own code, with every feature Survey Zone List has:
  a small list of the zones you hold survey reports and treasure maps for (kinds, surveys, maps),
  your own line format, sort, current zone first, surveys-only and maps-only filters,
  shown with the world map too, lock in place, a key and /qol surveys,
  at a survey spot: a node counter, what is left for the spot,
  and an alert (on screen and/or a sound) on the first or the last node of your last survey there.
Plus a "where" note per zone. Bag only to begin with; the bank and your other characters are
switches of their own. The bank is read from the game; other characters are remembered by
Quality of Life itself, each time one of them is played with that switch on.
Off means off: nothing is made or registered until the switch is first turned on.

Zone names come from the item names, and survey nodes are told apart by the English names of
the game, like Survey Zone List: the list needs the game in English.
```

## Tome.lua

Above `local QOL = FurysQualityOfLife`:

```text
Fury's Quality of Life - Tome challenges (fix .04)
Idea from Auto-Claim or Hide Tome Challenges by code65536 (credited on the ESOUI page only).
Our own code.

When a Tamriel Tomes challenge (weekly or seasonal) is done, its Tome Points are claimed at once,
so the "claim your reward" prompt doesn't sit on screen. It also claims anything left over when
you log in. One chat line says what was claimed. Off means off: nothing is registered while the
switch is off.
```

## Walkthrough.lua

Above `local QOL = FurysQualityOfLife`:

```text
Start here in LibFury's guide window (opts.dots, T.Guide): short steps, one big idea each, at most six real
switches with a plain line under each (hint), and a recap with three things to remember on the last step. It opens
the first time /fqol is typed on a new install, with the Start here button, the settings page and /fqol start.
Every switch reads and writes the same saved setting as the settings page; nothing turns itself on, and (suggested)
is only a word. T.Guide is made with the theme, so the file-level G is filled in when the guide is first shown.
The intro video's link is `video` in the window's options; no link, no button.
Move my windows brings the guide back on the same step.
```

## WhoPulled.lua

Above `local QOL = FurysQualityOfLife`:

```text
Fury's Quality of Life - who pulled
Idea and method from Who Pulled by @Duesentrieb (credited on the ESOUI page). Our own code.

Rebuilt on the original Who Pulled's method, after ours spammed "Pulled by you"
while a trial group was still gathering (our combat-event listeners fired on pre-buffs).

How it works, in group dungeons, trials and arenas:
 1. Only one thing starts it: you going into combat (EVENT_PLAYER_COMBAT_STATE). No fight, no line.
 2. It then waits for the first damage report through LibGroupCombatStats (optional library;
    most trial players run an addon that shares through it). A group member's report names them.
    Your own report never crosses the network, so it is held back by the learned gap between
    the two kinds of report before it may name you.
 3. The wait is learned: it starts at GROUP_MS + SELF_MS and moves a little toward each measured
    report time, kept in saved settings. Nothing in time: "couldn't tell who".
 4. The first answer wins. Its callbacks are registered at the combat start and removed at the
    answer, so nothing runs between fights.
 5. Once you have been out of combat for the length of the wait, it is ready for the next pull
    (a short drop out of combat between packs is not a new pull).
Switches: only boss fights, skip it when a tank pulled, hide "couldn't tell". The answer is
whoever's report arrived first (about every two seconds), so it is close, not a referee.
```

## FurysQualityOfLifeChecker (what is left of the addon checker)

The addon checker moved to its own repository, Fury's Addon Test Bench. This folder ships with a manifest,
its SavedVariables line and Data/Results.lua only, so the game still loads what the checker saved and the
new addon can take it over. No code. Don't add any.
