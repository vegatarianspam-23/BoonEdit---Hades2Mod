# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [1.8.1] - 2026-12-29

### Added

- Naglfar Wake (experimental): new Daedalus Hammer upgrade for the Argent Skull's Aspect of Hel. Your Specials (and Omega Specials) trigger the effects of your dash boon along their path. Only offered while you have a dash boon.
- Zagreus' Journey support (experimental): Skelly's companion summon can now be Hitch-afflicted by your boons like any foe, so damage he takes is shared with other Hitch-afflicted foes. Off by default, turn it on with `Experimental.Mods.ZagreusJourney`.

### Fixed

- Ecstatic Obsession: foes Charmed in place of Weak still count as Weak for your damage while Charmed, so Weak bonuses like Sweet Surrender and Origination no longer drop off when the Charm removes their Weak.

## [1.8.0] - 2026-12-18

### Changed

- Cardio Gain: sprinting still trickles Magick, now metered to one hit's worth every 0.4 seconds, so it scales with rarity and Poms like the default hit value.
- Coffin Nail: falling blades from Ares now deal +50 damage (was +25).

## [1.7.2] - 2026-12-14

### Added

- Aromatic Phial: until you use your next fountain, a fountain room is always offered when one can appear, like Wishing Well (`AromaticPhial.FountainGuarantee`, on by default).
### Changed

- Adjusted offer requirements for Shocking Loss and Burning Meteor.
- Breaker Rush: reworked, splash circle now deals damage and applies froth but does not create additional wave or count as a splash boon. Old version kept in the tuning override file with `BreakerRush.Alt = true`.
- Smithy Rush: now strikes only when your dash starts and when you stop sprinting, instead of repeatedly while you sprint. Old version kept in the tuning override file with `SmithyRush.StartEndOnly = false`.

## [1.7.1] - 2026-12-13

### Changed

- Sanguinary Savor: added Profuse Bleeding's old effec - whenever you inflict Wounds or collect Plasma, a falling blade strikes a nearby foe (`SanguinarySavor.BladeMultiplier`). Offer requirements now need a falling blade boon.
- Fine Line: the rift now inflicts Hitch on every foe it hits, and it counts as a Hitch boon for offers (Dying Wish, Hereditary Bane, Incandescent Aura).
- Hostile Environment: each rift and storm now hunts its own nearest foe instead of merging into one storm.
- Molten Touch: Weapon strikes now remove all armor against foes with Glow, and foes with Glow take an additional 15/20/25/30% from weapon strikes. Now requires a Glow boon to be offered.
- Glamour Gain: now restores Magick whenever you inflict Weak on a foe from any source (Rapture Ring, Passion Rush, Flutter Strike and more), not only from its own pulse.
- Ecstatic Obsession: instead of dealing more damage for each nearby ally, Charmed foes are now +30% likelier to take Critical damage from you. The old version is kept as an option: set `EcstaticObsession.Alt = true` in your tuning file.
- Charmed foes can now be hit by your attacks, specials and casts, and take full damage from boon effects and curses instead of being skipped as allies. Turn off with `EcstaticObsession.CharmedHittable`.
- Hermes Legendaries: with Hermes Duos support, dropped Elemental requirements for Paid Dues and Double Time (so that they will be offered less frequently).
- Sanguinary Savor: with zerp-More_Dash_Boons installed, the Plasma speed cap stays at vanilla's +100% (zerp raises it to +200%), and its "Maximum Move & Strike Speed" line is hidden. Set `MoreDashBoons.SavorSpeedCap = true` to keep zerp's version.
### Fixed
- Sanguinary Savor: fixed a crash in the boon tray. Its Blade Damage stat line was removed.
- Hearty Appetite: fixed a crash in the boon tray under the Vow of Scars. The Vow's healing notice line is no longer shown on it.


## [1.7.0] - 2026-12-08

### Changed

