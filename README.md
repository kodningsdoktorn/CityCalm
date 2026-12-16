# CityCalm

A small World of Warcraft addon for **WoW: Forever** (and other Classic clients) that keeps capital cities calm, for example to tone down the constant *Might of Stormwind* lightning and callouts.

## What it does

When you enter a capital city (Stormwind, Ironforge, Darnassus, Orgrimmar, Thunder Bluff, Undercity, plus Exodar, Silvermoon and Shattrath where they exist):

- Turns weather effects off
- Sets Spell Density to its lowest level
- Sets Particle Density and Projected Textures to their lowest levels
- Hides NPC yells (such as world buff callouts) from chat

When you leave, your own settings are restored exactly, and NPC yells show again. If you log out or crash inside a city, your settings are restored the next time you log in elsewhere.

Spell Density is the setting most likely to hide the lightning, but this has not been confirmed in game.

## Commands

- `/citycalm` turns the addon on or off
- `/citycalm yells` turns yell hiding on or off

## Install

Download this repository (Code → Download ZIP), unzip it, and put the folder in your AddOns folder, named `CityCalm`, for example:

```
World of Warcraft/_classic_era_/Interface/AddOns/CityCalm/
```

If the addon shows as "out of date" on the character screen, tick "Load out-of-date AddOns".

## Customize

Edit the `CITY_SETTINGS` table at the top of `CityCalm.lua` to change which settings are lowered and how far.

## Notes

- Only chat text is hidden; speech bubbles and voiced lines are not.
- All NPC yells are hidden while in a capital, not only world buff callouts.

## License

MIT
