# CityCalm

A small World of Warcraft addon for **WoW: Forever** (and other Classic clients) that keeps capital cities calm, for example to tone down the constant *Might of Stormwind* lightning and callouts.

## What it does

When you enter a capital city you have chosen:

- Sets Spell Density to its lowest level (most likely to hide the lightning, not yet confirmed in game)
- Turns weather effects off
- Sets Particle Density and Projected Textures to their lowest levels
- Hides NPC yells (such as world buff callouts) from chat

When you leave, your own settings are restored exactly and NPC yells show again. If you log out or crash inside a city, your settings are restored the next time you log in elsewhere.

## Options

Open the options with `/citycalm`, or Esc → Options → AddOns → CityCalm. Every option takes effect immediately.

| Option | What it does |
| --- | --- |
| Enable CityCalm | Turns the whole addon on or off |
| Hide NPC yells in chat | Hides callouts from chat while you are in a chosen city |
| Show a chat message when settings change | Prints a line when effects are turned down or restored |
| Spell Density / Weather / Particle Density / Projected Textures | Choose which settings are turned down |
| Cities | Choose which capitals CityCalm is active in (all are on by default) |

## Commands

- `/citycalm` opens the options
- `/citycalm toggle` turns CityCalm on or off
- `/citycalm yells` turns yell hiding on or off
- `/citycalm help` lists the commands

## Install

1. On the repository page, click Code → Download ZIP.
2. Unzip it and rename the folder from `CityCalm-main` to `CityCalm`.
3. Move the folder into your AddOns folder, for example:

   ```
   World of Warcraft/_classic_era_/Interface/AddOns/CityCalm/
   ```

4. Restart the game. If CityCalm shows as "out of date" on the character screen, tick "Load out-of-date AddOns".

## Known limits

- Only chat text is hidden. Speech bubbles and voiced lines are not; you can turn speech bubbles off in the game's Interface options (this applies everywhere).
- All NPC yells are hidden while in a chosen city, not only world buff callouts.
- Changing graphics settings can cause a short hitch when you enter or leave a city.

## License

MIT
