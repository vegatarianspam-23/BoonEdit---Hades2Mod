---@meta _

tuning_override_keys = {
	{ 'CarnalPleasure.ManaPerPlasma', 'Magick counted as used per Plasma' },
	{ 'CarnalPleasure.ChargeHex', 'Plasma Magick also charges your Hex' },
	{ 'CarnalPleasure.BonusPower', 'Heartthrobs gain power per Plasma' },
	{ 'CarnalPleasure.DamagePerPlasma', 'Heartthrob power per Plasma' },
	{ 'CarnalPleasure.BlastSizePerPlasma', 'Heartthrob blast size per Plasma (0.01 = 1%)' },
	{ 'CarnalPleasure.VisualSizePerPlasma', 'Heartthrob orb size per Plasma (0.01 = 1%)' },
	{ 'CarnalPleasure.MaxVisualSize', 'Most extra Heartthrob orb size (0.5 = 50%)' },
	{ 'CarnalPleasure.PickupHeartthrobChance', 'Heartthrob chance on Plasma pickup' },

	{ 'GlamourGain.AnyWeak', 'Restore Magick whenever you inflict Weak, not only from the pulse' },

	{ 'EcstaticObsession.Alt', 'Use the old version: bonus damage per nearby ally instead of Critical chance' },
	{ 'EcstaticObsession.CharmChance', 'Charm chance' },
	{ 'EcstaticObsession.CharmDuration', 'Charm seconds' },
	{ 'EcstaticObsession.MaxCharmed', 'Most foes Charmed at once' },
	{ 'EcstaticObsession.CritBonus', 'Extra Critical chance against Charmed foes' },
	{ 'EcstaticObsession.DamagePerFriendly', 'Alt: Bonus per nearby ally' },
	{ 'EcstaticObsession.MaxDamageBonus', 'Alt: Cap on that bonus' },
	{ 'EcstaticObsession.SpareBosses', 'Guardians are never Charmed' },

	{ 'SmolderingForge.HeartthrobChance', 'Heartthrob chance' },

	{ 'DazzlingDisplay.Chance', 'Daze chance' },
	{ 'DazzlingDisplay.PotencyBonus', 'Miss chance at Common' },
	{ 'DazzlingDisplay.PomPotencyBonus', 'Miss chance per Pom level' },
	{ 'DazzlingDisplay.PotencyRarityMultipliers', 'Miss chance scaling by rarity' },

	{ 'ProminenceFlare.Chance', 'Daze chance per flare hit' },

	{ 'EasyShot.DamageMultiplier', 'Damage multiplier' },
	{ 'EasyShot.CritChance', 'Critical chance' },

	{ 'MeatGrinder.PlasmaChance', 'Plasma chance per rift hit' },
	{ 'MeatGrinder.PlasmaCooldown', 'Seconds between Plasma' },

	{ 'ProfuseBleeding.SpillChance', 'Plasma chance on wounded foes' },
	{ 'ProfuseBleeding.FreshRendMultiplier', 'Chance multiplier on fresh Rend' },

	{ 'SanguinarySavor.BladeMultiplier', 'Falling blade damage multiplier' },
	{ 'SanguinarySavor.BladeRange', 'Falling blade foe search range' },

	{ 'BloodSpree.KillHealChance', 'Heal chance on kill' },

	{ 'ArterialSpray.SecondWavePower', 'Second wave damage multiplier' },

	{ 'StabbingRush.ProjectileCap', 'Most blades at once' },

	{ 'PhalanxShot.Cooldown', 'Seconds to re-arm' },

	{ 'NaturalSelection.PomsOnPickup', 'Triple-Poms on pickup' },
	{ 'NaturalSelection.LevelsPerPom', 'Levels per Pom' },
	{ 'NaturalSelection.EncountersPerPom', 'Encounters per extra Pom' },

	{ 'SteadyGrowth.RarityOnPickup', 'Boons rarified on pickup' },

	{ 'TranquilGain.HoldSeconds', 'Seconds channeling before restoring' },

	{ 'WinterHarvest.ExecuteThreshold', 'Execute below this health fraction' },

	{ 'HostileEnvironment.DurationMultiplier', 'Rift and storm duration multiplier' },
	{ 'HostileEnvironment.SeekSpeed', 'Hunting storm speed' },
	{ 'HostileEnvironment.HuntRange', 'Only hunts foes this close to you (0 = any distance)' },
	{ 'HostileEnvironment.Converge', 'Rifts/storms merge into one storm instead of each hunting its own foe' },
	{ 'HostileEnvironment.HoldWhenNoFoes', 'Storm waits when no foes are left' },

	{ 'FestiveFog.ShelterPerBonus', 'Fog damage reduction (1 = same as bonus)' },
	{ 'GrapeJuice.Heal', 'Health restored on pickup' },

	{ 'UnseenIre.DamageMultiplier', 'Damage multiplier while Invisible' },

	{ 'SmithyRush.StartEndOnly', 'Blast only at dash start and stop' },
	{ 'SmithyRush.TrailInterval', 'Seconds between blasts' },
	{ 'SmithyRush.ImpactRadius', 'Blast radius' },

	{ 'ToughGain.PomDamageReduction', 'Damage reduced per Pom' },
	{ 'ToughGain.MaxDamageReduction', 'Most damage reduced' },
	{ 'ToughGain.HeinousAffront', 'Also counts Heinous Affront' },

	{ 'MoltenTouch.GlowBonus', 'Glow bonus by rarity' },
	{ 'MoltenTouch.GlowArmorStrip', 'Share of Armor removed when striking a foe with Glow (1 = all)' },

	{ 'CryoPounder.FrozenStrikeMultiplier', 'Damage multiplier for Glow blasts on Frozen foes' },
	{ 'CryoPounder.ShatterDamage', 'Icy shatter damage' },
	{ 'CryoPounder.EndFreeze', 'Glow blasts end Freeze (cooldown kept)' },

	{ 'CoffinNail.BladeDamage', 'Falling blade bonus damage' },

	{ 'SeismicHammer.RechargeReduction', 'Seconds of cooldown removed' },
	{ 'SeismicHammer.OmegaCastReducesCooldowns', 'Omega Cast also reduces cooldowns' },
	{ 'SeismicHammer.ArmingBlasts', 'Hephaestus blasts that erupt your Cast' },

	{ 'ChainReaction.SkipChance', 'Chance a blast skips its recharge' },
	{ 'ChainReaction.HephaestusOnly', 'Only Hephaestus cooldowns' },

	{ 'BraveFace.DamageBlocked', 'Damage resisted' },
	{ 'BraveFace.ManaPerDamage', 'Magick per point resisted' },

	{ 'NuptialVow.DamagePerHitched', 'Bonus per Hitched foe' },

	{ 'MeanStreak.PauseInMenus', 'Timer pauses in menus' },

	{ 'MidnightOil.Saving', 'Magick saved at Common' },
	{ 'MidnightOil.MaxSaving', 'Most Magick saved' },
	{ 'MidnightOil.Rarities', 'Saving scaling by rarity' },

	{ 'StutterStep.RushInterval', 'Seconds between trail hits' },

	{ 'PassionRush.TrailInterval', 'Seconds between trail hits' },

	{ 'CardioGain.SprintSecondsPerHit', 'Seconds of sprinting to restore the Magick of one hit' },

	{ 'VolcanicCrown.FireballDamage', 'Fireball damage by rarity' },
	{ 'VolcanicCrown.PomDamage', 'Damage per Pom level' },
	{ 'VolcanicCrown.Fireballs', 'Fireballs' },
	{ 'VolcanicCrown.Bounces', 'Bounces' },
	{ 'VolcanicCrown.RippleEffect', 'With Ripple Effect, the whole ring (and every Volcanic Eruption round) can repeat, one roll per Omega Cast' },
	{ 'VolcanicCrown.BoundsGuard', 'Fireballs headed out of bounds turn back, or are skipped' },
	{ 'VolcanicCrown.BoundsSlack', 'How far off solid ground a landing spot may be (gaps you can dash over count as in bounds)' },
	{ 'VolcanicCrown.ThrowDistance', 'Normal fireball throw distance, used by the bounds check' },
	{ 'VolcanicCrown.FireDamage', 'Fire damage per tick' },
	{ 'VolcanicCrown.FireDuration', 'Fire seconds' },

	{ 'BurningMeteor.FireballMultiplier', 'Fireball damage multiplier' },
	{ 'BurningMeteor.SizeMultiplier', 'Fireball size multiplier' },

	{ 'BurningDesire.ScorchCap', 'Most Scorch on a foe' },

	{ 'ScaldingVapor.MaxClouds', 'Most clouds at once' },
	{ 'HotSpring.DamageMultiplier', 'Steam damage multiplier' },
	{ 'HotSpring.MaxClouds', 'Most Steam clouds at once' },
	{ 'HotSpring.MergeRadius', 'Range a new puddle refreshes nearby Steam' },
	{ 'HotSpring.WaitForRoom', 'Puddles past the cloud cap release Steam once a cloud ends' },
	{ 'HotSpring.PollInterval', 'Seconds between checks for puddles waiting on the cap' },

	{ 'GeyserSpout.Knockback', 'Knockback force' },
	{ 'GeyserSpout.InstantDetonation', 'Omega Casts detonate as soon as they land' },
	{ 'GeyserSpout.DetonationFuse', 'Seconds from arming to detonation' },
	{ 'GeyserSpout.BallAnimationSpeed', 'Geyser ball grows this many times faster (1 = vanilla)' },
	{ 'GeyserSpout.AnimationLength', 'Seconds the vanilla geyser animation lasts at normal speed' },

	{ 'BreakerRush.Alt', 'Use the splash-wave version instead of the tidal ring' },
	{ 'BreakerRush.RingDamage', 'Tidal ring damage by rarity' },
	{ 'BreakerRush.RingPomDamage', 'Tidal ring damage per Pom level' },
	{ 'BreakerRush.Froth', 'Tidal ring inflicts Froth' },
	{ 'BreakerRush.StartEndOnly', 'Alt: Splash only at dash start and stop' },
	{ 'BreakerRush.WaveDamage', 'Alt: Wave damage by rarity' },
	{ 'BreakerRush.PomDamage', 'Alt: Damage per Pom level' },
	{ 'BreakerRush.TrailInterval', 'Alt: Seconds between waves' },
	{ 'BreakerRush.Knockback', 'Alt: Knockback force' },
	{ 'BreakerRush.LimitWaves', 'Alt: Limit waves at once' },
	{ 'BreakerRush.MaxWaves', 'Alt: Most waves at once' },

	{ 'RippleEffect.RepeatChance', 'Repeat chance' },
	{ 'RippleEffect.Falloff', 'Chance multiplier per repeat' },
	{ 'RippleEffect.MaxRepeats', 'Most repeats' },

	{ 'BeachBall.BlastDamage', 'Blast damage' },
	{ 'BeachBall.BlastRadius', 'Blast radius' },
	{ 'BeachBall.FireOnDash', 'Fires on dash' },

	{ 'IonicGain.ManaPerSecond', 'Magick per second near the Font' },
	{ 'IonicGain.Range', 'Font range' },

	{ 'PowerSurge.RestoreCooldown', 'Seconds between Magick-restore strikes' },

	{ 'GloriousDisaster.BoltDamage', 'Bolt damage' },

	{ 'KillerCurrent.BoltChance', 'Bolt chance on Froth foes' },
	{ 'KillerCurrent.BoltPower', 'Bolt damage' },
	{ 'KillerCurrent.BoltCooldown', 'Seconds between bolts' },

	{ 'ThunderRush.FireRate', 'Fire rate multiplier' },

	{ 'ThermalDynamics.ScorchFraction', 'Scorch per lightning damage' },

	{ 'ShockingLoss.HitChance', 'Destroy chance per bolt' },
	{ 'ShockingLoss.FirstHitMultiplier', "Chance multiplier on a foe's first bolt" },
	{ 'ShockingLoss.GuardianInterval', 'Seconds between Guardian strikes' },

	{ 'SunWorshiper.RepeatChance', 'Repeat chance' },
	{ 'SunWorshiper.MaxRepeats', 'Most repeats' },
	{ 'SunWorshiper.AllyKillsCount', 'Ally kills can also summon' },

	{ 'HeartyAppetite.HealingBonus', 'Healing multiplier' },
	{ 'HeartyAppetite.FoodOnPickup', 'Food on pickup' },

	{ 'CirceHealing.HealingBonus', 'Healing multiplier' },

	{ 'EnfeeblementOfCowards.ProjectileSpeed', 'Foe projectile speed multiplier' },
	{ 'HarmForTheAfflicted.Interval', 'Seconds between hits' },

	{ 'DistressCall.Duration', 'Seconds each ally fights' },
	{ 'DistressCall.Cooldown', 'Seconds between calls' },
	{ 'DistressCall.OnEncounterStart', 'Calls at encounter start' },
	{ 'DistressCall.AllowInBoss', 'Works in Guardian fights' },

	{ 'FlawlessExecution.StepInterval', 'Seconds per step' },
	{ 'FlawlessExecution.PercentPerStep', 'Damage per step' },
	{ 'FlawlessExecution.MaxPercent', 'Most damage' },
	{ 'FlawlessExecution.DefensePerStep', 'Defense per step' },
	{ 'FlawlessExecution.MaxDefense', 'Most defense' },
	{ 'FlawlessExecution.IncludeTraps', 'Trap hits also reset it' },
	{ 'FlawlessExecution.ResetGrace', 'Seconds before it can reset again' },

	{ 'PaidDues.GoldPerDamage', 'Gold per damage blocked' },

	{ 'DoubleTime.ExtraCasts', 'Extra Casts' },
	{ 'DoubleTime.ExtraDashes', 'Extra dashes' },
	{ 'DoubleTime.DashRechargeMultiplier', 'Dash recharge multiplier' },
	{ 'DoubleTime.DashCooldownMultiplier', 'Dash cooldown multiplier' },

	{ 'HermesLegendaries.LegendaryChance', 'Offer chance per Hermes Legendary (HermesLegendaryFrequency on)' },
	{ 'HermesLegendaries.HermesDuosLegendaryChance', 'Same, with Hermes Duos on' },
	{ 'HermesLegendaries.KeepsakeOfferChance', 'Offered-first chance with Metallic Droplet' },
	{ 'HermesLegendaries.GuaranteeElementCount', 'Boons of an Element that guarantee its Legendary' },
	{ 'HermesLegendaries.HermesDuosElements', 'Hermes Duos: Water counts for Paid Dues, Air for Double Time' },

	{ 'CherishedHeirloom.ExtraKeepsake', 'Choose a second keepsake on pickup' },

	{ 'AromaticPhial.Blessings', 'Blessings' },
	{ 'AromaticPhial.HeroicBlessings', 'Blessings at Heroic' },
	{ 'AromaticPhial.FountainGuarantee', 'Fountain room always offered until the next fountain' },

	{ 'FigLeaf.HealFraction', 'Health restored by each fountain' },
	{ 'FigLeaf.Spread', 'Distance of extra fountains from you' },

	{ 'WhiteAntler.MaxHealth', 'Max Health' },

	{ 'MetallicDroplet.ResidualFraction', 'Speed boost kept after the timer' },

	{ 'EnduringCoil.FuseMultiplier', 'Fuse multiplier' },
	{ 'HiddenHelix.ExtraProjectiles', 'Extra projectiles' },
	{ 'HiddenKnives.RingDegrees', 'Spread in degrees' },
	{ 'NaglfarWake.SprintBoons', 'Works with boons that only act while you Sprint (Heat, Frigid, Nexus and Blinding Rush, and Breaker Rush with its rework off)' },
	{ 'NaglfarWake.DashInterval', 'Seconds between bursts of boons that trigger once per dash' },
	{ 'NaglfarWake.GigarosInterval', 'Seconds between Gigaros Dash sweeps' },
	{ 'NaglfarWake.WaveRearm', 'Seconds before Breaker Rush can hit again (SprintBoons on, rework off)' },
	{ 'RisingHelix.MaxDamageBonus', 'Most damage bonus' },
	{ 'WhirlingHelix.SpeedMultiplier', 'Speed multiplier' },

	{ 'AspectOfSupay.SprintDamageBonus', 'Sprint damage bonus' },
	{ 'AspectOfSupay.RarityMultipliers', 'Bonus scaling by rarity' },

	{ 'MoreDashBoons.Rework', "Rework zerp's dash boons and make them cost Magick near foes instead of priming it (off = zerp's originals)" },
	{ 'MoreDashBoons.MaxHeld', 'Most dash boons held' },
	{ 'MoreDashBoons.FamilyTradeMaxHeld', 'Most held with Family Trade' },
	{ 'MoreDashBoons.SavorSpeedCap', "Keep zerp's Sanguinary Savor +200% Plasma speed cap (off = vanilla +100%)" },
	{ 'MoreDashBoons.ThunderSeekRange', 'Thunder Blink reach to the nearest foe' },
	{ 'MoreDashBoons.FlameBlinkPoolDamage', 'Flame Blink (rework): lava pool damage per hit, as a multiple of the rarity value' },
	{ 'MoreDashBoons.FlameBlinkPuddleScorch', 'Flame Blink (rework): Scorch fire puddles inflict, as a fraction of the damage they deal' },
	{ 'MoreDashBoons.DashMagickCost.PerDash.FlutterBlink', 'Flutter Blink: Magick per dash near foes' },
	{ 'MoreDashBoons.DashMagickCost.PerDash.BloodyBlink', 'Bloody Blink: Magick per dash near foes' },
	{ 'MoreDashBoons.DashMagickCost.PerDash.VolcanicBlink', 'Volcanic Blink: Magick per dash near foes' },
	{ 'MoreDashBoons.DashMagickCost.PerCrystal.CrystalBlink', 'Crystal Blink: Magick per crystal near foes' },
	{ 'MoreDashBoons.DashMagickCost.PerBlind.BlindingBlink', 'Blinding Blink: Magick per foe blinded' },
	{ 'MoreDashBoons.DashMagickCost.PerRift.SwornBlink', 'Sworn Blink: Magick per rift fired' },
	{ 'MoreDashBoons.DashMagickCost.SprintPerSecond.WaveBlink', 'Wave Blink: Magick per second while sprinting near foes' },
	{ 'MoreDashBoons.DashMagickCost.SprintPerSecond.ThunderBlink', 'Thunder Blink: Magick per second while sprinting near foes' },
	{ 'MoreDashBoons.DashMagickCost.SprintPerSecond.FlameBlink', 'Flame Blink: Magick per second while sprinting near foes' },
	{ 'MoreDashBoons.DashMagickCost.Interval', 'Sprint drain tick in seconds: a sprint-metered dash boon needs one tick of Magick to fire' },

	{ 'WrathOfOlympus.Requirements', "Use the Wrath offer requirements below instead of Wistiti's (needs Wrath of Olympus support on)" },
	{ 'WrathOfOlympus.Offers.AphroWrathBoon', "Lustful Confession offer requirements" },
	{ 'WrathOfOlympus.Offers.ApolloWrathBoon', "Finishing Touch offer requirements" },
	{ 'WrathOfOlympus.Offers.AresWrathBoon', "Ferocious Ichor offer requirements" },
	{ 'WrathOfOlympus.Offers.DemeterWrathBoon', "Hypothermic Shock offer requirements" },
	{ 'WrathOfOlympus.Offers.HephWrathBoon', "Eruptive Plating offer requirements" },
	{ 'WrathOfOlympus.Offers.HeraWrathBoon', "Wicked Offspring offer requirements" },
	{ 'WrathOfOlympus.Offers.HermesWrathBoon', "Witch Time offer requirements" },
	{ 'WrathOfOlympus.Offers.HestiaWrathBoon', "Cindered Ritual offer requirements" },
	{ 'WrathOfOlympus.Offers.PoseidonWrathBoon', "Trident Squall offer requirements" },
	{ 'WrathOfOlympus.Offers.ZeusWrathBoon', "Spurned Patriarch offer requirements" },

	{ 'ZagreusJourney.SkellyHitch', "Skelly's companion summon can be Hitched" },
	{ 'ZagreusJourney.HitchAmount', 'Share of the damage Skelly takes that other Hitched foes take' },
	{ 'ZagreusJourney.ShareFullHits', 'Your hits on Skelly are shared at full strength (off: only the 5% he takes)' },
	{ 'ZagreusJourney.IgnoreHitchDamage', "Skelly doesn't take Hitch damage from other foes" },
}
