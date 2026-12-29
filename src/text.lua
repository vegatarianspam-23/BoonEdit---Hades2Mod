---@meta _


if boon_edit_on('GlamourGain') then
	boon_text({
		Traits = {
			AphroditeManaBoon = {
				Description = mod.tuning.GlamourGain.AnyWeak
					and 'Whenever you inflict {$Keywords.Weak}, restore {!Icons.Mana} for {#ItalicFormat}each{#Prev} foe. Every {#BoldFormatGraft}1 Sec.{#Prev}, automatically inflict {$Keywords.Weak} on nearby foes.'
					or 'Every {#BoldFormatGraft}1 Sec.{#Prev}, automatically inflict {$Keywords.Weak} on nearby foes and restore {!Icons.Mana} for {#ItalicFormat}each{#Prev}.',
			},
		},
		StatLines = {
			BoonEditGlamourManaStatDisplay = { Name = 'Magick Restored per Foe:', Index = 1 },
		},
	})
end

if boon_edit_on('FestiveFog') then
	boon_text({
		Traits = {
			FogDamageBonusBoon = {
				Description = 'Every {#BoldFormatGraft}{$TooltipData.ExtractData.Interval} Sec. {#Prev}in each ' ..
					'{$Keywords.EncounterAlt}, {$Keywords.Cloud} appears. While you are in it, you deal more ' ..
					'damage and take less damage.',
			},
		},
		StatLines = {
			BoonEditFestiveFogStatDisplay = {
				Name = 'In-Fog Bonus Damage & Resistance:',
				Index = boon_edit_stat_index('FogDamageBonusBoon', 'Damage'),
			},
		},
	})
end

if boon_edit_on('GrapeJuice') then
	boon_text({
		StatLines = {
			BoonEditGrapeJuiceHealStatDisplay = {
				Name = 'Life Restored per Drink:',
				Index = boon_edit_stat_index('PowerDrinkBoon', 'TooltipDrinkHeal'),
			},
		},
		Keywords = {
			DrinkDrop = {
				Description = 'Restores {!Icons.Health} and gives your very next move ' ..
					'{#UpgradeFormat}+{$TooltipData.ExtractData.Damage} {#Prev}{$Keywords.BaseDamage}, ' ..
					'then later reappears in a random spot.',
			},
		},
	})
end

if boon_edit_on('HeartyAppetite') then
	boon_text({
		Traits = {
			MaxHealthDamageBoon = {
				Description = 'You deal more damage with your {$Keywords.WeaponSet} the more {!Icons.HealthUpTotal} ' ..
					'you have, and restore more {!Icons.Health} this night. Gain a healing reward now.',
			},
		},
		StatLines = {
			BoonEditHeartyAppetiteHealingStatDisplay = { Name = 'Bonus Healing:', Index = 2 },
		},
	})
end

if boon_edit_on('SecretCrush') then
	boon_text({
		Traits = {
			FocusRawDamageBoon = {
				Description = 'Your {$Keywords.WeaponSet} strikes gain ' ..
					'{$Keywords.BaseDamage}, but you {$Keywords.ReserveMana} ' ..
					'{#ManaFormat}{$TooltipData.ExtractData.TooltipCost}{#Prev}{!Icons.Mana}.',
			},
		},
	})
end

if boon_edit_on('DazzlingDisplay') then
	boon_text({
		Traits = {
			BlindChanceBoon = {
				Description = 'Your {#BoldFormatGraft}Nova Strike {#Prev}and {#BoldFormatGraft}Nova Flourish ' ..
					'{#Prev}inflict {$Keywords.Blind}.',
			},
		},
		StatLines = {
			BoonEditDazzlingPotencyStatDisplay = {
				Name = '{$Keywords.Blind} Potency:',
				Index = 1,
			},
		},
	})
end

if boon_edit_on('ProminenceFlare') then
	boon_text({
		Traits = {
			ApolloExCastBoon = {
				Description = 'After your {$Keywords.CastEX} expires, rapidly deal damage and inflict {$Keywords.Blind} ' ..
					'in the area for {#BoldFormat}{$TooltipData.ExtractData.BeamDuration} Sec.',
			},
		},
	})
end

if boon_edit_on('FineLine') then
	boon_text({
		Traits = {
			OmegaHeraProjectileBoon = {
				Description = 'Your {$Keywords.Omega} create a fissure that deals damage and inflicts {$Keywords.Link} ' ..
					'in a long line, but use {#ManaFormat}+{$TooltipData.ExtractData.ManaCostAddition}{!Icons.Mana}{#Prev}.',
			},
		},
	})
end

if boon_edit_on('ExtraDose') then
	boon_text({
		Traits = {
			DoubleStrikeChanceBoon = {
				Description = 'Your {$Keywords.Attack} and {$Keywords.Special} have a chance to hit ' ..
					'{$TraitData.DoubleStrikeChanceBoon.StringTextNumeral} times.',
			},
		},
	})
end

if boon_edit_on('CarnalPleasure') then
	boon_text({
		Traits = {
			BloodManaBurstBoon = {
				Description = 'Your {$Keywords.HeartBurstPlural} grow in ' ..
					(mod.tuning.CarnalPleasure.BonusPower and '{$Keywords.BaseDamage} and size' or 'size') .. ' for each ' ..
					'{$Keywords.BloodDrop} you have, and collecting {$Keywords.BloodDrop} counts as using {!Icons.Mana}.',
			},
		},
		StatLines = {
			BoonEditCarnalManaStatDisplay = { Name = 'Magick Counted per Plasma:', Index = 1 },
			BoonEditCarnalDamageStatDisplay = { Name = '{$Keywords.HeartBurst} Power per Plasma:', Index = 2 },
		},
	})
end

