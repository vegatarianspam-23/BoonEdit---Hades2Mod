---@meta _


function boon_edit_when(when)
	if when == nil then return true end
	if type(when) == 'function' then return when() == true end

	for _, name in ipairs(when) do
		local negated = string.sub(name, 1, 1) == '!'
		local on = boon_edit_on(negated and string.sub(name, 2) or name)
		if on == negated then return false end
	end
	return true
end


function boon_list_set(list, traitName, wanted, after)
	if not list then return end

	local at = nil
	for i, name in ipairs(list) do
		if name == traitName then
			at = i
			break
		end
	end

	if wanted and not at then
		for i, name in ipairs(after and list or {}) do
			if name == after then
				table.insert(list, i + 1, traitName)
				return
			end
		end
		table.insert(list, traitName)
	elseif not wanted and at then
		table.remove(list, at)
	end
end


local function Group(name) return { SWuGroup = name } end
local function If(traitName, when) return { SWuTrait = traitName, When = when } end


BOON_EDIT_INFUSIONS = {
	Aphrodite = 'ElementalDodgeBoon',
	Apollo = 'ElementalRallyBoon',
	Ares = 'ElementalOlympianDamageBoon',
	Demeter = 'ElementalDamageCapBoon',
	Hephaestus = 'ElementalDamageBoon',
	Hera = 'ElementalRarityUpgradeBoon',
	Hestia = 'ElementalBaseDamageBoon',
	Poseidon = 'ElementalHealthBoon',
	Zeus = 'ElementalDamageFloorBoon',
}

local function Infusion(god) return If(BOON_EDIT_INFUSIONS[god], { 'InfusionSupport' }) end

local function MoreDash() return more_dash_on() and true or false end
local function MoreDashRework() return more_dash_on() and more_dash_rework_on() end
local function BreakerSplash() return boon_edit_on('BreakerRush') and mod.tuning.BreakerRush.Alt and true or false end
local function BreakerFroth() return boon_edit_on('BreakerRush') and not mod.tuning.BreakerRush.Alt and mod.tuning.BreakerRush.Froth and true or false end
local function Blink(god) return 'zerp-More_Dash_Boons-' .. god .. 'BlinkTrailBoon' end


