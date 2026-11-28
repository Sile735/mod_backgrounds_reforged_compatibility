# More Backgrounds and Events – Reforged Patch

A compatibility patch that makes the backgrounds of **[More Backgrounds and Events](https://www.nexusmods.com/battlebrothers/mods/769)**
work with **[Reforged](https://github.com/Battle-Modders/mod-reforged)**'s dynamic perk trees.

---

## What it does

Every background added by More Backgrounds and Events gets a Reforged-style perk tree:
- a fitting **exclusive perk group** (e.g. Laborer, Militia, Soldier, Noble, Pauper, …)
- **weights** for perk groups that suit (or don't suit) the background – e.g. a Barkeep rarely rolls Fast or Swift Strikes but often rolls Tough
- minimum numbers of weapon / armor / fighting style groups where needed
- background-specific tooltips and starting effects for a few special backgrounds

**Covered backgrounds (36):** Arbalester, Atilliator, Barkeep, Berserker, Blacksmith, Bodyguard, Bounty Hunter, Carpenter, Cartographer, Champion, Cobbler, Con Artist, Cook, Dissenter, Drifter, Druid, Falconer, Fletcher, Folk Hero, Gardener, Hangman, Herbalist, Lancer, Leper, Locksmith, Master Archer, Myrmidon, Outlander, Painter, Paladin Commander, Pirate, Roofer, Skirmisher, Surgeon, Torturer, Town Watchman

**Map seed fix:** with More Backgrounds and Events, the same campaign seed now produces the same world map as
without it. XBE rolled a random number during map generation (for the Folk Hero recruit chance in southern city
states); this patch moves that roll to when the city's recruits are generated, with the same 35% chance.

Full details per background: [spreadsheet](https://docs.google.com/spreadsheets/d/1lBG9PbSkDyVcI7pf9oyUDSJL6zbJjQQLcuhb3NCFpfA/edit?gid=457849423#gid=457849423)

---

## Requirements

- Modern Hooks
- Modding Standards and Utilities (MSU)
- Reforged **0.9+**
- More Backgrounds and Events (updated version)

## Installation

Download the zip from the latest [release](../../releases) and put it (unextracted) into the game's `data` folder.

---

## Changelog

**0.7.5**
- Map seed fix made independent of load timing: XBE's city state list is emptied in place, and if XBE's random
  roll is already installed it is answered without using the random generator (logs "intercepted XBE's city state
  roll" when that happens)

**0.7.4**
- Fixed: with More Backgrounds and Events, the same campaign seed no longer produced the same world map. XBE rolled
  a random number while each southern city state was created during map generation; the city states' extra recruits
  are now added without randomness, and the 35% Folk Hero chance is rolled when the city's recruits are first generated

**0.7.3**
- Fixed perk group IDs that do not exist in Reforged, so these weights now apply: Barkeep (Swift Strikes), Fletcher (Leadership), Herbalist (Gifted)
- Fixed: the patch loaded *before* More Backgrounds and Events and Reforged instead of after them

**0.7.2 and earlier**
- Perk trees and perk group weights for all backgrounds; Berserker no longer gets swords; Surgeon tweak