if boon_edit_on('SmolderingForge') then
	boon_text({
		Traits = {
			SlamManaBurstBoon = {
				DisplayName = 'Smoldering Forge',
				Description = 'Your {$Keywords.Attack} and {$Keywords.Special} may create a ' ..
					'{$Keywords.HeartBurst} when they strike foes with {$Keywords.DelayedKnockback}.',
			},
		},
		StatLines = {
			BoonEditSmolderingForgeStatDisplay = { Name = '{$Keywords.HeartBurst} Chance:', Index = 1 },
		},
		Flavor = {
			BoonEditSmolderingForgeFlavorText = 'Struck while the iron is hot.',
		},
	})
end

if boon_edit_on('EcstaticObsession') then
	boon_text({
		Traits = {
			RandomStatusBoon = {
				DisplayName = 'Ecstatic Obsession',
				Description = 'Whenever you inflict {$Keywords.Weak}, you may inflict {$Keywords.Charm} ' ..
					'instead. ' .. (mod.tuning.EcstaticObsession.Alt
						and 'You deal more damage for each nearby character fighting for you.'
						or 'Foes under {$Keywords.Charm} are {#BoldFormatGraft}+{$TooltipData.ExtractData.TooltipCritBonus}% ' ..
							'{#Prev}likelier to take {$Keywords.Crit} damage.'),
			},
			CharmCrowdBoon = {
				DisplayName = 'Nervous Wreck',
				Description = 'Whenever you inflict {$Keywords.Weak}, also randomly inflict ' ..
					'{$Keywords.StatusPlural} from other Olympians.',
			},
		},
		StatLines = {
			BoonEditObsessionChanceStatDisplay = { Name = '{$Keywords.Charm} Chance:', Index = 1 },
		},
	})
end

if boon_edit_on('MeatGrinder') then
	boon_text({
		Traits = {
			AresExCastBoon = {
				Description = 'Your {$Keywords.CastEX} also creates a {$Keywords.BladeRift} in the ' ..
					'binding circle, which may cause foes to spill {!Icons.BloodDropIcon}.',
			},
		}
	})
end

if boon_edit_on('ControlledBurn') then
	boon_text({
		Traits = {
			FireballManaSpecialBoon = {
				Description = 'Your {$Keywords.AttackEX} and {$Keywords.SpecialEX} also launch a ' ..
					'fireball, but use {#ManaFormat}+{$TooltipData.ExtractData.TooltipManaCost}' ..
					'{#Prev}{!Icons.Mana}.',
			},
		}
	})
end

if boon_edit_on('ProfuseBleeding') then
	boon_text({
		Traits = {
			RendBloodDropBoon = {
				Description = '{$Keywords.Rend}-afflicted foes may spill {!Icons.BloodDropIcon} whenever they take damage.',
			},
			RendBloodDropBoon_Tray = {
				Description = '{$Keywords.Rend}-afflicted foes may spill {!Icons.BloodDropWithCountIcon} whenever they take damage.',
			},
		},
		StatLines = {
			BoonEditBloodSpillChanceStatDisplay = { Name = '{$Keywords.BloodDrop_NoTooltip} Chance:', Index = 1 },
		},
	})
end

if boon_edit_on('SanguinarySavor') then
	boon_text({
		Traits = {
			DoubleBloodDropBoon = {
				Description = 'Spilled {!Icons.BloodDropIcon} is drawn to you automatically. Whenever you inflict {$Keywords.Rend} ' ..
					'or collect {!Icons.BloodDropIcon}, create a falling blade over a nearby foe.',
			},
		},
	})
end

if boon_edit_on('BloodSpree') then
	boon_text({
		Traits = {
			LowHealthLifestealBoon = {
				Description = 'While you have less than ' ..
					'{$TooltipData.ExtractData.ReportedRequirement}{!Icons.Health}, your ' ..
					'{$Keywords.AttackSet} and {$Keywords.SpecialSet} restore {!Icons.Health}. ' ..
					'Whenever you slay a foe, restore that much {!Icons.Health} {#BoldFormatGraft}' ..
					'{$TooltipData.ExtractData.TooltipKillHealChance}% {#Prev}of the time.',
			},
		},
	})
end

if boon_edit_on('HostileEnvironment') then
	boon_text({
		Traits = {
			SelfCastBoon = {
				Description = mod.tuning.HostileEnvironment.Converge
					and 'The {$Keywords.BladeRift} and {$Keywords.SlowField} effects from your {$Keywords.CastEX} converge into one storm that hunts down foes.'
					or 'The {$Keywords.BladeRift} and {$Keywords.SlowField} effects from your {$Keywords.CastEX} each hunt down the nearest foe.',
			},
		},
		StatLines = {
			BoonEditHuntingDurationStatDisplay = { Name = 'Rift and Gust Bonus Duration:', Index = 1 },
		},
	})
end

if boon_edit_on('SunWorshiper') then
	boon_text({
		Traits = {
			RaiseDeadBoon = {
				Description = 'In each {$Keywords.EncounterAlt}, the first foe '
					.. (mod.tuning.SunWorshiper.AllyKillsCount and 'you or your allies slay' or 'you slay')
					.. ' returns to fight for you, '
					.. 'and others may as well.'
			},
		},
		StatLines = {
			BoonEditRepeatRaiseStatDisplay = { Name = 'Repeat Revival Chance:', Index = 2 },
		},
	})
end

if boon_edit_on('GeyserSpout') and mod.tuning.GeyserSpout.InstantDetonation then
	boon_text({
		Traits = {
			PoseidonExCastBoon = {
				Description = 'Your {$Keywords.CastEX} detonates as soon as it lands, gaining {$Keywords.BaseDamage} and knocking foes away.',
			},
		},
	})
end

if boon_edit_on('LocalClimate') then
	boon_text({
		Traits = {
			CastAttachBoon = {
				Description = 'Your {$Keywords.CastSet} are stronger and follow you.',
			},
		},
		StatLines = {
			BoonEditLocalClimateDamageStatDisplay = { Name = 'Bonus Cast Damage:', Index = 1 },
		},
	})