BOON_EDIT_ROLES = {
	{
		Name = 'SWuFireballTraits',
		Base = { 'CastProjectileBoon', 'FireballManaSpecialBoon', Blink('Hestia') },
		Add = {
			If('AloneDamageBoon', { 'VolcanicCrown' }),
			If('SWuFlameBlinkBoon', MoreDash),
		},
	},
	{
		Name = 'SWuFirePuddleTraits',
		Base = { 'HestiaSprintBoon', Blink('Hestia') },
		Add = {
			If('AloneDamageBoon', { 'VolcanicCrown' }),
			If('SWuFlameBlinkBoon', MoreDash),
		},
	},
	{
		Name = 'SWuVolcanicCrownTraits',
		Base = {},
		Add = { If('AloneDamageBoon', { 'VolcanicCrown' }) },
	},
	{
		Name = 'SWuGlowTraits',
		Base = { 'MassiveKnockupBoon' },
		Add = {
			If('HephaestusCastBoon', { 'AnvilRing' }),
			If('HephaestusSprintBoon', { 'SmithyRush' }),
		},
	},
	{
		Name = 'SWuSplashBonusTraits',
		Base = { 'PoseidonWeaponBoon', 'PoseidonSpecialBoon' },
		Add = {
			If('PoseidonSprintBoon', BreakerSplash),
			If('PoseidonSplashSprintBoon', { 'BeachBall' }),
			If('PoseidonCastBoon', { 'TidalRing' }),
			If('PoseidonExCastBoon', { 'GeyserSpout' }),
		},
	},
	{
		Name = 'SWuHephaestusArmorTraits',
		Base = { 'HeavyArmorBoon', 'ArmorBoon', 'EncounterStartDefenseBuffBoon' },
	},
	{
		Name = 'SWuAphroditeSupportTraits',
		Base = { 'HealthRewardBonusBoon', 'FocusRawDamageBoon', 'HighHealthOffenseBoon' },
		Add = { Infusion('Aphrodite') },
	},
	{
		Name = 'SWuApolloSupportTraits',
		Base = { 'ApolloCastAreaBoon', 'PerfectDamageBonusBoon', 'DoubleStrikeChanceBoon', 'ApolloExCastBoon' },
		Add = { Infusion('Apollo') },
	},
	{
		Name = 'SWuAresSupportTraits',
		Base = { 'AresStatusDoubleDamageBoon', 'MissingHealthCritBoon', 'LowHealthLifestealBoon' },
		Add = { Infusion('Ares') },
	},
	{
		Name = 'SWuDemeterSupportTraits',
		Base = { 'ReserveManaHitShieldBoon', 'PlantHealthBoon', 'BoonGrowthBoon' },
		Add = { Infusion('Demeter') },
	},
	{
		Name = 'SWuHephaestusSupportTraits',
		Base = { 'MassiveDamageBoon', 'ManaToHealthBoon', 'AntiArmorBoon' },
		Add = { Infusion('Hephaestus') },
	},
	{
		Name = 'SWuHeraSupportTraits',
		Base = { 'BoonDecayBoon', 'CommonGlobalDamageBoon', 'DamageShareRetaliateBoon' },
		Add = { Infusion('Hera') },
	},
	{
		Name = 'SWuHestiaSupportTraits',
		Base = { 'BurnExplodeBoon', 'BurnArmorBoon', 'AloneDamageBoon' },
		Add = { Infusion('Hestia') },
	},
	{
		Name = 'SWuHestiaScorchTraits',
		Base = { 'OmegaZeroBurnBoon', 'BurnArmorBoon', 'BurnStackBoon' },
	},
	{
		Name = 'SWuPoseidonSupportTraits',
		Base = { 'DoubleRewardBoon', 'RoomRewardBonusBoon' },
		Add = { Infusion('Poseidon') },
	},
	{
		Name = 'SWuPoseidonSupport2Traits',
		Base = { 'EncounterStartOffenseBuffBoon', 'PoseidonExCastBoon', 'FocusDamageShaveBoon' },
		Add = { Infusion('Poseidon') },
	},
	{
		Name = 'SWuZeusSupportTraits',
		Base = { 'BoltRetaliateBoon', 'ZeusManaBoltBoon', 'CastAnywhereBoon', 'FocusLightningBoon' },
		Add = { Infusion('Zeus') },
	},
	{
		Name = 'ApolloBlindTraits',
		Add = { If('ApolloExCastBoon', { 'ProminenceFlare' }) },
	},
	{
		Name = 'SWuAresRiftTraits',
		Base = { 'AresExCastBoon', Blink('Ares') },
		Add = { If('SWuBloodyBlinkBoon', MoreDash) },
	},
	{
		Name = 'SWuHeraRiftTraits',
		Base = { 'OmegaHeraProjectileBoon', Blink('Hera') },
		Add = { If('SWuSwornBlinkBoon', MoreDash) },
	},
	{
		Name = 'SWuOceanSwellTraits',
		Base = { 'OmegaPoseidonProjectileBoon', Blink('Poseidon') },
		Add = { If('SWuWaveBlinkBoon', MoreDash) },
	},
	{
		Name = 'SWuZeusCastSprintTraits',
		Base = { 'ZeusCastBoon', 'ZeusSprintBoon', Blink('Zeus') },
		Add = { If('SWuThunderBlinkBoon', MoreDash) },
	},
	{
		Name = 'SWuZeusChainTraits',
		Base = { 'FocusLightningBoon', Blink('Zeus') },
		Add = { If('SWuThunderBlinkBoon', MoreDash) },
	},
	{
		Name = 'DemeterRootTraits',
		Add = { If('SWuCrystalBlinkBoon', MoreDashRework) },
	},
	{
		Name = 'HestiaBurnTraits',
		Add = { If('SWuFlameBlinkBoon', MoreDashRework) },
	},
	{
		Name = 'SWuHammerTraits',
		Base = { 'HephaestusCastBoon' },
		Add = { If('HephaestusSprintBoon', { 'SmithyRush' }) },
	},
	{
		Name = 'AresBloodDropTraits',
		Add = {
			If('AresExCastBoon', { 'MeatGrinder' }),
			If('RendBloodDropBoon', { 'ProfuseBleeding' }),
		},
	},
	{
		Name = 'AresSwordTraits',
		Remove = { If('RendBloodDropBoon', { 'ProfuseBleeding' }) },
	},
	{
		Name = 'PoseidonSplashTraits',
		Add = { If('PoseidonSprintBoon', BreakerSplash) },
	},
	{
		Name = 'PoseidonKnockbackAmplifyTraits',
		Add = { If('PoseidonSprintBoon', BreakerFroth) },
	},
	{
		Name = 'HeraLinkTraits',
		Add = {
			If('OmegaHeraProjectileBoon', { 'FineLine' }),
			If('SWuSwornBlinkBoon', MoreDashRework),
		},
	},
	{
		Name = 'HephaestusMassiveTraits',
		Add = { If('SWuVolcanicBlinkBoon', MoreDash) },
		Remove = { If('HephaestusSprintBoon', { 'SmithyRush' }) },
	},
}


