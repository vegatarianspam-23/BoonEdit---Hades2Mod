# BoonEdits

A Hades II mod that reworks and rebalances over 30 boons. Every change is independent and can be
switched off on its own.

Check out the [companion mod, MoreDuos](https://thunderstore.io/c/hades-ii/p/SWu/MoreDuosMod/)!

## Features

- Reworks various boons and some keepsakes — see the Wiki tab for the full
  list.
- One toggle per change in `ReturnOfModding/config/SWu-BoonEdits.cfg`, fully configurable.

## Install

Install through a mod manager (Thunderstore or r2modman) to pull in dependencies.

To install by hand, drop the folder into `ReturnOfModding/plugins/` and make sure these are present:
Hell2Modding, ENVY, Chalk, ReLoad, SJSON and ModUtil.

## Configuration

Open the Hell2Modding menu in-game, and use the **BoonEdits** window. Every change has a checkbox, grouped by god (duos appear under both of their gods), and is updated in-game on save.

You can also edit `ReturnOfModding/config/SWu-BoonEdits.cfg` (created the first time you launch the game) with your mod manager's **Config editor** (Thunderstore Mod Manager or r2modman), or open the `.cfg` file directly.

Don't edit the mod's `config.lua`: once the `.cfg` exists its values take priority, and `config.lua` is overwritten whenever the mod updates.

`Experimental` changes are off by default (includes limited support for Zagreus' Journey and Wrath of Olympus) -- enable at your own risk!

Be sure to relaunch the game each time you make changes to the config.

### Tuning overrides

To change the numbers behind a boon (chances, damage, durations), edit `ReturnOfModding/config/SWu-BoonEdits.tuning.lua`. The mod creates it the first time you launch the game, and updates never change or replace it. Every setting in the file starts inactive: its line begins with `--` and shows the default value and what it does. To change one, delete the `--` at the start of its line, set your own value, save the file and relaunch the game.

`SWu-BoonEdits.tuning.reference.lua`, next to it, is rewritten every launch with the current defaults, so you can find values added by later updates.

To check your changes, press **Insert** in game to open the Hell2Modding menu and expand **Tuning Overrides** in the **BoonEdits** window.

## Credits

Built on Hell2Modding, ENVY, and SGG_Modding's Chalk, ReLoad, SJSON and ModUtil. No game art and
no other modder's code is redistributed here.

Licences and full attribution are in
[CREDITS.md](https://github.com/vegatarianspam-23/BoonEdit---Hades2Mod/blob/main/CREDITS.md).

## Wiki

The full list of changes, offer requirements and experimental options lives on this mod's **Wiki** tab
on Thunderstore (also mirrored [on GitHub](https://github.com/vegatarianspam-23/BoonEdit---Hades2Mod/tree/main/wiki)).

## Bug Reports and Feedback

Please message @vegspam23 on discord for any issues or feedback with the mod!