end

if boon_edit_on('SnowQueen') then
	boon_text({
		Traits = {
			ReserveManaHitShieldBoon = {
				Description = 'Gain a barrier that stops {#BoldFormatGraft}1 {#Prev}instance of damage in each {$Keywords.EncounterAlt}, but you {$Keywords.ReserveMana} {!Icons.Mana}.',
			},
		},
	})
end

if boon_edit_on('SteadyGrowth') then
	boon_text({
		Traits = {
			BoonGrowthBoon = {
				Description = 'A random {$Keywords.GodBoon} you have gains {$Keywords.Rarity} now, and again whenever you clear enough {$Keywords.EncounterPlural}.',
			},
		},
	})
end

if boon_edit_on('TranquilGain') then
	boon_text({
		Traits = {
			DemeterManaBoon = {
				Description = 'After you {$Keywords.HoldNoTooltip} your {$Keywords.Omega} for {#BoldFormat}{$TooltipData.ExtractData.TooltipMovePenaltyDuration} Sec.{#Prev}, rapidly restore {!Icons.Mana} until you release them.',
			},
		},
	})
end

if boon_edit_on('NaturalSelection') then
	boon_text({
		Traits = {
			GoodStuffBoon = {
				Description = 'Gain {#BoldFormatGraft}{$TooltipData.ExtractData.TooltipPoms}' ..
					'{#Prev}{!Icons.Pom} worth {#BoldFormatGraft}+' ..
					'{$TooltipData.ExtractData.TooltipLevelsPerPom} {#Prev}{$Keywords.PomLevel} each, ' ..
					'then {#BoldFormatGraft}1 {#Prev}more every {#BoldFormatGraft}' ..
					'{$TooltipData.ExtractData.TooltipEncounters} {$Keywords.EncounterPlural}{#Prev}.',
			},
		},
		StatLines = {
			BoonEditNaturalSelectionStatDisplay = { Name = '{$Keywords.EncounterPlural} per Pom:', Index = 1 },
		},
	})
end

if boon_edit_on('CryoPounder') then
	boon_text({
		Traits = {
			ClearRootBoon = {
				Description = 'Your blasts that inflict {$Keywords.DelayedKnockback} deal more damage to ' ..
					'{$Keywords.Root}-afflicted foes and make them shatter, damaging nearby foes' ..
					(mod.tuning.CryoPounder.EndFreeze and ' and ending {$Keywords.Root}.' or '.'),
			},
		},
	})
end

if boon_edit_on('WeedKiller') then
	boon_text({
		Traits = {
			SlowExAttackBoon = {
				Description = 'Your {$Keywords.AttackEX} and {$Keywords.SpecialEX} deal more damage, ' ..
					'but use {#ManaFormat}+{$TooltipData.ExtractData.ManaCostAddition}{#Prev}{!Icons.Mana}.',
			},
		},
		StatLines = {
			BoonEditWeedKillerStatDisplay = { Name = 'Omega Move Damage:', Index = 1 },
		},
	})
end

if boon_edit_on('AnvilRing') then
	boon_text({
		Traits = {
			HephaestusCastBoon = {
				Description = 'Your {$Keywords.CastSet} deal damage {$TooltipData.ExtractData.Detonations} times in succession to foes in the binding circle, inflicting {$Keywords.DelayedKnockback}.',
			},
		},
	})
end

if boon_edit_on('SmithyRush') then
	boon_text({
		Traits = {
			HephaestusSprintBoon = {
				Description = mod.tuning.SmithyRush.StartEndOnly
					and '{$Keywords.DashSet} damages surrounding foes and inflicts {$Keywords.DelayedKnockback}, and again once you stop.'
					or '{$Keywords.DashSet} damages surrounding foes and inflicts {$Keywords.DelayedKnockback}, repeatedly while you sprint, and again once you stop.',
			},
		},
	})
end

if boon_edit_on('HeavyMetal') then
	boon_text({
		Traits = {
			HeavyArmorBoon = {
				Description = 'Your {$Keywords.WeaponSet} deals more damage based on ' ..
					'{$TooltipData.ExtractData.TooltipBonus:F} of your {!Icons.ArmorTotal}, and you gain ' ..
					'some now. While you have {!Icons.ArmorTotal}, foes\' blows cannot knock you back.',
			},
		},
	})
end

if boon_edit_on('MoltenTouch') then
	boon_text({
		Traits = {
			AntiArmorBoon = {
				Description = 'Your {$Keywords.AttackSet} and {$Keywords.SpecialSet} deal more damage to foes with ' ..
					'{$Keywords.DelayedKnockback}. Striking a foe with {$Keywords.DelayedKnockback} removes all its {$Keywords.Armor}.',
			},
		},
		StatLines = {
			BoonEditMoltenGlowStatDisplay = {
				Name = 'Bonus Damage vs. {$Keywords.DelayedKnockback}:',
				Index = boon_edit_stat_index('AntiArmorBoon', 'TooltipGlowBonus'),
			},
		},
	})
end

local function anvil_of_fates_menu_text()
	local discoveries = mod.tuning.AnvilOfFates.Discoveries
	local text = {
		BoonEditAnvilRemoveTitle = 'Anvil of Fates: Sacrifice an Upgrade',
		BoonEditAnvilRemoveFlavor = 'Sacrifice one upgrade, then choose ' .. discoveries .. ' new ones.',
		BoonEditAnvilRemoveSelect = '{SL} SACRIFICE',
		BoonEditAnvilAddTitle = 'Anvil of Fates: Gain an Upgrade',
	}
	for step = 1, discoveries do
		text['BoonEditAnvilAddFlavor' .. step] = 'New upgrade ' .. step .. ' of ' .. discoveries .. '.'
	end
	return text
end