local DUO_REQUIREMENTS = { 'OfferRequirements' }

BOON_EDIT_REQUIREMENTS = {
	{ Trait = 'SpawnCastDamageBoon', When = { 'RousingReception' }, Set = { OneOf = { 'HeraCastBoon' } } },
	{ Trait = MIDNIGHT_OIL_TRAIT, When = { 'MidnightOil' }, Set = { OneOf = mod.tuning.MidnightOil.Hexes } },

	{ Trait = 'ManaShieldBoon', When = DUO_REQUIREMENTS, Set = { OneFromEachSet = {
		Group('SWuHeraSupportTraits'),
		Group('SWuHephaestusArmorTraits'),
	} } },
	{ Trait = 'ClearRootBoon', When = DUO_REQUIREMENTS, Set = { OneFromEachSet = {
		Group('HephaestusCoreTraits'),
		Group('DemeterRootTraits'),
	} } },
	{ Trait = 'ReboundingSparkBoon', When = DUO_REQUIREMENTS, Set = { OneFromEachSet = {
		Group('SWuZeusChainTraits'),
		Group('HephaestusCoreTraits'),
	} } },
	{ Trait = 'LightningDebuffGeneratorBoon', When = DUO_REQUIREMENTS, Set = { OneOf = Group('SWuZeusChainTraits') } },
	{ Trait = 'FireballRendBoon', When = DUO_REQUIREMENTS, Set = { OneFromEachSet = {
		{ 'AresWeaponBoon', 'AresSpecialBoon' },
		Group('SWuFireballTraits'),
	} } },
	{ Trait = 'SelfCastBoon', When = DUO_REQUIREMENTS, Set = { OneFromEachSet = {
		{ 'AresExCastBoon', 'AresCastBoon' },
		{ 'CastNovaBoon', 'DemeterCastBoon', 'CastAttachBoon' },
	} } },
	{ Trait = 'SelfCastBoon', When = { 'HostileEnvironment' }, Set = { OneFromEachSet = {
		Group('SWuAresRiftTraits'),
		{ 'CastNovaBoon', 'DemeterSprintBoon' },
	} } },
	{ Trait = 'AllCloseBoon', When = DUO_REQUIREMENTS, Set = { OneFromEachSet = {
		Group('PoseidonCoreTraits'),
		{ 'AphroditeWeaponBoon', 'AphroditeSpecialBoon', 'AphroditeManaBoon' },
	} } },
	{ Trait = 'LightningVulnerabilityBoon', When = DUO_REQUIREMENTS, Set = { OneFromEachSet = {
		Group('PoseidonKnockbackAmplifyTraits'),
		{ 'ZeusWeaponBoon', 'ZeusSpecialBoon' },
	} } },
	{ Trait = 'RaiseDeadBoon', When = DUO_REQUIREMENTS, Set = { OneFromEachSet = {
		Group('HeraCoreTraits'),
		Group('ApolloCoreTraits'),
	} } },
	{ Trait = 'CoverRegenerationBoon', When = DUO_REQUIREMENTS, Set = { OneFromEachSet = {
		Group('ApolloBlindTraits'),
		{ 'BurnArmorBoon', 'BurnExplodeBoon', If('AloneDamageBoon', { 'VolcanicCrown' }), Infusion('Hestia') },
	} } },
	{ Trait = 'AllElementalBoon', When = DUO_REQUIREMENTS, Set = { OneFromEachSet = {
		{ 'HeraWeaponBoon', 'HeraSpecialBoon', 'HeraCastBoon', 'HeraSprintBoon' },
		Group('SWuHeraSupportTraits'),
		{ 'DamageSharePotencyBoon', 'LinkedDeathDamageBoon', 'SpawnCastDamageBoon' },
	} } },
	{ Trait = 'CharmCrowdBoon', When = DUO_REQUIREMENTS, Set = { OneFromEachSet = {
		Group('HeraCoreTraits'),
		{ 'AphroditeManaBoon', 'AphroditeSprintBoon', 'AphroditeCastBoon' },
	} } },
	{ Trait = 'RandomStatusBoon', When = DUO_REQUIREMENTS, Set = { OneFromEachSet = {
		{ 'AphroditeWeaponBoon', 'AphroditeSpecialBoon' },
		{ 'AphroditeManaBoon', 'AphroditeSprintBoon', 'AphroditeCastBoon' },
		{ 'WeakVulnerabilityBoon', 'WeakPotencyBoon' },
	} } },
	{ Trait = 'DoubleBloodDropBoon', When = DUO_REQUIREMENTS, Set = { OneFromEachSet = {
		Group('AresBloodDropTraits'),
		Group('AresRendTraits'),
		Group('SWuAresSupportTraits'),
	} } },
	{ Trait = 'DoubleBloodDropBoon', When = { 'SanguinarySavor' }, Set = { OneFromEachSet = {
		Group('AresBloodDropTraits'),
		Group('AresRendTraits'),
		Group('AresSwordTraits'),
	} } },

	{ Trait = 'BloodManaBurstBoon', When = { 'CarnalPleasure' }, Set = { OneFromEachSet = {
		Group('AresBloodDropTraits'),
		{ 'ManaBurstBoon' },
	} } },
	{ Trait = 'SlamManaBurstBoon', When = { 'SmolderingForge' }, Set = { OneFromEachSet = {
		Group('AphroditeCoreTraits'),
		Group('SWuGlowTraits'),
	} } },
	{ Trait = 'AntiArmorBoon', When = { 'MoltenTouch' }, Set = { OneOf = Group('SWuGlowTraits') } },
	{ Trait = 'ClearRootBoon', When = { 'CryoPounder' }, Set = { OneFromEachSet = {
		Group('SWuGlowTraits'),
		Group('DemeterRootTraits'),
	} } },
	{ Trait = 'WeaponUpgradeBoon', When = { 'PremiumService' }, Set = { OneFromEachSet = {
		Group('SWuGlowTraits'),
		Group('SWuHephaestusArmorTraits'),
		Group('SWuHephaestusSupportTraits'),
	} } },
	{ Trait = 'BlindChanceBoon', When = { 'DazzlingDisplay' }, Set = {
		PriorityChance = 0.25,
		OneOf = { 'ApolloWeaponBoon', 'ApolloSpecialBoon' },
	} },
	{ Trait = 'ApolloSecondStageCastBoon', When = { 'GloriousDisaster' }, Set = { OneFromEachSet = {
		{ 'ApolloExCastBoon' },
		{ 'ZeusWeaponBoon', 'ZeusSpecialBoon', 'ZeusCastBoon', 'ZeusSprintBoon', 'ZeusManaBoon' },
	} } },
	{ Trait = 'SpawnKillBoon', When = { 'ShockingLoss' }, Set = { OneFromEachSet = {
		Group('ZeusEchoTraits'),
		Group('SWuZeusCastSprintTraits'),
		Group('SWuZeusSupportTraits'),
	} } },
	{ Trait = 'EchoBurnBoon', When = { 'ThermalDynamics' }, Set = { OneFromEachSet = {
		Group('ZeusCoreTraits'),
		Group('HestiaBurnTraits'),
	} } },
	{ Trait = 'SteamBoon', When = { 'ScaldingVapor' }, Set = { OneFromEachSet = {
		Group('PoseidonKnockbackAmplifyTraits'),
		Group('SWuFireballTraits'),
	} } },
	{ Trait = 'SteamBoon', When = { 'HotSpring' }, Set = { OneFromEachSet = {
		Group('PoseidonCoreTraits'),
		Group('SWuFirePuddleTraits'),
	} } },
	{ Trait = 'MassiveCastBoon', When = { 'SeismicHammer' }, Set = { OneFromEachSet = {
		Group('HephaestusMassiveTraits'),
		Group('SWuPoseidonSupport2Traits'),
	} } },
	{ Trait = 'SlowProjectileBoon', When = { 'PostHaste' }, Set = { OneOf = {
		'TimedCritVulnerabilityBoon', 'RetaliateInvulnerabilityBoon', 'AthenaProjectileBoon', 'PowerDrinkBoon',
		'FogDamageBonusBoon', 'HephaestusWeaponBoon', 'HephaestusSpecialBoon', 'PoseidonManaBoon',
		'ZeusManaBoon', 'AutoRevengeBoon', 'HadesInvisibilityRetaliateBoon',
	} } },
	{ Trait = 'SlowProjectileBoon', When = { 'PostHaste', 'DistressCall' }, Patch = function(requirement)
		if distress_call_on_encounter_start() then return end
		local held = boon_edit_hermes_duos_on() and DISTRESS_CALL_DUO_TRAIT or DISTRESS_CALL_TRAIT
		boon_list_set(requirement.OneOf, held, true)
	end },
	{ Trait = DISTRESS_CALL_DUO_TRAIT, When = function() return boon_edit_hermes_duo_on('DistressCall') end,
		Set = { OneFromEachSet = {
			{ 'HighHealthOffenseBoon', 'FocusRawDamageBoon', 'HealthRewardBonusBoon' },
			{ 'SlowProjectileBoon', 'LuckyBoon' },
		} } },
	{ Trait = FLAWLESS_EXECUTION_DUO_TRAIT, When = function() return boon_edit_hermes_duo_on('FlawlessExecution') end,
		Set = { OneFromEachSet = {
			Group('SWuApolloSupportTraits'),
			{ 'HermesWeaponBoon', 'HermesSpecialBoon', 'HermesCastDiscountBoon', 'SorcerySpeedBoon' },
		} } },
	{ Trait = 'BurnSprintBoon', When = { 'BurningMeteor' }, Set = { OneFromEachSet = {
		{ 'HestiaWeaponBoon', 'HestiaSpecialBoon', 'HestiaCastBoon' },
		Group('SWuFireballTraits'),
		Group('SWuHestiaSupportTraits'),
	} } },

	{ Trait = 'AmplifyConeBoon', When = { 'BreakerRush' }, Set = { OneFromEachSet = {
		{ 'PoseidonWeaponBoon', 'PoseidonSpecialBoon', If('PoseidonSprintBoon', BreakerSplash), Blink('Poseidon'), If('SWuWaveBlinkBoon', MoreDash) },
		{ 'PoseidonStatusBoon', 'PoseidonCastBoon' },
		Group('SWuPoseidonSupport2Traits'),
	} } },

	{ Trait = 'RendBloodDropBoon', When = { 'ProfuseBleeding' }, Set = { OneOf = Group('AresRendTraits') } },
	{ Trait = 'RendBloodDropBoon', When = { '!ProfuseBleeding' }, Set = function()
		return { OneOf = game.CombineTables(game.LinkedTraitData.AresRendTraits, game.LinkedTraitData.AresBloodDropTraits) }
	end },

	{ Trait = 'LuckyBoon', Patch = function(requirement) boon_edit_success_rate(requirement.OneOf) end },
}

