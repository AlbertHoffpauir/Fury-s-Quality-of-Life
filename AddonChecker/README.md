# Fury's QoL Addon Toolset

A Windows helper that reads an Elder Scrolls Online addon's files and lists what to fix, in three levels: **Must fix**, **Should fix** and **Tidy**. It also makes a fix list to paste into an AI assistant, or to work through yourself.

It reads code; it does not run it. A clean list means that none of these rules found anything. It does not mean that the addon works, that it is fast, or that it passes any site's review. Try every addon in game.

It is part of Fury's Quality of Life, and works on its own too: it needs neither the game nor Quality of Life.

**AI disclosure:** This helper's code was written with the assistance of AI, working from my designs and direction. I test every release before it goes up, and I maintain it. Please report problems in the Quality of Life comments on ESOUI or here on GitHub.

Version 1.2.3, a public test version. Rules 1.1.0, for game version 101051.

## Get it

1. Download [FurysAddonChecker.exe](https://github.com/AlbertHoffpauir/fury-s-quality-of-life/raw/main/downloads/FurysAddonChecker.exe). It is one file; there is nothing to unzip or install.
2. The file is new, so your browser may say it "isn't commonly downloaded". That is not a virus warning. In Edge, point at the file in the downloads list, click the **...** next to it and pick **Keep**. Edge then asks once more, "Make sure you trust FurysAddonChecker.exe before you open it". The big button there is **Delete**: click the small arrow on it and pick **Keep anyway**. If it does say a virus was detected, leave the file alone and please report it.
3. Put it anywhere outside your AddOns folder: the Desktop, Documents or a tools folder. An addon manager may remove anything it finds inside AddOns.
4. Double-click it. The first time, Windows may show a blue box, "Windows protected your PC". It shows that for programs it has not seen often, from a publisher it does not know; it does not mean that something was found. To go on, click **More info**, then **Run anyway**. If you would rather look first, the next part says where the source code is.

It needs Windows 10 or 11, and nothing else: it uses the .NET Framework that comes with Windows.

You don't have to take the .exe on trust. All of its source code is here: the window in [AddonCheckerExe](../AddonCheckerExe), the checks and the rules in this folder. The page in AddonCheckerExe says how to build the same program yourself. The checks also run as a plain PowerShell script, without the .exe: see [The command line](#the-command-line).

## Using it

1. **AddOns folder.** Found by itself: Documents\Elder Scrolls Online\live\AddOns, also when Documents is in OneDrive, also liveeu and pts. Press **Browse...** to pick another folder, or one addon's own folder.
2. **Addons to check.** Every addon in the folder, A to Z. Tick the ones to check. Libraries are listed too. **Select all** ticks them all; when all are ticked it reads **Clear all**.
3. **Checks.** The groups of rules. All are ticked at first.
4. Press **Check** (or F5). While more than one addon is checked, the button reads **Stop** with how far it is; Stop ends the check after the addon being read, and the list shows the addons checked so far. A stopped check saves nothing for the game.
5. **Results.** Level, File, Line, Rule and What to do. Click a header to sort by it. Hover over a row to see what was found and why it matters. Double-click a row to open the file.
6. **Copy fix list** and **Save fix list...** give the same list as text.
7. **Check again when a file changes.** While it is ticked, the ticked addons are checked again 2 seconds after one of their files is saved.

The folder, your ticks and the window's size are kept for next time.

## The fix list

```
FIX LIST: MyFirstAddon 1.0
Checked 2026-12-24 10:52 by Fury's QoL Addon Toolset 1.0.0, rules 1.0.0. 4 must fix, 6 should fix, 4 tidy.

For an AI assistant: fix every line below, in the file and at the line given. Change nothing else.
Keep what the addon does the same unless a fix says otherwise. Do the MUST lines first.
When done, list what you changed per file. This list comes from reading the code, not from running it:
the addon still has to be tried in game.

LEVEL	FILE	LINE	RULE	FOUND	FIX
MUST	(folder)	-	stray-file	Files that are not part of the addon are in its folder: Bars.lua.bak, debug.log.	Delete them, or keep them outside the addon folder.
MUST	Bars.lua	118	no-such-game-function	GetUnitHealthPercent is not a game function, and this addon does not make it.	Check the spelling against the game's list of functions. If it comes from a library, add that library to ## DependsOn.
MUST	MyFirstAddon.lua	42	global-name	UpdateBar is set as a global name.	Make it local (local UpdateBar), or put it in your addon's own table: MyFirstAddon.UpdateBar.
```

Tabs separate the columns. Paste the list into an AI assistant as it is: the lines at the top tell it what to do. Then read what it changed, and try the addon in game.

## The levels

- **Must fix:** errors, and things that break for players: a syntax error, a game function that does not exist, a file the manifest lists that is not there, a global name that can clash with another addon.
- **Should fix:** it works, but costs players speed or trouble: an event without a filter, work on every frame, saved data shared by the NA and EU servers by accident, a text that is never translated.
- **Tidy:** smaller and easier to read: lines too wide, commented-out code, debug prints left in, a file or function that has grown too long.

## The rules

| Group | Rule | Level | Looks for |
|---|---|---|---|
| Clean code | `color-by-hand` | Tidy | Color code by hand |
| Clean code | `dead-code` | Tidy | Commented-out code |
| Clean code | `debug-print` | Tidy | Debug print left in |
| Clean code | `divider-line` | Tidy | Divider line |
| Clean code | `history-comment` | Tidy | History in a comment |
| Clean code | `long-comment` | Tidy | Long comment block |
| Clean code | `long-file` | Tidy | Long file |
| Clean code | `long-function` | Tidy | Long function |
| Clean code | `loop-not-lookup` | Tidy | Loop that should be a lookup |
| Clean code | `nested-deep` | Tidy | Nested too deep |
| Clean code | `own-helper` | Tidy | Own copy of a game helper |
| Clean code | `same-local-name` | Tidy | Same local name twice |
| Clean code | `several-statements` | Tidy | Several statements on one line |
| Clean code | `wide-line` | Tidy | Line too wide |
| Common mistakes | `anchor-to-middle` | Should fix | Corner anchor with a side anchor |
| Common mistakes | `local-made-later` | Must fix | Local used above its line |
| Common mistakes | `pairs-over-saved` | Must fix | pairs() over saved variables |
| Common mistakes | `same-key-twice` | Must fix | Same name twice in one list |
| Common mistakes | `setting-shared-field` | Must fix | Two settings, one saved field |
| Common mistakes | `text-set-while-typing` | Should fix | SetText inside OnTextChanged |
| Common mistakes | `timer-id-as-value` | Should fix | Timer number taken as a value |
| Common mistakes | `width-in-pixels` | Should fix | Text width in pixels |
| Events and speed | `combat-result-in-lua` | Should fix | Combat result tested in Lua |
| Events and speed | `effect-unit-in-lua` | Tidy | Effect unit tested in Lua |
| Events and speed | `event-file-level` | Must fix | Event registered at load |
| Events and speed | `event-no-filter` | Should fix | Event without a filter |
| Events and speed | `every-frame` | Should fix | Work on every frame |
| Events and speed | `handler-in-loop` | Should fix | Handler set in a loop |
| Events and speed | `slash-file-level` | Should fix | Slash command set at load |
| Game function names | `existence-test` | Should fix | Test for a game name |
| Game function names | `no-such-game-function` | Must fix | Game function not found |
| Game function names | `or-after-and-call` | Tidy | Game call between and ... or |
| Game function names | `or-after-call` | Tidy | Needless or after a game call |
| Global names | `global-field-function` | Should fix | Field that reads as a global |
| Global names | `global-name` | Must fix | Global name |
| Languages | `english-name-test` | Should fix | Game name compared in English |
| Languages | `language-blank-differs` | Should fix | Different blanks in a language |
| Languages | `language-key-missing` | Should fix | Text missing in a language |
| Languages | `single-bar` | Should fix | Single \| in a text |
| Languages | `text-cut-by-bytes` | Should fix | Text cut inside a letter |
| Languages | `text-not-translated` | Should fix | Text outside the language files |
| Lua syntax | `lua-syntax` | Must fix | Lua syntax error |
| Manifest | `library-min-old` | Should fix | Library minimum too old (off unless your rules file turns it on) |
| Manifest | `library-min-version` | Should fix | Library minimum version |
| Manifest | `manifest-addon-version` | Should fix | Manifest: addon version |
| Manifest | `manifest-file-missing` | Must fix | Manifest: listed file missing |
| Manifest | `manifest-file-unlisted` | Tidy | Manifest: file not listed |
| Manifest | `manifest-game-version` | Must fix | Manifest: game version |
| Manifest | `manifest-line-long` | Must fix | Manifest: line too long |
| Manifest | `manifest-optional-version` | Should fix | Manifest: minimum in OptionalDependsOn |
| Saved data | `saved-data-servers` | Should fix | Saved data shared by servers |
| Stray files | `picture-uncompressed` | Should fix | Picture not compressed |
| Stray files | `stray-file` | Must fix | Stray file |

Some rules only make sense with a limit: **Line too wide** is over 140 characters, **Nested too deep** is more than 3 levels, **Long comment block** is more than 3 lines (5 at the top of a file). Your own rules file can change them.

## Marking a line as fine

Put `-- check-ok` at the end of a line, or on the line above it, and no rule reports that line. `-- check-ok wide-line global-name` silences only those rules (rule names separated by spaces or commas). Anything else after check-ok counts as a reason and silences every rule on that line.

## Your own rules file

Put a file named my-rules.json in %LOCALAPPDATA%\Fury's Addon Checker (paste that into the address bar of File Explorer). The line under Checks says when it is found. Press Check again after a change. A mistake in the file is shown in a message, and the checks run without it until it is fixed.

Everything in it is optional:

```json
{
  // Lines that start with // are notes.
  "off": ["divider-line"],
  "on": [],
  "levels": { "wide-line": "should" },
  "limits": {
    "wide-line": 160,
    "nested-deep": { "depth": 4 },
    "language-key-missing": { "require": ["de", "fr"] }
  },
  "globals": ["MyAddon*"],
  "skip": [
    { "rule": "color-by-hand", "file": "Colors.lua", "text": "|cFFFFFF" }
  ],
  "rules": [
    {
      "id": "no-print", "level": "must", "name": "print() left in",
      "where": "code", "files": "*.lua", "pattern": "\\bprint\\s*\\(",
      "found": "print() is left in the code.",
      "why": "Players see it in chat.",
      "fix": "Remove it."
    }
  ]
}
```

- **off / on:** rules to switch off, or back on.
- **levels:** a rule's level: "must", "should" or "tidy".
- **limits:** a number changes the rule's main limit (width, depth or lines). An object sets its limits by name: `language-key-missing` takes `require`, the languages every text must have; `history-comment` takes `words`, extra words that mark history in a comment. `long-file` (800) and `long-function` (100) count lines of code: comments, empty lines and tables of data do not count.
- **globals:** global names that are fine for your addons. `*` matches any run of characters.
- **skip:** leaves out findings of one rule (or of all, without "rule") in matching files (`*` and `**` work), optionally only when the line holds "text".
- **rules:** your own rules. `pattern` is a .NET regular expression; `not` (optional) is one that, when it matches the line, keeps it quiet. `where` says what the pattern sees: "code" (code only, with comments and the inside of strings blanked out), "comment", "string", "line" (the whole line) or "manifest" (the .txt manifest). `files` and `skip_files` pick the files (default `*.lua`, or `*.txt` for the manifest). `found` can use `{1}`, `{2}` for the pattern's groups. Own rules are listed under Checks as "Own rules", or under their own "group".

The command line can use another file with `-Rules`, and both use the file named in the ADDON_CHECKER_RULES variable when it is set.

## The command line

The same checks without the window, as a script you can read, also in PowerShell 7 on Linux and Mac. Get this repository with **Code > Download ZIP** on its first page; the script is in its AddonChecker folder.

```
powershell -ExecutionPolicy Bypass -File FurysAddonChecker.ps1 -Path "C:\Users\you\Documents\Elder Scrolls Online\live\AddOns\MyFirstAddon"
```

- `-Path` one or more addon folders, with commas between them
- `-FixList <file>` writes the fix list
- `-Json <file>` writes every finding as JSON
- `-Rules <file>` your own rules file
- `-Only "Manifest","Stray files"` only these check groups
- `-NoGame` does not write the results file for the game
- `-Quiet` only the count line of each addon

Exit code: 0 when there is nothing to fix first, 1 when there is at least one Must fix, 2 when the check could not run.

## What it may miss

- Names made while the addon runs (`_G[name]`, `setfenv`, `loadstring`) are out of its sight. It never reports what it cannot prove.
- Functions that come from a library: when a library the manifest lists is not installed next to the addon, calls it cannot place are one note, not findings. Check the addon in your AddOns folder with everything it lists installed.
- The list of game functions is for game version 101051. For an addon made for a newer game version, the game function check becomes a note until a newer helper is out.

## Files it reads and writes

- It reads the files of the addons you tick, and nothing else of them. It never changes an addon's files and never runs them.
- Its own folder, %LOCALAPPDATA%\Fury's Addon Checker: settings.json (your choices), and log.txt (the lines from the box at the bottom). The script version also keeps the checks it builds for your PC there (Checks-*.dll; safe to delete).
- The results for the game: AddOns\FurysQualityOfLifeChecker\Data\Results.lua, only when that addon is installed. An addon manager's update of Quality of Life empties it; press Check again.
- A fix list, where you save one.
- It never goes online. Newer rules come with a newer helper: a new download from this page.

The window takes the look of Fury's addons, and their ESO theme when you picked it in game.

## If something goes wrong

A problem is shown in a message and written in the box at the bottom of the window, and in log.txt. To send a report, run

```
FurysAddonChecker.exe -SelfTest "%USERPROFILE%\Desktop\Checker-test"
```

It opens the window, checks the ticked addons (or the first one), saves a log, the fix list and a picture of the window into that folder, and closes. It writes nothing for the game and changes no setting.

If the window cannot start at all, a message box says why.

## Disclaimer

This helper is not created by, affiliated with or sponsored by ZeniMax Media Inc. or its affiliates. The Elder Scrolls® and related logos are registered trademarks or trademarks of ZeniMax Media Inc. in the United States and/or other countries. All rights reserved.