if boon_edit_on('PremiumService') then
	boon_text({
		Traits = {
			WeaponUpgradeBoon = {
				Description = 'Your {$Keywords.Aspect} of the {#BoldFormatGraft}Nocturnal Arms {#Prev}is even stronger, '
					.. 'and your {!Icons.RandomHammer} upgrades gain rank {#ItalicFormat}(if possible){#Prev}. '
					.. 'Gain an {#BoldFormatGraft}Anvil of Fates {#Prev}now.',
			},
		},
		Flavor = anvil_of_fates_menu_text(),
	})
end

if boon_edit_on('ChainReaction') then
	boon_text({
		Traits = {
			DoubleMassiveAttackBoon = {
				Description = mod.tuning.ChainReaction.HephaestusOnly
					and 'Your blast effects from {#BoldFormatGraft}Hephaestus {#Prev}have a chance to skip their recharge entirely.'
					or 'Any {$Keywords.GodBoon} effects that recharge over time have a chance to skip the recharge entirely.',
			},
		},
		StatLines = {
			BoonEditCooldownSkipStatDisplay = { Name = 'Recharge Skip Chance:', Index = 1 },
		},
		CombatText = {
			BoonEditChainReactionCombatText = '{#CombatTextHighlightFormat}Chain Reaction',
		},
	})
end

if boon_edit_on('SeismicHammer') then
	boon_text({
		Traits = {
			MassiveCastBoon = {
				DisplayName = 'Seismic Hammer',
				Description = '{#BoldFormatGraft}Hephaestus {#Prev}blasts make your {$Keywords.Cast} erupt like your ' ..
					'{$Keywords.CastEX}. ' ..
					(mod.tuning.SeismicHammer.OmegaCastReducesCooldowns
						and 'Each {$Keywords.CastEX} shortens your recharging {$Keywords.GodBoon} effects.'
						or 'Your {$Keywords.GodBoon} effects recharge sooner.'),
			},
		},
		StatLines = {
			BoonEditSeismicHammerStatDisplay = { Name = 'Recharge Reduction:', Index = 1, Suffix = ' Sec.' },
		},
	})
end

if boon_edit_on('RousingReception') and mod.tuning.RousingReception.HitchOnly then
	boon_text({
		Traits = {
			SpawnCastDamageBoon = {
				Description = 'Your {$Keywords.CastSet} damage any foes as they join the ' ..
					'{$Keywords.EncounterAlt}, wherever they appear, and inflict {$Keywords.Link}.',
			},
		},
	})
end

if boon_edit_on('NuptialVow') then
	boon_text({
		Traits = {
			AllElementalBoon = {
				DisplayName = 'Nuptial Vow',
				Description = '{$Keywords.Link}-afflicted foes share their {$Keywords.StatusPlural} with each ' ..
					'other. You deal more damage for each {$Keywords.Link}-afflicted foe.',
			},
		},
		StatLines = {
			BoonEditNuptialVowStatDisplay = { Name = 'Extra Damage per Hitched Foe:', Index = 1 },
		},
	})
end

if boon_edit_on('AllTogether') then
	boon_text({
		Traits = {
			AllElementalBoon = {
				Description = 'Gain {#BoldFormatGraft}2 {#Prev}of each {$Keywords.AllElements}, and {#BoldFormatGraft}1 {#Prev}{$Keywords.Synergy} {$Keywords.GodBoonNoTooltip} for each.',
			},
			AllElementStatDisplay = {
				Description = '{#UpgradeFormat}+2',
			},
		},
	})
end

if boon_edit_on('CherishedHeirloom') then
	boon_text({
		Traits = {
			KeepsakeLevelBoon = {
				Description = 'Your {$Keywords.Keepsakes} are upgraded this night. ' ..
					'Choose another now to keep for the rest of this night.',
			},
		},
	})

	if boon_edit_on('OlympianKeepsakes') then
		local olympianKeepsakes = {}
		for keepsakeName, god in pairs({
			ForceZeusBoonKeepsake = { 'Zeus', 'his' }, ForceHeraBoonKeepsake = { 'Hera', 'her' },
			ForceAresBoonKeepsake = { 'Ares', 'his' }, ForcePoseidonBoonKeepsake = { 'Poseidon', 'his' },
			ForceApolloBoonKeepsake = { 'Apollo', 'his' }, ForceDemeterBoonKeepsake = { 'Demeter', 'her' },
			ForceAphroditeBoonKeepsake = { 'Aphrodite', 'her' }, ForceHephaestusBoonKeepsake = { 'Hephaestus', 'his' },
			ForceHestiaBoonKeepsake = { 'Hestia', 'her' },
		}) do
			local name, pronoun = god[1], god[2]
			olympianKeepsakes[keepsakeName] = {
				Description = 'A {$Keywords.GodBoon} of {#BoldFormat}' .. name .. ' {#Prev}is likely. You can {$Keywords.RarityUpgrade} ' ..
					pronoun .. ' {#AltUpgradeFormat}{$TooltipData.ExtractData.RarityLevel} {#Prev}blessings once this night. ' ..
					'At {#BoldFormat}Heroic{#Prev}, turn any of ' .. pronoun .. ' blessings into ' .. pronoun .. ' Legendary instead.',
			}
		end
		boon_text({ Traits = olympianKeepsakes })
	end
end

if boon_edit_on('AromaticPhial') and mod.tuning.AromaticPhial.FountainGuarantee then
	boon_text({
		Traits = {
			FountainRarityKeepsake = {
				Description = '{$Keywords.FountainPlural} restore {#BoldFormatGraft}{$TooltipData.ExtractData.Heal:P}{#Prev}{!Icons.Health}. ' ..
					'The next is always offered when one can appear, and turns {#BoldFormatGraft}1 {#Prev}random ' ..
					'{$Keywords.Common} {$Keywords.GodBoonNoTooltip} of yours {$TooltipData.ExtractData.RarityLevel}.',
			},
		},
	})