for _, traitName in ipairs({ 'MassiveDamageBoon', 'MassiveKnockupBoon', 'DoubleMassiveAttackBoon', 'BlindClearBoon', 'ClearRootBoon' }) do
	table.insert(BOON_EDIT_REQUIREMENTS, {
		Trait = traitName,
		When = traitName == 'ClearRootBoon' and { 'SmithyRush', '!CryoPounder' } or { 'SmithyRush' },
		Patch = function(requirement) boon_edit_without(requirement, 'HephaestusSprintBoon') end,
	})
end

table.insert(BOON_EDIT_REQUIREMENTS, {
	Trait = 'DoubleMassiveAttackBoon',
	When = MoreDash,
	Patch = function(requirement) boon_edit_with(requirement, 'SWuVolcanicBlinkBoon', 'HephaestusSpecialBoon') end,
})


local function rolls(name, chance)
	return function()
		local value = chance()
		return boon_edit_on(name) and type(value) == 'number' and value > 0 and value < 1
	end
end

local function uncertain(name, chance)
	return function() return not boon_edit_on(name) or chance() < 1 end
end

BOON_EDIT_SUCCESS_RATE = {
	{ 'DoubleMassiveAttackBoon', rolls('ChainReaction', function() return mod.tuning.ChainReaction.SkipChance end) },
	{ 'AresExCastBoon', rolls('MeatGrinder', function() return mod.tuning.MeatGrinder.PlasmaChance end) },
	{ 'RendBloodDropBoon', rolls('ProfuseBleeding', function() return mod.tuning.ProfuseBleeding.SpillChance end) },
	{ 'LowHealthLifestealBoon', rolls('BloodSpree', function() return mod.tuning.BloodSpree.KillHealChance end) },
	{ 'LightningVulnerabilityBoon', rolls('KillerCurrent', function() return mod.tuning.KillerCurrent.BoltChance end) },
	{ 'RandomStatusBoon', rolls('EcstaticObsession', function() return mod.tuning.EcstaticObsession.CharmChance end) },
	{ 'SlamManaBurstBoon', rolls('SmolderingForge', function() return mod.tuning.SmolderingForge.HeartthrobChance end) },
	{ 'RaiseDeadBoon', rolls('SunWorshiper', function() return mod.tuning.SunWorshiper.RepeatChance end) },
	{ 'DoubleSplashBoon', function() return not boon_edit_on('ArterialSpray') end },
	{ 'BlindChanceBoon', uncertain('DazzlingDisplay', function() return mod.tuning.DazzlingDisplay.Chance end) },
	{ 'BloodManaBurstBoon', function()
		local chance = mod.tuning.CarnalPleasure.PickupHeartthrobChance
		return not boon_edit_on('CarnalPleasure') or (type(chance) == 'number' and chance > 0 and chance < 1)
	end },
}