- Prominence Flare: the flare now inflicts Daze on every foe it hits (`ProminenceFlare.Chance`), and it counts as a Daze boon for offers (Back Burner, Rude Awakening, Warm Breeze, and MoreDuos' Daze duos).
- Sanguinary Savor: offer requirements now use the shared pools: one Plasma boon, one Wounds boon (Vicious Strike/Flourish) and one Ares support boon.

- updated offer requirements to count more MoreDashBoons traits when compatiblity is enabled

### Fixed
- Hostile Environment: storms and rifts only hunt foes within 1400 range of you (about a screen away, `HostileEnvironment.HuntRange`), so they no longer wander off-screen in big areas like the Fields of Mourning.
- MoreDashBoons support is split in two. `Experimental.Mods.MoreDashBoons` now only covers raw compatibility. Optional changes are separate switches under `MoreDashBoons.Tweaks` in the tuning file (one per dash boon), all off by default.

## [1.6.3] - 2026-12-06

### Added

- Fig Leaf (experimental, `Experimental.Keepsakes.FigLeaf`, off by default): a room it clears leaves a Grape Juice behind that acts like like a normal fountain (`FigLeaf.HealFraction`).

### Changed

- Ecstatic Obsession: Charm chance lowered to 20% (was 25%).

### Fixed

- Geyser Spout: the geyser ball under your Omega Cast now scales with the instant cast
- Hot Spring: Steam clouds now proc Froth, just like Scalding Vapor's rework.
- Seismic Hammer: blasts from base Smithy Rush also erupt your Cast (`SeismicHammer.ArmingBlasts`).


## [1.6.2] - 2026-12-05

### Fixed

- Geyser Spout: fixed a crash (MetaUpgradeLogic.lua:312, "table index is nil") with instant detonation, when the Omega Cast blew up before the game finished registering it.

## [1.6.0] - 2026-12-05

### Added

- Geyser Spout: your Omega Cast detonates as soon as it lands (`GeyserSpout.InstantDetonation`, on by default).
- Hot Spring (Hestia × Poseidon, `Duos.HotSpring`, on by default): replaces Scalding Vapor while on. Your fire puddles from Hestia (Heat Rush, Volcanic Crown) release Steam as soon as they appear.

### Changed

- Volcanic Crown works with Ripple Effect: one roll per Omega Cast, and the whole ring repeats that many times (`VolcanicCrown.RippleEffect`, on by default)
- Volcanic Crown fire puddles now use Heat Rush's flame pool visuals instead of lava (`FlamePoolVfx.Enabled` in tuning.lua)

## [1.5.3] - 2026-12-04

### Added

- `Systems.InfusionSupport` (off by default): enable to allow infusion boons to count towards various offer requirements
- `Systems.HermesLegendaryFrequency` (off by default): enable to offer Hermes Legendaries more often

### Changed

- King Tide and Seismic Hammer now accept High Surf instead of Ocean Swell for their Poseidon requirement (Hydraulic Might, Geyser Spout or High Surf).
- Hermes Legendaries are back to the base game's 1% offer chance per choice

### Fixed

- Fixed various broken keyword tooltips
- Fixed MoreDashBoons support issue where Blink boons would be removed + reoffered in a run when restarting the game

## [1.5.2] - 2026-12-03

### Changed

- Premium Service now needs a Glow boon (Furnace Blast, or Anvil Ring/Smithy Rush with their BoonEdits changes on), plus Heavy Metal, Trusty Shield or Security System, plus Molten Touch, Uncanny Fortitude or Grand Caldera.
- Brave Face no longer accepts Uncanny Fortitude for its Hephaestus requirement (Heavy Metal, Trusty Shield or Security System).
- Seismic Hammer now also accepts Smithy Rush while the Smithy Rush rework is off, and accepts Hydraulic Might, Geyser Spout or Ocean Swell for its Poseidon requirement.
- King Tide's third requirement is now Hydraulic Might, Geyser Spout or Ocean Swell (was Geyser Spout, High Surf or Ocean Swell).
- Beach Ball uses the base game's offer requirements again.

### Fixed

- Cryo Pounder's icy shatter now shows as Cryo Pounder in the damage meter instead of Winter Harvest.
- Fixed Double Time's extra cast not working with Glowing Coal, Tipsy Shot, Howling Soul or Lightning Lance

## [1.5.1] - 2026-12-03

### Changed

- Cryo Pounder reworked: blasts and projectiles that inflict Glow (Furnace Blast, Anvil Ring, Smithy Rush) deal 50% extra damage to Frozen foes and create an icy shatter blast that deals 100 damage to nearby foes.

## [1.5.0] - 2026-12-03

### Added

- When an Olympian has no new boons left to offer and every choice would be a trade, one choice is now Shared Wealth, so you're never forced to trade (`SharedWealthOnTrade` in config).

### Changed

- Carnal Pleasure: each Plasma collected now counts as using 10 Magick for Magick consumption effects (Heart Breaker and other Magick-use boons). Heartthrobs no longer gain power for each Plasma you have by default.

### Fixed

- scaled down max heartthrob orb projectile size for Carnal Pleasure 

## [1.4.0] - 2026-12-02

### Added

- Circe's healing boost: all healing is improved by 50% this night (was 25%). It adds with Hearty Appetite's bonus, so holding both gives +100% healing.

### Changed

- Hearty Appetite: the large healing drop is now only granted on pickup, no longer every 5 encounters. The `HeartyAppetite.EncountersPerFood` tuning override is removed.

## [1.3.0] - 2026-12-02

### Added

- **Tuning overrides.** `ReturnOfModding/config/SWu-BoonEdits.tuning.lua` lets you change the numbers behind a boon (chances, damage, durations) and keeps them across updates. See more details in the README and tuning overrides wiki page.

### Fixed

- Fixed increased offer rate for Double Time Hermes legendary

### Changed

- Metallic Droplet no longer unlocks every Hermes Legendary's offer requirements
- Paid Dues now costs 2 Gold per point of damage blocked (was 1)

## [1.2.4] - 2026-12-01

### Changed

- Local Climate (reworked): Your casts now form around you and follow you (moved from Hostile Environment). Gain a flat damage bonus for your casts. Exclusions added with Glowing Coal, Lightning Lance, Tipsy Shot and Howling Soul.
- Hostile Environment (reworked): your Blade Rifts and Demeter storms converge and seek out foes, each projectile lasts twice as long. Exclusions lifted with Glowing Coal, Lightning Lance, Tipsy Shot and Howling Soul.

### Fixed

- MoreDashBoons compatibility: blink boons are no longer offered once you hold one (two with Family Trade).

## [1.2.3] - 2026-11-30

### Added

- `Systems.UnlimitedMultihits` (off by default): removes the game's per-hit limits on Poseidon's Attack and Special splashes, Artemis' Support Fire and Hestia's Cardio Gain etc. Every hit can trigger them: no one-per-strike rule, no shared cooldown, no count-per-window cap.
- `BreakerRush.LimitWaves` in tuning (on by default): each Breaker Rush ring fires at most `MaxWaves` waves (1), instead of one at every foe it catches. Every caught foe is still knocked back.

### Changed

- Grape Juice: restores 10 health on pickup (was 20)
- Hostile Environment requirement update: Demeter bucket now includes Local Climate

## [1.2.2] - 2026-11-25

### Added

- Arachne's Dresses (experimental, `Experimental.Other.ArachneDresses`): a dress whose Armor breaks comes back whenever you have Armor again, without Armor of its own, and comes off again while you have none

### Changed

- Heavy Metal: foes' blows only stop knocking you back while you have Armor
- Flawless Execution: the bonus grows by 1% every second (was every 0.6 seconds)
- Shocking Loss: 1% chance to destroy a foe per lightning strike (was 2.5%); the first strike on each foe still has a 25% chance

### Fixed

- The Hell2Modding Config tab no longer fills with a new copy of BoonEdits' settings on every room load
- MoreDashBoons compatibility: Boon Info no longer lists each dash boon twice in requirements

## [1.2.1] - 2026-11-24

### Changed

- Sun Worshiper: additional foes have a 10% chance to be summoned after being slain (was 30%)
- Premium Service: the Anvil of Fates menus are now titled "Remove" and "Add", and say which upgrade you are giving up or choosing
- MoreDashBoons compatibility (experimental): Volcanic Blink counts as a Hephaestus blast boon for offer requirements, and the damage meter credits each dash boon with its own damage

### Fixed

- Fixed the game dropping to a few frames per second while the Hell2Modding menu (Insert) was open

## [1.2.0] - 2026-11-22

### Added

- Aspect of Anubis (experimental, `Experimental.Aspects.AspectOfAnubis`): only Ankh Scepter's Dash-Strike creates a damaging field, and its Attack is the normal staff combo. Attack and Omega Attack launch Lone Shades at foes struck, Special and Omega Special draw foes in (swappable via `Experimental.Aspects.AnkhSwapSecondaries`).
- Pharaoh Etchings (experimental, `Experimental.Hammers.PharaohEtchings`): no longer launches shades from Omega Special; extends the punishing field duration by 50% instead.
- Added experimental compatiblity with Zerp's MoreDashBoons and Wistiti's HermesDuos (various boon interactions, alternates for redundant boons)

### Fixed

- Double Time, Flawless Execution and Distress Call now show their flavour text

## [1.1.6] - 2026-11-19

### Changed

- Tough Gain: Heinous Affront triggering now restores Magick, as taking damage does
- Seismic Hammer: each Omega Cast detonation takes 2 seconds off your recharging cooldowns (shared list with Post Haste).
- Chain Reaction: only skips Hephaestus blasts and More Duos' Land Mine.

### Fixed

- Fixed Paid Dues showing up as Common rarity
- Fixed Glow decal on non-foes from Anvil Ring and Smithy Rush
- Sun Worshiper: raised and Night Bloom summons now attack Typhon, instead of idling out of range
- Removed Winter Solstice from shared cooldown lists

## [1.1.5] - 2026-11-16

### Added

- Flawless Execution (Hermes Legendary): for every 0.6 seconds that foes are present, you deal 1% more damage and you take 1% less damage, both up to 100% (damage floored at 1). The bonus resets whenever an attack hits you, and can't reset again for 5 seconds
- Distress Call (Hermes Legendary, moved from MoreDuos): at the start of each encounter, summon an ally to fight for you for 8 seconds. With Zagreus' Journey installed, Thanatos, Megaera and Bouldy can answer too, with no config switch needed
- Midnight Oil (Hermes, Water): your Hex needs 20%/30%/40%/50% less Magick to charge up. Only offered while you hold a Hex

### Changed

- Paid Dues is back as a Hermes Legendary, costing 1 Gold per point of damage blocked (was 3)
- Second Wind is renamed to Double Time and is now its own Hermes Legendary instead of replacing Paid Dues. Its config switch is now `DoubleTime` (was `SecondWind`)
- Hermes Legendaries each have an Element and need a Hermes boon of that Element: Double Time is Earth, Flawless Execution is Air, Paid Dues is Fire and Distress Call is Water
- Metallic Droplet unlocks every Hermes Legendary and gives each a 10% chance to be offered first
- Holding 8 boons of one Element guarantees that Element's Hermes Legendary on his next offer, once per run, and counts as meeting its requirement
- Hermes boons regrouped by Element. Earth: Nimble Limbs, Racing Thoughts, Winner's Circle, Stutter Step. Air: Nitro Boost, Hasty Retreat, Mean Streak. Fire: Travel Deal, Quick Buck. Water: Success Rate, Post Haste, Midnight Oil

## [1.1.4] - 2026-11-15

### Changed

- Carnal Pleasure: Heartthrobs also grow 1% in size for each Plasma you have.
- Ecstatic Obsession: Charmed foes deal 500% damage to other foes, down from 1000%. Adjusted Charm-boss interactions for Scylla + the Sirens.
- Sun Worshiper: your summons are Hitch-afflicted for as long as they live, so damage they take is shared with Hitch-afflicted foes. Allies don't take Hitch damage.
- Sun Worshiper and Night Bloom: foes slain by your summons or Charmed foes now count as yours, allowing you to raise them.
- Hook Knives: knives from a regular throw wait 0.276 seconds before returning, twice as long as Omega throws

### Removed

- Glow: no longer stacks; it is back to vanilla. More Duos' Hot Iron now makes Glow stack instead

### Fixed

- Drastic improvements to stuttering mid-combat

## [1.1.3] - 2026-11-09

### Added

- Nuptial Vow (Hera Legendary): replaces All Together while on (on by default). Hitch-afflicted foes share their curses with each other, and you deal 10% more damage for each Hitch-afflicted foe

### Fixed

- All Together: the stat line now shows +2 Essences gained per element

## [1.1.2] - 2026-11-09

### Changed

- Tough Gain: can now be upgraded with Poms, up to 10 damage reduction
- Perfect Image: only breaks when you lose Life; hits blocked by Armor no longer count

### Fixed

- Chronos' thrown scythes no longer stall partway through their flight and vanish. Ranged-shot slows now slow the whole throw while it is inside them, keeping its path
- Ecstatic Obsession: Charmed foes now deal damage to other foes
- Sun Worshiper: the curse ward on your summons now only applies while the change is on

## [1.1.1] - 2026-11-01

### Added

- In-game config window: open the Hell2Modding menu and toggle any change with a Windowed checkbox, grouped by god, with each duo listed under both of its gods and each legendary under its own. Changes save right away.

### Changed

- Unseen Ire: damage bonus while Invisible raised to 100% (was 70%)
- Hostile Environment: can now be taken with Glowing Coal, Lightning Lance and Tipsy Shot. Projectiles are still thrown, but binding circle forms instantly around you. Prominence Flare + Volcanic Crown are also released on channel and follow you around.
- Tidal Ring, Geyser Spout: now also gain splash bonuses
- Glorious Disaster: Removed extra damage
- Beach Ball: creates a projectile after a short dash

### Fixed

- Second Wind: fixed interactions with double casting when holding Tipsy Shot, Glowing Coal or Howling Soul
- Chain Reaction: added Phalanx Shot to cooldown skip list
- Beach Ball: fixed interactions with King Tide and Arterial Spray's sizing
- Meat Grinder: with Hostile Environment, the blade rift from your familiar's Cast now follows the familiar

## [1.1.0] - 2026-10-30

### Changed

- Dazzling Display: Pom levels now raise its Daze potency bonus by +3%, +2%, then +1% each (was a flat +3% per level)
- Ripple Effect: Glowing Coal and Tipsy Shot added to projectile repeat list

### Fixed

- Burning Meteor: fireballs are now 50% larger, matching the description (were 100% larger)

## [1.0.8] - 2026-10-28

### Changed

- Happy Haze: damage taken in the fog is reduced by the same amount as its damage bonus (was a flat 40%), shown together on one stat line
- Thunder Rush: strikes 50% more often (every 0.23 seconds, was 0.35), and Stutter Step makes it strike more often still
- Ripple Effect: Beach Ball can now repeat too.

### Fixed

- Sprint speed now also rises with move-speed bonuses that only raised run speed (Ignited Ichor, Word of Smaller Stature, Toula), and Plasma now raises Sprint speed by the same proportion as run speed, so running can't outpace Sprinting
- Pop-up text over Melinoe and foes (like Perfect Image or Untouchable Glow being lost) now stacks upward instead of overlapping when several show at once

## [1.0.7] - 2026-10-27

### Changed

- Ecstatic Obsession: Charm chance lowered to 25% (was 30%), and duration on bosses is halved to 2.5 seconds. Charming Typhon no longer interrupts his current attack, and cap of 5 charmed foes at a time.
- Mean Streak: the timer now pauses while a menu or the pause screen is open, following Vow of Time's logic
- Steady Growth: also upgrades a random boon's rarity on pickup
- Enfeeblement of Cowards: foes' ranged shots are slowed by 60% (was 40%)
- Evil Eye (experimental): the damage bonus now applies to the last foe that struck you
- White Antler (experimental): max health limit set to 30

### Fixed

- Cutting Edge: the extra blade from Cut Above now deals its damage, instead of usually landing inside the first blade's hit immunity
- Chronos' spinning scythe throws are now slowed by ranged-shot slows, which the game skipped for them: Enfeeblement of Cowards, Demeter's Sprint and Cast gusts, and More Duos' Air Control rings

## [1.0.6] - 2026-10-26

### Changed

- Ionic Gain: the Aether Font's area is 50% larger (marked by a yellow ring), and its lightning now strikes only foes inside that same area

## [1.0.5] - 2026-10-24

### Fixed

- Scalding Vapor: now triggers on anything your Steam boon counts as a fireball, so More Duos' Hot Iron weapon strikes can apply it

## [1.0.4] - 2026-10-23

### Changed

- Thermal Dynamics: inflicts Scorch equal to 30% of damage from all lightning from Zeus except chain lightning (was 100% of Blitz only); any core Zeus boon satisfies its requirement

## [1.0.3] - 2026-10-23

### Changed

- Chain Reaction: recharge skip chance lowered to 25% (was 30%)
- Ripple Effect: Phalanx Shot and Support Fire projectiles can now repeat

## [1.0.2]

- text changes

## [1.0.1] - 2026-10-23

### Changed

- Sun Worshiper: extra summons now capped at 10 per location instead of per encounter
- Olympian keepsakes: new Heroic rarity moved to Experimental, off by default (`Experimental.Keepsakes.OlympianKeepsakes` in config)

## [1.0.0] - 2026-10-22

### Added

- Initial release.

[1.8.1]: https://github.com/vegatarianspam-23/BoonEdit---Hades2Mod/compare/1.8.0...1.8.1
[1.8.0]: https://github.com/vegatarianspam-23/BoonEdit---Hades2Mod/compare/1.7.2...1.8.0
[1.7.2]: https://github.com/vegatarianspam-23/BoonEdit---Hades2Mod/compare/1.7.1...1.7.2
[1.7.1]: https://github.com/vegatarianspam-23/BoonEdit---Hades2Mod/compare/1.7.0...1.7.1
[1.7.0]: https://github.com/vegatarianspam-23/BoonEdit---Hades2Mod/compare/1.6.3...1.7.0
[1.6.3]: https://github.com/vegatarianspam-23/BoonEdit---Hades2Mod/compare/1.6.2...1.6.3
[1.6.2]: https://github.com/vegatarianspam-23/BoonEdit---Hades2Mod/compare/1.6.0...1.6.2
[1.6.0]: https://github.com/vegatarianspam-23/BoonEdit---Hades2Mod/compare/1.5.3...1.6.0
[1.5.3]: https://github.com/vegatarianspam-23/BoonEdit---Hades2Mod/compare/1.5.2...1.5.3
[1.5.2]: https://github.com/vegatarianspam-23/BoonEdit---Hades2Mod/compare/1.5.1...1.5.2
[1.5.1]: https://github.com/vegatarianspam-23/BoonEdit---Hades2Mod/compare/1.5.0...1.5.1
[1.5.0]: https://github.com/vegatarianspam-23/BoonEdit---Hades2Mod/compare/1.4.0...1.5.0
[1.4.0]: https://github.com/vegatarianspam-23/BoonEdit---Hades2Mod/compare/1.3.0...1.4.0
[1.3.0]: https://github.com/vegatarianspam-23/BoonEdit---Hades2Mod/compare/1.2.4...1.3.0
[1.2.4]: https://github.com/vegatarianspam-23/BoonEdit---Hades2Mod/compare/1.2.3...1.2.4
[1.2.3]: https://github.com/vegatarianspam-23/BoonEdit---Hades2Mod/compare/1.2.2...1.2.3
[1.2.2]: https://github.com/vegatarianspam-23/BoonEdit---Hades2Mod/compare/1.2.1...1.2.2
[1.2.1]: https://github.com/vegatarianspam-23/BoonEdit---Hades2Mod/compare/1.2.0...1.2.1
[1.2.0]: https://github.com/vegatarianspam-23/BoonEdit---Hades2Mod/compare/1.1.6...1.2.0
[1.1.6]: https://github.com/vegatarianspam-23/BoonEdit---Hades2Mod/compare/1.1.5...1.1.6
[1.1.5]: https://github.com/vegatarianspam-23/BoonEdit---Hades2Mod/compare/1.1.4...1.1.5
[1.1.4]: https://github.com/vegatarianspam-23/BoonEdit---Hades2Mod/compare/1.1.3...1.1.4
[1.1.3]: https://github.com/vegatarianspam-23/BoonEdit---Hades2Mod/compare/1.1.2...1.1.3
[1.1.2]: https://github.com/vegatarianspam-23/BoonEdit---Hades2Mod/compare/1.1.1...1.1.2
[1.1.1]: https://github.com/vegatarianspam-23/BoonEdit---Hades2Mod/compare/1.1.0...1.1.1
[1.1.0]: https://github.com/vegatarianspam-23/BoonEdit---Hades2Mod/compare/1.0.8...1.1.0
[1.0.8]: https://github.com/vegatarianspam-23/BoonEdit---Hades2Mod/compare/1.0.7...1.0.8
[1.0.7]: https://github.com/vegatarianspam-23/BoonEdit---Hades2Mod/compare/1.0.6...1.0.7
[1.0.6]: https://github.com/vegatarianspam-23/BoonEdit---Hades2Mod/compare/1.0.5...1.0.6
[1.0.5]: https://github.com/vegatarianspam-23/BoonEdit---Hades2Mod/compare/1.0.4...1.0.5
[1.0.4]: https://github.com/vegatarianspam-23/BoonEdit---Hades2Mod/compare/1.0.3...1.0.4
[1.0.3]: https://github.com/vegatarianspam-23/BoonEdit---Hades2Mod/compare/1.0.1...1.0.3
[1.0.1]: https://github.com/vegatarianspam-23/BoonEdit---Hades2Mod/compare/1.0.0...1.0.1
[1.0.0]: https://github.com/vegatarianspam-23/BoonEdit---Hades2Mod/compare/63a0cb096ca3526e4447959dde16a870a14e4507...1.0.0