end

if boon_edit_on('ConcaveStone') then
	boon_text({
		Traits = {
			UnpickedBoonKeepsake = {
				Description = 'After you collect your next {$Keywords.GodBoon} or Hammer, {#AltUpgradeFormat}{$TooltipData.ExtractData.Chance}% {#Prev}of the time it appears again.',
			},
		},
	})
end

if boon_edit_on('FigLeaf') then
	boon_text({
		Traits = {
			SkipEncounterKeepsake = {
				Description = 'A single {$Keywords.EncounterAlt} in {#AltUpgradeFormat}{$TooltipData.ReportedUses} {#Prev}{$Keywords.BiomePlural} may be blissfully free from foes the rest of this night, and leaves a {$Keywords.Fountain} behind. Uses left before the final Guardian become extra {$Keywords.FountainPlural}.',
			},
		},
	})
end

if boon_edit_on('WhiteAntler') then
	boon_text({
		Traits = {
			LowHealthCritKeepsake = {
				Description = 'Gain {#AltUpgradeFormat}+{$TooltipData.ExtractData.Chance}% {#Prev}{$Keywords.Crit} damage chance while you wear this {$Keywords.KeepsakeAlt}, but you are limited to {#AltPenaltyFormat}{$TooltipData.ExtractData.Health}{!Icons.HealthDown}{#Prev}.',
			},
		},
	})
end

if boon_edit_on('EvilEye') then
	boon_text({
		Traits = {
			DeathVengeanceKeepsake = {
				Description = 'Deal {#AltUpgradeFormat}{$TooltipData.ExtractData.Damage:P} {#Prev}damage to the last foe that struck you.',
			},
		},
	})
end

if boon_edit_on('MetallicDroplet') then
	boon_text({
		Traits = {
			TimedBuffKeepsake = {
				Description = 'You move, strike, and {$Keywords.HoldAlt} {#BoldFormatGraft}{$TooltipData.ExtractData.Speed}% {#Prev}faster for the next {#UpgradeFormat}{$TooltipData.ExtractData.Duration} Sec.{#Prev}, then keep {#AltUpgradeFormat}' ..
					math.floor(mod.tuning.MetallicDroplet.ResidualFraction * 100 + 0.5) ..
					'% {#Prev}of that boost while you hold this {$Keywords.KeepsakeAlt}.',
			},
		},
	})
end

if boon_edit_on('StutterStep') then
	boon_text({
		Traits = {
			SorcerySpeedBoon = {
				Description = 'You can {$Keywords.Dash} more frequently, and your {$Keywords.SprintBoonAlt} effects strike more often while you {$Keywords.Sprint}.',
			},
		},
	})
end

if boon_edit_on('MeanStreak') then
	boon_text({
		Traits = {
			TimedKillBuffBoon = {
				Description = 'Whenever you slay a foe, deal more damage for the next {#BoldFormatGraft}{$TooltipData.ExtractData.Duration} Sec.',
			},
		},
	})
end

if boon_edit_on('PostHaste') then
	boon_text({
		Traits = {
			SlowProjectileBoon = {
				DisplayName = 'Post Haste',
				Description = 'Any {$Keywords.GodBoon} effects that recharge over time recharge faster.',
			},
		},
	})
end

if boon_edit_on('MidnightOil') then
	boon_text({
		Traits = {
			[MIDNIGHT_OIL_TRAIT] = {
				InheritFrom = 'BaseBoonMultiline',
				DisplayName = 'Midnight Oil',
				Description = 'Your {$Keywords.Spell} needs ' ..
					'{#AltUpgradeFormat}{$TooltipData.ExtractData.TooltipMidnightOil:P} {#Prev}less ' ..
					'{!Icons.Mana} to charge up.',
			},
		},
		StatLines = {
			BoonEditMidnightOilStatDisplay = { Name = 'Magick Charge Discount:', Index = 1 },
		},
	})
end

local function flawless_execution_text()
	return {
		InheritFrom = 'BaseBoonMultiline',
		DisplayName = 'Flawless Execution',
		Description = 'You deal more damage and take less damage the longer ' ..
			'foes are around, up to {#BoldFormatGraft}{$TooltipData.ExtractData.TooltipMaxBonus}%{#Prev}. ' ..
			'The bonus resets whenever you are hit.',
	}
end

if boon_edit_on('FlawlessExecution') then
	boon_text({
		Traits = {
			[FLAWLESS_EXECUTION_TRAIT] = flawless_execution_text(),
			[FLAWLESS_EXECUTION_DUO_TRAIT] = flawless_execution_text(),
		},
		Flavor = {
			BoonEditFlawlessExecutionFlavorText = 'Ten out of ten.',
		},
		StatLines = {
			BoonEditFlawlessExecutionRateStatDisplay = { Name = 'Bonus Damage & Resistance per Second:', Index = 1 },
		},
		CombatText = {
			BoonEditFlawlessExecutionExpired = '{!Icons.DownArrow} {#AltPenaltyFormat}Flawless Execution{#Prev}!',
		},
	})
end

local function distress_call_text()
	return {
		InheritFrom = 'BaseBoonMultiline',
		DisplayName = 'Distress Call',
		Description = mod.tuning.DistressCall.OnEncounterStart
			and 'At the start of each {$Keywords.EncounterAlt}, summon an ally to the fight for a few seconds.'
			or 'After you take damage, summon an ally to the fight for a few seconds.',
	}
end

if boon_edit_on('DistressCall') then
	boon_text({
		Traits = {
			[DISTRESS_CALL_TRAIT] = distress_call_text(),
			[DISTRESS_CALL_DUO_TRAIT] = distress_call_text(),
		},
		Flavor = {
			BoonEditDistressCallFlavorText = 'Mayday? Mayday!',
		},
		StatLines = {
			BoonEditDistressCallCooldownStatDisplay = { Name = 'Distress Call Cooldown:', Index = 1, Suffix = ' Sec.' },
			BoonEditDistressCallDurationStatDisplay = { Name = 'Ally Duration:', Index = 1, Suffix = ' Sec.' },
		},
	})