function boon_edit_success_rate(list)
	for _, entry in ipairs(BOON_EDIT_SUCCESS_RATE) do
		boon_list_set(list, entry[1], entry[2]())
	end
end


BOON_EDIT_BROAD_RULES = {
	{ When = { 'VolcanicCrown' }, Any = { 'CastProjectileBoon', 'FireballManaSpecialBoon' }, Add = 'AloneDamageBoon' },
}


BOON_EDIT_COMPATIBLE = {
	{ When = { 'HostileEnvironment' }, Trait = 'SelfCastBoon', With = mod.tuning.HostileEnvironment.CompatibleCasts },
}


BOON_EDIT_EXCLUSIVE = {
	{ When = { 'LocalClimate' }, Trait = 'CastAttachBoon', With = mod.tuning.LocalClimate.ExclusiveCasts },
}


BOON_EDIT_INFECTION = {
	DelayedKnockbackEffect = Group('SWuGlowTraits'),
	DamageShareEffect = {
		If('OmegaHeraProjectileBoon', { 'FineLine' }),
	},
}


local function group_names()
	local names = {}
	for name, group in pairs(game.LinkedTraitData) do
		if type(group) == 'table' then names[group] = name end
	end
	return names
end


function boon_edit_resolve(value)
	if type(value) ~= 'table' then return value end

	if value.SWuGroup then
		game.LinkedTraitData[value.SWuGroup] = game.LinkedTraitData[value.SWuGroup] or {}
		return game.LinkedTraitData[value.SWuGroup]
	end

	local out = {}
	for _, item in ipairs(value) do
		if type(item) == 'table' and item.SWuTrait then
			if boon_edit_when(item.When) then table.insert(out, item.SWuTrait) end
		else
			table.insert(out, boon_edit_resolve(item))
		end
	end
	for key, item in pairs(value) do
		if type(key) ~= 'number' then out[key] = boon_edit_resolve(item) end
	end
	return out