end

if boon_edit_on('SturdyInvestment') then
	boon_text({
		Traits = {
			[STURDY_INVESTMENT_TRAIT] = {
				InheritFrom = 'BaseBoonMultiline',
				DisplayName = 'Sturdy Investment',
				Description = 'You gain {!Icons.ArmorTotal} upon gaining, spending or losing {!Icons.Currency}.',
			},
		},
	})
end

if boon_edit_on('DoubleTime') then
	boon_text({
		Traits = {
			[DOUBLE_TIME_TRAIT] = {
				InheritFrom = 'BaseBoonMultiline',
				DisplayName = 'Double Time',
				Description = 'Gain an extra {$Keywords.Cast} and {$Keywords.Dash}.',
			},
		},
		Flavor = {
			BoonEditDoubleTimeFlavorText = 'Double time, but where is my double pay?',
		},
	})
end

if boon_edit_on('BurningMeteor') then
	boon_text({
		Traits = {
			BurnSprintBoon = {
				DisplayName = 'Burning Meteor',
				Description = 'Your fireball effects from {#BoldFormatGraft}Hestia {#Prev}are larger, deal more damage, and inflict {$Keywords.Burn} equal to the damage they deal.',
			},
		},
		StatLines = {
			BoonEditMeteorDamageStatDisplay = { Name = 'Fireball Damage:', Index = 1 },
		},
	})
end

if boon_edit_on('CardioGain') then
	boon_text({
		Traits = {
			HestiaManaBoon = {
				Description = 'Whenever your {$Keywords.Attack} or {$Keywords.Special} deals damage, restore {!Icons.Mana}. While you {$Keywords.Sprint}, restore that much every {#BoldFormatGraft}' ..
					tostring(mod.tuning.CardioGain.SprintSecondsPerHit) .. ' Sec.{#Prev}, a little at a time.',
			},
		},
	})
end

if boon_edit_on('VolcanicCrown') then
	boon_text({
		Traits = {
			AloneDamageBoon = {
				DisplayName = 'Volcanic Crown',
				Description = 'After your {$Keywords.CastEX} expires, it releases a ring of ' ..
					'{#BoldFormatGraft}{$TooltipData.ExtractData.TooltipFireballs} {#Prev}fireballs from its ' ..
					'center. Each bounces {#BoldFormatGraft}{$TooltipData.ExtractData.TooltipBounces} {#Prev}' ..
					'times, leaving burning ground wherever it lands.',
			},
		},
	})
end

if boon_edit_on('BeachBall') and mod.tuning.BeachBall.FireOnDash then
	boon_text({
		Traits = {
			PoseidonSplashSprintBoon = {
				Description = 'Your {$Keywords.Dash} and {$Keywords.Sprint} create a watery globe behind you, which surges ahead once you stop.',
			},
		},
	})
end

if boon_edit_on('BreakerRush') then
	boon_text({
		Traits = {
			PoseidonSprintBoon = {
				Description = not mod.tuning.BreakerRush.Alt
					and (mod.tuning.BreakerRush.Froth
						and '{$Keywords.DashSet} hits surrounding foes with a splash that inflicts {$Keywords.KnockbackAmplify}, and again once you stop.'
						or '{$Keywords.DashSet} hits surrounding foes with a splash, and again once you stop.')
					or mod.tuning.BreakerRush.StartEndOnly
					and '{$Keywords.DashSet} launches a splash at each surrounding foe, and again once you stop.'
					or '{$Keywords.DashSet} launches a splash at each surrounding foe, repeatedly while you sprint, and again once you stop.',
			},
		},
	})
end

if boon_edit_on('ArterialSpray') then
	boon_text({
		Traits = {
			DoubleSplashBoon = {
				Description = 'Your splash effects from {#BoldFormatGraft}Poseidon {#Prev}hit a second time with reduced power {#ItalicLightFormat}(and take the color of the River Styx){#Prev}.',
			},
		},
		StatLines = {
			BoonEditSecondSplashStatDisplay = { Name = 'Second Splash Damage:', Index = 1 },
		},
	})
end

if boon_edit_on('RippleEffect') then
	boon_text({
		Traits = {
			MoneyDamageBoon = {
				Description = 'Your {$Keywords.BoonEditRippleProjectiles} from Olympians have a chance to fire again.',
			},
		},
		Keywords = {
			BoonEditRippleProjectiles = {
				DisplayName = 'projectiles',
				Description = 'Effects from {#BoldFormatGraft}Ocean Swell{#Prev}, {#BoldFormatGraft}Fine Line{#Prev}, ' ..
					'{#BoldFormatGraft}Easy Shot{#Prev}, {#BoldFormatGraft}Controlled Burn{#Prev}, ' ..
					'{#BoldFormatGraft}Phalanx Shot{#Prev}, {#BoldFormatGraft}Support Fire{#Prev}, ' ..
					'{#BoldFormatGraft}Glowing Coal{#Prev}, {#BoldFormatGraft}Tipsy Shot {#Prev}and ' ..
					'{#BoldFormatGraft}Beach Ball{#Prev}.'
			},
		},
		StatLines = {
			BoonEditRippleRepeatStatDisplay = { Name = 'Repeat Chance:', Index = 1 },
		},
	})
end

if boon_edit_on('ArcFlash') then
	boon_text({
		Traits = {
			EchoExpirationBoon = {
				Description = 'Your {$Keywords.Echo} effects are stronger, and damage from {$Keywords.Omega} ' ..
					'immediately activates them.',
			},
		},
		StatLines = {
			BoonEditArcFlashStatDisplay = { Name = 'Bonus {$Keywords.Echo} Damage:', Index = 1 },
		},
	})