end


local function capture(value, names)
	if type(value) ~= 'table' then return value end
	if names[value] then return Group(names[value]) end

	local out = {}
	for key, item in pairs(value) do out[key] = capture(item, names) end
	return out
end


local function explicit_lists(requirement, names)
	local lists = {}
	if type(requirement.OneOf) == 'table' and not names[requirement.OneOf] then
		table.insert(lists, requirement.OneOf)
	end
	for _, set in ipairs(requirement.OneFromEachSet or {}) do
		if type(set) == 'table' and not names[set] then table.insert(lists, set) end
	end
	return lists
end


function boon_edit_without(requirement, traitName)
	for _, list in ipairs(explicit_lists(requirement, group_names())) do
		boon_list_set(list, traitName, false)
	end
end


function boon_edit_with(requirement, traitName, beside)
	for _, list in ipairs(explicit_lists(requirement, group_names())) do
		if game.Contains(list, beside) then boon_list_set(list, traitName, true, beside) end
	end
end


local function same_members(a, b)
	if #a ~= #b then return false end

	local members = game.ToLookup(a)
	for _, name in ipairs(b) do
		if not members[name] then return false end
	end
	return true
end


local function relink(names)
	local function live(set)
		if type(set) ~= 'table' or names[set] then return set end
		for _, role in ipairs(BOON_EDIT_ROLES) do
			local base = mod.BoonEditGroupBase[role.Name]
			local group = game.LinkedTraitData[role.Name]
			if not role.Base and base and group and (same_members(set, base) or same_members(set, group)) then
				return group
			end
		end
		return set
	end

	for traitName, requirement in pairs(game.TraitRequirements) do
		if type(requirement) == 'table' and not string.find(traitName, '-', 1, true) then
			requirement.OneOf = live(requirement.OneOf)
			for i, set in ipairs(requirement.OneFromEachSet or {}) do
				requirement.OneFromEachSet[i] = live(set)
			end
		end
	end
end


local function rebuild_roles()
	mod.BoonEditGroupBase = mod.BoonEditGroupBase or {}

	for _, role in ipairs(BOON_EDIT_ROLES) do
		local base = mod.BoonEditGroupBase[role.Name]
		if not base then
			base = game.ShallowCopyTable(role.Base or game.LinkedTraitData[role.Name] or {})
			mod.BoonEditGroupBase[role.Name] = base
		end

		game.LinkedTraitData[role.Name] = game.LinkedTraitData[role.Name] or {}
		local group = game.LinkedTraitData[role.Name]
		for i = #group, 1, -1 do group[i] = nil end
		for _, name in ipairs(base) do table.insert(group, name) end

		for _, member in ipairs(role.Remove or {}) do
			if boon_edit_when(member.When) then boon_list_set(group, member.SWuTrait, false) end
		end
		for _, member in ipairs(role.Add or {}) do
			if boon_edit_when(member.When) then boon_list_set(group, member.SWuTrait, true) end
		end
	end