end

if boon_edit_on('ShockingLoss') then
	boon_text({
		Traits = {
			SpawnKillBoon = {
				Description = 'Your lightning bolts may destroy susceptible foes outright, most likely the ' ..
					'first time each is struck. {$Keywords.BossPlural} instead take {#BoldFormatGraft}' ..
					'{$TooltipData.ExtractData.TooltipGuardianDamage} {#Prev}damage, at most once every ' ..
					'{#BoldFormatGraft}{$TooltipData.ExtractData.TooltipGuardianInterval} Sec.{#Prev}',
			},
		},
		StatLines = {
			BoonEditShockingLossStatDisplay = { Name = 'First-Hit Destruction Chance:', Index = 1 },
		},
	})
end

if boon_edit_on('KillerCurrent') then
	boon_text({
		Traits = {
			LightningVulnerabilityBoon = {
				Description = 'Damaging a {$Keywords.KnockbackAmplify}-afflicted foe may strike it with lightning.',
			},
		},
		StatLines = {
			BoonEditKillerCurrentStatDisplay = { Name = 'Strike Chance:', Index = 1 },
		},
	})
end

if boon_edit_on('PowerSurge') then
	boon_text({
		Traits = {
			ZeusManaBoltBoon = {
				Description = 'Whenever you use or restore {!Icons.Mana}, a random surrounding foe is struck by lightning.',
			},
		},
	})
end

if boon_edit_on('ThermalDynamics') then
	boon_text({
		Traits = {
			EchoBurnBoon = {
				Description = 'Your lightning bolts from Zeus also inflict {$Keywords.Burn} ' ..
					'for a share of the damage they deal.',
			},
		},
		StatLines = {
			BoonEditThermalScorchStatDisplay = { Name = '{$Keywords.Burn} per Damage Dealt:', Index = 1 },
		},
	})
end

if boon_edit_on('GloriousDisaster') then
	boon_text({
		Traits = {
			ApolloSecondStageCastBoon = {
				Description = 'Your {$Keywords.CastEX} repeatedly strikes foes with lightning bolts.',
			},
		},
	})
end

if boon_edit_on('IonicGain') then
	boon_text({
		Traits = {
			ZeusManaBoon = {
				Description = 'In each {$Keywords.EncounterAlt}, an {$Keywords.ManaDropZeus} appears in the ' ..
					'area. Standing near it restores {!Icons.Mana}, and using it restores {#ItalicFormat}all ' ..
					'{#Prev}{!Icons.Mana}.',
			},
		},
	})
end

if boon_edit_on('HarmForTheAfflicted') then
	boon_text({
		Traits = {
			NewStatusDamage = {
				Description = 'Inflicting a {$Keywords.Status} deals {#BoldFormatGraft}{$TooltipData.ExtractData.Damage} {#Prev}damage.',
			},
		},
	})
end


if boon_edit_on('Preparation') then
	boon_text({
		Traits = {
			PreChargeTalent = {
				Description = 'Whenever you enter an {$Keywords.EncounterAlt}, your {$Keywords.Spell} starts {#UpgradeFormat}{$TooltipData.StatDisplay1} {#Prev}charged.',
			},
		},
	})
end


if boon_edit_on('HotSpring') then
	boon_text({
		Traits = {
			SteamBoon = {
				DisplayName = 'Hot Spring',
				Description = 'Your fire puddles from {#BoldFormatGraft}Hestia {#Prev}release {$Keywords.Steam}.',
			},
		},
		StatLines = {
			BoonEditHotSpringStatDisplay = {
				Name = 'Steam Damage:',
				Index = 1,
				Suffix = ' {#Prev}{#ItalicFormat}(every {$TooltipData.ExtractData.Fuse} Sec.)',
			},
		},
	})
end


if boon_edit_on('ScaldingVapor') then
	boon_text({
		Traits = {
			SteamBoon = {
				Description = 'If foes with {$Keywords.KnockbackAmplify} are struck by your fireball effects ' ..
					'from {#BoldFormatGraft}Hestia{#Prev}, they are engulfed in {$Keywords.Steam}.',
			},
		},
		Keywords = {
			Steam = {
				Description = 'A burning cloud that rapidly deals damage. Lasts {#BoldFormatGraft}{$TooltipData.ExtractData.Duration} Sec.{#Prev}',
			},
		},
	})
end


if boon_edit_on('DualMoonshot') then
	boon_text({
		Traits = {
			StaffTripleShotTrait = {
				Description = 'Your {$Keywords.SpecialSet} fire {#UpgradeFormat}{$TooltipData.ExtractData.Projectiles} {#Prev}projectiles.',
			},
		},
	})
end

if boon_edit_on('ReaperKnives') then
	boon_text({
		Traits = {
			DaggerSpecialReturnTrait = {
				DisplayName = 'Hook Knives',
				Description = 'Your {$Keywords.SpecialSet} return to you and deal {#UpgradeFormat}' ..
					'{$TooltipData.ExtractData.DamageIncrease:P} {#Prev}damage striking foes from behind.',
			},
		},
	})
end

if boon_edit_on('EnduringCoil') then
	boon_text({
		Traits = {
			TorchSpecialImpactTrait = {
				Description = 'Your {$Keywords.SpecialSet} last {#UpgradeFormat}{$TooltipData.ExtractData.Duration}% {#Prev}longer.',
			},
		},
	})
end

if boon_edit_on('HiddenKnives') then
	boon_text({
		Traits = {
			DaggerSpecialFanTrait = {
				Description = 'Your {$Keywords.SpecialSet} deal {#UpgradeFormat}{$TooltipData.ExtractData.DamageIncrease:P} ' ..
					'{#Prev}damage and your {$Keywords.SpecialEX} fires {#UpgradeFormat}+{$TooltipData.ExtractData.Amount} ' ..
					'{#Prev}shots in a ring around you.',
			},
		},
	})