end


local function remember(traitName, names)
	mod.BoonEditRequirementBase = mod.BoonEditRequirementBase or {}
	local base = mod.BoonEditRequirementBase
	if base[traitName] == nil then
		local current = game.TraitRequirements[traitName]
		base[traitName] = current and capture(current, names) or false
	end
	mod.BoonEditTouched[traitName] = true
end


local function restore()
	mod.BoonEditTouched = mod.BoonEditTouched or {}
	for traitName in pairs(mod.BoonEditTouched) do
		local base = mod.BoonEditRequirementBase[traitName]
		game.TraitRequirements[traitName] = base and boon_edit_resolve(base) or nil
	end
	mod.BoonEditTouched = {}
end


local function rebuild_infection()
	local infection = game.TraitData.PolymorphCurseTalent
	local args = infection and infection.SetupFunction and infection.SetupFunction.Args
	local curses = args and args.StatusTraitNames
	if not curses then return end

	mod.BoonEditInfectionBase = mod.BoonEditInfectionBase or {}
	for effectName, extra in pairs(BOON_EDIT_INFECTION) do
		local list = curses[effectName]
		if list then
			local base = mod.BoonEditInfectionBase[effectName]
			if not base then
				base = game.ShallowCopyTable(list)
				mod.BoonEditInfectionBase[effectName] = base
			end

			for i = #list, 1, -1 do list[i] = nil end
			for _, name in ipairs(base) do table.insert(list, name) end
			if config.enabled ~= false then
				for _, name in ipairs(boon_edit_resolve(extra)) do boon_list_set(list, name, true) end
			end
		end
	end
end


local function exclusion_lists(traitName)
	local trait = game.TraitData[traitName]
	local lists = {}
	for _, requirement in ipairs(trait and trait.GameStateRequirements or {}) do
		if type(requirement) == 'table' and type(requirement.HasNone) == 'table' then
			table.insert(lists, requirement.HasNone)
		end
	end
	return lists
end


local function rebuild_compatible()
	mod.BoonEditExclusionBase = mod.BoonEditExclusionBase or {}
	local base = mod.BoonEditExclusionBase

	local links = {}
	for _, rule in ipairs(BOON_EDIT_COMPATIBLE) do
		for _, other in ipairs(rule.With) do
			table.insert(links, { Trait = rule.Trait, Other = other, When = rule.When })
			table.insert(links, { Trait = other, Other = rule.Trait, When = rule.When })
		end
	end

	for _, link in ipairs(links) do
		base[link.Trait] = base[link.Trait] or {}
		for i, list in ipairs(exclusion_lists(link.Trait)) do
			base[link.Trait][i] = base[link.Trait][i] or game.ShallowCopyTable(list)
			for j = #list, 1, -1 do list[j] = nil end
			for _, name in ipairs(base[link.Trait][i]) do table.insert(list, name) end
		end
	end

	if config.enabled == false then return end
	for _, link in ipairs(links) do
		if boon_edit_when(link.When) then
			for _, list in ipairs(exclusion_lists(link.Trait)) do
				boon_list_set(list, link.Other, false)
			end
		end
	end
end


local function exclusive_list(traitName)
	local trait = game.TraitData[traitName]
	if not trait then return nil end
	local list = exclusion_lists(traitName)[1]
	if list then return list end
	trait.GameStateRequirements = trait.GameStateRequirements or {}
	local requirement = { Path = { 'CurrentRun', 'Hero', 'TraitDictionary' }, HasNone = {} }
	table.insert(trait.GameStateRequirements, requirement)
	return requirement.HasNone
end


local function rebuild_exclusive()
	mod.BoonEditExclusiveAdded = mod.BoonEditExclusiveAdded or {}
	local added = mod.BoonEditExclusiveAdded

	for traitName, names in pairs(added) do
		local list = exclusion_lists(traitName)[1]
		if list then
			for name in pairs(names) do boon_list_set(list, name, false) end
		end
		added[traitName] = nil
	end

	if config.enabled == false then return end
	for _, rule in ipairs(BOON_EDIT_EXCLUSIVE) do
		if boon_edit_when(rule.When) then
			for _, other in ipairs(rule.With) do
				for _, pair in ipairs({ { rule.Trait, other }, { other, rule.Trait } }) do
					local list = exclusive_list(pair[1])
					if list and not game.Contains(list, pair[2]) then
						table.insert(list, pair[2])
						added[pair[1]] = added[pair[1]] or {}
						added[pair[1]][pair[2]] = true
					end
				end
			end
		end
	end
end


local function apply_rules(names)
	for _, rule in ipairs(BOON_EDIT_REQUIREMENTS) do
		if boon_edit_when(rule.When) then
			remember(rule.Trait, names)
			if rule.Set then
				local set = type(rule.Set) == 'function' and rule.Set() or rule.Set
				game.TraitRequirements[rule.Trait] = boon_edit_resolve(set)
			end
			local requirement = game.TraitRequirements[rule.Trait]
			if rule.Patch and requirement then rule.Patch(requirement) end
		end
	end
end


local function apply_broad_rules(names)
	for _, rule in ipairs(BOON_EDIT_BROAD_RULES) do
		if boon_edit_when(rule.When) then
			for traitName, requirement in pairs(game.TraitRequirements) do
				if type(requirement) == 'table' and not string.find(traitName, '-', 1, true) then
					for _, list in ipairs(explicit_lists(requirement, names)) do
						local members = game.ToLookup(list)
						local match = rule.All ~= nil
						for _, name in ipairs(rule.Any or {}) do match = match or members[name] == true end
						for _, name in ipairs(rule.All or {}) do match = match and members[name] == true end

						if match and not members[rule.Add] then
							remember(traitName, names)
							table.insert(list, rule.Add)
						end
					end
				end
			end
		end
	end
end


local function hermes_trait_set(traitName, wanted, after)
	local hermes = game.LootData.HermesUpgrade
	if not hermes then return end

	wanted = wanted and game.TraitData[traitName] ~= nil
	boon_list_set(hermes.Traits, traitName, wanted, after)
	if hermes.TraitIndex then hermes.TraitIndex[traitName] = wanted or nil end

	local info = game.ScreenData and game.ScreenData.BoonInfo
	if not info then return end
	local dictionary = info.TraitDictionary and info.TraitDictionary.HermesUpgrade
	if dictionary then dictionary[traitName] = wanted or nil end
	local order = info.TraitSortOrder and info.TraitSortOrder.HermesUpgrade
	boon_list_set(order, traitName, wanted, after)
end


local function apply_hermes_legendaries(names)
	for _, traitName in ipairs(hermes_legendary_names()) do
		remember(traitName, names)
		game.TraitRequirements[traitName] = hermes_legendary_requirement(traitName)
	end
end


local function wrath_requirement(sets)
	local out = {}
	for i, set in ipairs(sets) do
		out[i] = type(set) == 'string' and Group(set) or set
	end
	return boon_edit_resolve({ OneFromEachSet = out })
end


local function apply_wrath_requirements(names)
	if not boon_edit_wrath_requirements_on() then return end
	for name, sets in pairs(mod.tuning.WrathOfOlympus.Offers or {}) do
		local traitName = WRATH_OF_OLYMPUS_GUID .. '-' .. name
		if type(sets) == 'table' and game.TraitData[traitName] then
			remember(traitName, names)
			game.TraitRequirements[traitName] = wrath_requirement(sets)
		end
	end
end


function boon_edit_sync_groups()
	restore()
	rebuild_roles()

	local names = group_names()
	if boon_edit_on('WrathOfOlympus') then relink(names) end
	rebuild_infection()
	rebuild_compatible()
	rebuild_exclusive()

	hermes_trait_set(MIDNIGHT_OIL_TRAIT, boon_edit_on('MidnightOil'), 'LuckyBoon')
	hermes_trait_set(DOUBLE_TIME_TRAIT, boon_edit_on('DoubleTime'), 'TimeStopLastStandBoon')
	hermes_trait_set(FLAWLESS_EXECUTION_TRAIT,
		boon_edit_on('FlawlessExecution') and not boon_edit_hermes_duos_on(),
		boon_edit_on('DoubleTime') and DOUBLE_TIME_TRAIT or 'TimeStopLastStandBoon')
	hermes_trait_set(DISTRESS_CALL_TRAIT,
		boon_edit_on('DistressCall') and not boon_edit_hermes_duos_on(),
		boon_edit_on('FlawlessExecution') and FLAWLESS_EXECUTION_TRAIT
		or boon_edit_on('DoubleTime') and DOUBLE_TIME_TRAIT or 'TimeStopLastStandBoon')

	boon_edit_mod_sync()
	hermes_legendary_chance_sync()

	if config.enabled == false then return end
	apply_rules(names)
	apply_broad_rules(names)
	apply_hermes_legendaries(names)
	apply_wrath_requirements(names)
end