end

if boon_edit_on('NaglfarWake') then
	boon_text({
		Traits = {
			SWuNaglfarWakeTrait = {
				InheritFrom = 'BaseBoonMultiline',
				DisplayName = 'Naglfar Wake',
				Description = 'Your {$Keywords.SpecialSet} trigger the effects of your {$Keywords.Dash} boon along their path, ' ..
					'without using {!Icons.Mana}.',
			},
		},
	})
end

if boon_edit_on('MoreDashBoons') then
	local function blink(name, tweaked, original)
		return { InheritFrom = 'BaseBoonMultiline', DisplayName = name, Description = more_dash_rework_on() and tweaked or original or tweaked }
	end
	boon_text({
		Traits = {
			SWuFlameBlinkBoon = blink('Flame Blink',
				'Spawns fireballs along your dash and sprint trail that leave behind lava pools. Your fire puddles also inflict {$Keywords.Burn} ' ..
				(mod.tuning.MoreDashBoons.FlameBlinkPuddleScorch == 1 and 'equal to the damage they deal.'
					or 'equal to {#UpgradeFormat}' .. math.floor(mod.tuning.MoreDashBoons.FlameBlinkPuddleScorch * 100 + 0.5) .. '% {#Prev}of the damage they deal.'),
				'Spawns fireballs from your dash trail that leave behind lava pools.'),
			SWuFlutterBlinkBoon = blink('Flutter Blink',
				'Fires large arrows at targets where your dash starts and ends, each with a ' ..
				math.floor(mod.tuning.MoreDashBoons.FlutterCharmChance * 100 + 0.5) ..
				'% chance to inflict {$Keywords.Charm}.',
				'Fires large arrows along targets made by your dash trail.'),
			SWuThunderBlinkBoon = blink('Thunder Blink',
				'Your dash and sprint trail fires chain-lightning at nearby foes.',
				'Creates chain lightning from your dash trail.'),
			SWuCrystalBlinkBoon = blink('Crystal Blink',
				'Creates crystal beams along your dash and sprint trail that inflict {$Keywords.Root}.',
				'Creates crystal beams along your dash trail.'),
			SWuSwornBlinkBoon = blink('Sworn Blink',
				'Creates a rift in the shape of your dash trail, which erupts after a short delay and inflicts {$Keywords.Link}.',
				'Creates a rift in the shape of your dash trail.'),
			SWuBloodyBlinkBoon = blink('Bloody Blink',
				'Creates multiple {$Keywords.BladeRift} from your dash trail which spill {!Icons.BloodDropIcon} on hit.'),
			SWuWaveBlinkBoon = blink('Wave Blink',
				'Your {$Keywords.Dash} and {$Keywords.Sprint} send waves ahead of you.',
				'Creates outward waves from your dash trail.'),
			SWuBlindingBlinkBoon = blink('Blinding Blink',
				'Completely blinds foes caught in your dash trail for ' ..
				'{#BoldFormatGraft}{$TooltipData.ExtractData.Duration} Sec.{#Prev}, leaving them with {$Keywords.Mark} for as long.',
				'Completely blinds foes caught in your dash trail for ' ..
				'{#BoldFormatGraft}{$TooltipData.ExtractData.Duration} Sec.{#Prev}'),
			SWuVolcanicBlinkBoon = blink('Volcanic Blink',
				'Drops mines where your dash starts and ends, which go off in a large blast.',
				'Drops mines behind your dash trail.'),
		},
		StatLines = {
			BoonEditDashMagickStatDisplay = {
				Name = 'Magick per Dash near Foes:',
				Index = 2,
				Suffix = '{!Icons.Mana}',
			},
			BoonEditDashMagickBlindStatDisplay = {
				Name = 'Magick per Blind:',
				Index = 2,
				Suffix = '{!Icons.Mana}',
			},
			BoonEditDashMagickRiftStatDisplay = {
				Name = 'Magick per Rift:',
				Index = 2,
				Suffix = '{!Icons.Mana}',
			},
			BoonEditDashMagickCrystalStatDisplay = {
				Name = 'Magick per Crystal:',
				Index = 2,
				Suffix = '{!Icons.Mana}',
			},
			BoonEditFlameBlinkLavaStatDisplay = {
				Name = 'Lava Damage:',
				Index = 1,
			},
			BoonEditDashMagickSprintStatDisplay = {
				Name = 'Magick per Sec. while Sprinting:',
				Index = 2,
				Suffix = '{!Icons.Mana}',
			},
		},
	})
end


if boon_edit_on('PharaohEtchings') then
	boon_text({
		Traits = {
			StaffLoneShadeRallyTrait = {
				Description = '{$Keywords.ShadeMerc} deal {#UpgradeFormat}{$TooltipData.ExtractData.TooltipDamageBonus:P} ' ..
					'{#Prev}damage, and fields from your {$Keywords.DashStrike} last {#UpgradeFormat}' ..
					math.floor(mod.tuning.AspectOfAnubis.EtchingsFieldDuration * 100 + 0.5) .. '% {#Prev}longer.',
			},
		},
	})
end


if boon_edit_on('AspectOfAnubis') then
	local swapped = boon_edit_configured('AnkhSwapSecondaries')
	local launcher = swapped and '{$Keywords.SpecialSet}' or '{$Keywords.AttackSet}'
	local puller = swapped and '{$Keywords.AttackSet}' or '{$Keywords.SpecialSet}'
	boon_text({
		Keywords = {
			RaiseDeadAspect = {
				Description = '{#ItalicBoldFormat}{$Keywords.HiddenAspect}: {#Prev}{$Keywords.DashStrike} creates ' ..
					'damaging fields, ' .. launcher .. ' launch {$Keywords.ShadeMerc} at foes struck, and ' ..
					puller .. ' draw foes in.',
			},
		},
	})
end
