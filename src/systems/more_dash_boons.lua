---@meta _
---@diagnostic disable: lowercase-global


MORE_DASH_GUID = 'zerp-More_Dash_Boons'
MORE_DASH_ON_SPRINT = MORE_DASH_GUID .. 'OnSprintAction'
MORE_DASH_ONE_ONLY = MORE_DASH_GUID .. '.CheckNoExistingBlinkBoons'

MORE_DASH_COPIES = {
	{ Name = 'SWuFlameBlinkBoon', Source = 'HestiaBlinkTrailBoon', God = 'Hestia' },
	{ Name = 'SWuFlutterBlinkBoon', Source = 'AphroditeBlinkTrailBoon', God = 'Aphrodite' },
	{ Name = 'SWuThunderBlinkBoon', Source = 'ZeusBlinkTrailBoon', God = 'Zeus' },
	{ Name = 'SWuCrystalBlinkBoon', Source = 'DemeterBlinkTrailBoon', God = 'Demeter' },
	{ Name = 'SWuSwornBlinkBoon', Source = 'HeraBlinkTrailBoon', God = 'Hera' },
	{ Name = 'SWuBloodyBlinkBoon', Source = 'AresBlinkTrailBoon', God = 'Ares' },
	{ Name = 'SWuWaveBlinkBoon', Source = 'PoseidonBlinkTrailBoon', God = 'Poseidon' },
	{ Name = 'SWuBlindingBlinkBoon', Source = 'ApolloBlinkTrailBoon', God = 'Apollo' },
	{ Name = 'SWuVolcanicBlinkBoon', Source = 'HephaestusBlinkTrailBoon', God = 'Hephaestus' },
}


function more_dash_source(copy)
	return MORE_DASH_GUID .. '-' .. copy.Source
end


function more_dash_on()
	return boon_edit_mod_on('MoreDashBoons', MORE_DASH_GUID)
end


function more_dash_live()
	for _, on in pairs(game.SWuMoreDashBoons or {}) do
		if on then return true end
	end
	return false
end


function more_dash_rework_on()
	return mod.tuning.MoreDashBoons.Rework == true
end


function more_dash_rework()
	return more_dash_live() and more_dash_rework_on()
end


function more_dash_holds(traitName)
	return more_dash_live() and game.HeroHasTrait(traitName)
end


function more_dash_reworked(traitName)
	return more_dash_rework() and game.HeroHasTrait(traitName)
end


function more_dash_reserves(trait)
	local setup = type(trait) == 'table' and trait.SetupFunction
	return type(setup) == 'table' and setup.Name == 'TraitReserveMana'
end


function more_dash_priming(traitName)
	for _, copy in ipairs(MORE_DASH_COPIES) do
		if copy.Name == traitName then return more_dash_reserves(game.TraitData[more_dash_source(copy)]) end
	end
	return false
end


local function more_dash_rename(value, from, to, seen)
	if type(value) ~= 'table' or seen[value] then return end
	seen[value] = true
	for key, field in pairs(value) do
		if field == from then
			value[key] = to
		else
			more_dash_rename(field, from, to, seen)
		end
	end
end


local function more_dash_flutter_action(tuning)
	return {
		ValidProjectiles = { tuning.FlutterProjectile },
		ValidProjectilesLookup = game.ToLookup({ tuning.FlutterProjectile }),
		FirstHitOnly = true,
		FunctionName = _PLUGIN.guid .. '.SWuFlutterBlink',
		Args = {},
	}
end


local MORE_DASH_SUPPORT = { SWuFlameBlinkBoon = true }


local MORE_DASH_OVERRIDES = {
	SWuFlameBlinkBoon = function(trait, tuning)
		more_dash_rename(trait, tuning.FlameBlinkFireBase, tuning.FlameBlinkFire, {})
		more_dash_rename(trait, tuning.FlameBlinkBallBase, tuning.FlameBlinkBall, {})
		if not more_dash_rework_on() then return end
		local puddles = tuning.FlameBlinkPuddles
		trait.OnEnemyDamagedAction = {
			ValidProjectiles = puddles,
			ValidProjectilesLookup = game.ToLookup(puddles),
			FunctionName = _PLUGIN.guid .. '.SWuFlameBlinkScorch',
			Args = { EffectName = 'BurnEffect', Fraction = tuning.FlameBlinkPuddleScorch },
		}
		trait.BoonEditFlameBlinkPoolScale = tuning.FlameBlinkPoolDamage
		local extracts = { { Key = 'BoonEditFlameBlinkPoolScale', ExtractAs = 'TooltipPoolScale', SkipAutoExtract = true } }
		for _, entry in ipairs(trait.ExtractValues or {}) do
			if type(entry) == 'table' and entry.Key == 'ReportedMultiplier' then entry.Multiplier = 'TooltipPoolScale' end
			table.insert(extracts, entry)
		end
		trait.ExtractValues = with_keyword_extracts(extracts, 'Burn')
		for i, line in ipairs(trait.StatLines or {}) do
			if line == 'HestiaLavaPoolStatDisplay' then trait.StatLines[i] = 'BoonEditFlameBlinkLavaStatDisplay' end
		end
	end,

	SWuFlutterBlinkBoon = function(trait, tuning)
		trait.OnEnemyDamagedAction = more_dash_flutter_action(tuning)
	end,

	SWuCrystalBlinkBoon = function(trait, tuning)
		trait.OnEnemyDamagedAction = {
			ValidProjectiles = { tuning.CrystalProjectile },
			ValidProjectilesLookup = game.ToLookup({ tuning.CrystalProjectile }),
			FunctionName = _PLUGIN.guid .. '.SWuCrystalBlink',
			Args = { EffectName = tuning.CrystalEffect },
		}
		trait.ExtractValues = with_keyword_extracts(trait.ExtractValues, 'Root')
	end,

	SWuSwornBlinkBoon = function(trait, tuning)
		local action = trait[MORE_DASH_ON_SPRINT]
		local damage = action and action.FunctionArgs and action.FunctionArgs.DamageMultiplier
		if type(damage) ~= 'table' then return end
		damage.BaseValue = (damage.BaseValue or 1) * tuning.SwornPower
		for i, value in pairs(damage.AbsoluteStackValues or {}) do
			damage.AbsoluteStackValues[i] = value * tuning.SwornPower
		end
		local projectiles = { tuning.SwornRift, tuning.SwornProjectile }
		trait.OnEnemyDamagedAction = {
			ValidProjectiles = projectiles,
			ValidProjectilesLookup = game.ToLookup(projectiles),
			FunctionName = _PLUGIN.guid .. '.SWuSwornHitch',
			Args = {},
		}
		trait.ExtractValues = with_keyword_extracts(trait.ExtractValues, 'Link')
	end,

	SWuBlindingBlinkBoon = function(trait)
		local action = trait.OnEnemyDamagedAction
		if action then action.FunctionName = _PLUGIN.guid .. '.SWuBlindingBlink' end
		trait.ExtractValues = with_keyword_extracts(trait.ExtractValues, 'Mark')
	end,

	SWuVolcanicBlinkBoon = function(trait, tuning)
		trait.OnEnemyDamagedAction = {
			ValidProjectiles = { tuning.VolcanicBlast },
			ValidProjectilesLookup = game.ToLookup({ tuning.VolcanicBlast }),
			FunctionName = _PLUGIN.guid .. '.SWuVolcanicMineStun',
			Args = {},
		}
	end,
}


MORE_DASH_ACTIONS = {
	SWuFlameBlinkBoon = 'SWuFlameBlink',
	SWuFlutterBlinkBoon = 'SWuFlutterTrail',
	SWuThunderBlinkBoon = 'SWuThunderBlink',
	SWuCrystalBlinkBoon = 'SWuCrystalTrail',
	SWuSwornBlinkBoon = 'SWuSwornBlink',
	SWuWaveBlinkBoon = 'SWuWaveBlink',
	SWuVolcanicBlinkBoon = 'SWuVolcanicTrail',
}


MORE_DASH_COST_KIND = {
	FlameBlink = 'SprintPerSecond',
	FlutterBlink = 'PerDash',
	ThunderBlink = 'SprintPerSecond',
	CrystalBlink = 'PerCrystal',
	BloodyBlink = 'PerDash',
	VolcanicBlink = 'PerDash',
	BlindingBlink = 'PerBlind',
	SwornBlink = 'PerRift',
	WaveBlink = 'SprintPerSecond',
}


local MORE_DASH_COST_STAT = {
	PerDash = 'BoonEditDashMagickStatDisplay',
	PerBlind = 'BoonEditDashMagickBlindStatDisplay',
	PerRift = 'BoonEditDashMagickRiftStatDisplay',
	PerCrystal = 'BoonEditDashMagickCrystalStatDisplay',
	SprintPerSecond = 'BoonEditDashMagickSprintStatDisplay',
}


local moreDashKeys = nil

function more_dash_cost_key(traitName)
	if not moreDashKeys then
		moreDashKeys = {}
		for _, copy in ipairs(MORE_DASH_COPIES) do
			local key = copy.Name:match('^SWu(.-)Boon$')
			moreDashKeys[copy.Name] = key
			moreDashKeys[more_dash_source(copy)] = key
		end
	end
	return moreDashKeys[traitName]
end


function more_dash_cost(traitName)
	local key = more_dash_cost_key(traitName)
	local kind = key and MORE_DASH_COST_KIND[key]
	if not kind then return nil, key, 0 end
	local value = mod.tuning.MoreDashBoons.DashMagickCost[kind]
	if type(value) == 'table' then value = value[key] end
	return kind, key, type(value) == 'number' and value or 0
end


local function more_dash_magick_cost(trait, name)
	local kind, _, amount = more_dash_cost(name)
	if more_dash_reserves(trait) then trait.SetupFunction = nil end
	if not kind then return end
	trait.BoonEditDashMagick = amount
	trait.ExtractValues = trait.ExtractValues or {}
	trait.StatLines = trait.StatLines or {}

	local extract = { Key = 'BoonEditDashMagick', ExtractAs = 'TooltipDashMagick' }
	local placed = false
	for i, entry in ipairs(trait.ExtractValues) do
		if type(entry) == 'table' and entry.Key == 'ReportedManaReservationCost' then
			trait.ExtractValues[i] = extract
			placed = true
		end
	end
	if not placed then table.insert(trait.ExtractValues, extract) end

	placed = false
	for i, line in ipairs(trait.StatLines) do
		if line == 'BlinkTrailReserveManaStatDisplay2' then
			trait.StatLines[i] = MORE_DASH_COST_STAT[kind]
			placed = true
		end
	end
	if not placed then table.insert(trait.StatLines, MORE_DASH_COST_STAT[kind]) end
end


local function more_dash_define(copy)
	local sourceName = more_dash_source(copy)
	local source = game.TraitData[sourceName]
	if not source then return false end

	local trait = game.DeepCopyTable(source)
	more_dash_rename(trait, sourceName, copy.Name, {})
	trait.Name = copy.Name
	trait.Icon = source.Icon
	game.ProcessDataInheritance(trait, game.TraitData)

	if type(trait.GameStateRequirements) == 'table' then
		for _, requirement in ipairs(trait.GameStateRequirements) do
			if type(requirement) == 'table' and requirement.FunctionName == MORE_DASH_ONE_ONLY then
				requirement.FunctionName = _PLUGIN.guid .. '.SWuMoreDashLimit'
			end
		end
	end

	local override = MORE_DASH_OVERRIDES[copy.Name]
	local rework = more_dash_rework_on()
	if override and (MORE_DASH_SUPPORT[copy.Name] or rework) then override(trait, mod.tuning.MoreDashBoons) end
	local action = trait[MORE_DASH_ON_SPRINT]
	if rework and MORE_DASH_ACTIONS[copy.Name] and type(action) == 'table' then
		action.FunctionName = _PLUGIN.guid .. '.' .. MORE_DASH_ACTIONS[copy.Name]
	end
	if rework and (more_dash_reserves(trait) or more_dash_cost(copy.Name)) then more_dash_magick_cost(trait, copy.Name) end
	game.TraitData[copy.Name] = trait

	local requirements = game.TraitRequirements and game.TraitRequirements[sourceName]
	if requirements and not game.TraitRequirements[copy.Name] then
		game.TraitRequirements[copy.Name] = game.DeepCopyTable(requirements)
	end
	return true
end


function more_dash_define_missing()
	if not boon_edit_mod_present(MORE_DASH_GUID) then return end
	for _, copy in ipairs(MORE_DASH_COPIES) do
		if not game.TraitData[copy.Name] then more_dash_define(copy) end
	end
end


once('MoreDashBoonsDefineBeforeLoad', function()
	modutil.mod.Path.Wrap('DoPatches', function(base, ...)
		more_dash_define_missing()
		return base(...)
	end)
end)


local function more_dash_list(list, traitName, wanted)
	if type(list) ~= 'table' then return end
	local at = nil
	for i, name in ipairs(list) do
		if name == traitName then
			at = i
			break
		end
	end
	if wanted and not at then
		table.insert(list, traitName)
	elseif not wanted and at then
		table.remove(list, at)
	end
end


local function more_dash_pool(traitName, lootName, wanted)
	local loot = game.LootData[lootName]
	if loot then
		loot.Traits = loot.Traits or {}
		more_dash_list(loot.Traits, traitName, wanted)
		if loot.TraitIndex then loot.TraitIndex[traitName] = wanted or nil end
	end

	local info = game.ScreenData and game.ScreenData.BoonInfo
	if not info then return end
	local dictionary = info.TraitDictionary and info.TraitDictionary[lootName]
	if dictionary then dictionary[traitName] = wanted or nil end
	local order = info.TraitSortOrder and info.TraitSortOrder[lootName]
	if order then more_dash_list(order, traitName, wanted) end
end


local function more_dash_strip(traitName, wanted)
	mod.MoreDashStripped = mod.MoreDashStripped or {}
	local stripped = mod.MoreDashStripped[traitName] or {}
	mod.MoreDashStripped[traitName] = stripped

	if wanted then
		for lootName, loot in pairs(game.LootData or {}) do
			if type(loot) == 'table' and type(loot.Traits) == 'table' and game.Contains(loot.Traits, traitName) then
				stripped[lootName] = true
				more_dash_pool(traitName, lootName, false)
			end
		end
	else
		for lootName in pairs(stripped) do
			more_dash_pool(traitName, lootName, true)
		end
		mod.MoreDashStripped[traitName] = nil
	end
end


local function more_dash_alias(wanted)
	local added = mod.MoreDashAliases or setmetatable({}, { __mode = 'k' })
	mod.MoreDashAliases = added

	if not wanted then
		for list, ids in pairs(added) do
			for id in pairs(ids) do more_dash_list(list, id, false) end
		end
		mod.MoreDashAliases = nil
		return
	end

	local swaps, own = {}, {}
	for _, copy in ipairs(MORE_DASH_COPIES) do
		swaps[more_dash_source(copy)] = copy.Name
		own[copy.Name] = true
	end

	local seen = {}
	local function walk(value, depth)
		if type(value) ~= 'table' or seen[value] or depth > 4 then return end
		seen[value] = true

		local adds = {}
		for _, name in ipairs(value) do
			if type(name) == 'string' and swaps[name] then table.insert(adds, swaps[name]) end
		end
		for _, name in ipairs(adds) do
			if not game.Contains(value, name) then
				table.insert(value, name)
				added[value] = added[value] or {}
				added[value][name] = true
			end
		end

		for _, field in pairs(value) do
			if type(field) == 'table' then walk(field, depth + 1) end
		end
	end

	for traitName, requirements in pairs(game.TraitRequirements or {}) do
		if not own[traitName] then walk(requirements, 1) end
	end
	walk(game.LinkedTraitData, 0)
end


MORE_DASH_SAVOR = 'DoubleBloodDropBoon'
MORE_DASH_SAVOR_STAT = 'AresIncreasesMoveStrikeSpeedDisplay'


function more_dash_savor_cap_on()
	return mod.tuning.MoreDashBoons.SavorSpeedCap == true
end


function more_dash_savor_stat()
	local wanted = more_dash_savor_cap_on()
	local savor = game.TraitData[MORE_DASH_SAVOR]
	if savor then more_dash_list(savor.StatLines, MORE_DASH_SAVOR_STAT, wanted) end

	local hero = game.CurrentRun and game.CurrentRun.Hero
	for _, trait in ipairs(hero and hero.Traits or {}) do
		if trait.Name == MORE_DASH_SAVOR then more_dash_list(trait.StatLines, MORE_DASH_SAVOR_STAT, wanted) end
	end
end


once('MoreDashBoonsSavorSpeedCap', function()
	modutil.mod.Path.Wrap('UpdateBloodDropSpeed', function(base, ...)
		if not boon_edit_mod_present(MORE_DASH_GUID) or more_dash_savor_cap_on() then return base(...) end

		local hasTrait = game.HeroHasTrait
		game.HeroHasTrait = function(name, ...)
			if name == MORE_DASH_SAVOR then return false end
			return hasTrait(name, ...)
		end
		local ok, err = pcall(base, ...)
		game.HeroHasTrait = hasTrait
		if not ok then error(err, 0) end
	end)
end)


function more_dash_sync()
	if not boon_edit_mod_present(MORE_DASH_GUID) then return end

	game.SWuMoreDashBoons = game.SWuMoreDashBoons or {}
	game.SWuMoreDashBoons[_PLUGIN.guid] = more_dash_on()
	local wanted = more_dash_live()

	for _, copy in ipairs(MORE_DASH_COPIES) do
		local defined = more_dash_define(copy)
		local lootName = copy.God .. 'Upgrade'
		more_dash_pool(copy.Name, lootName, wanted and defined)
		more_dash_strip(more_dash_source(copy), wanted and defined)
	end
	more_dash_alias(wanted)
	more_dash_savor_stat()
	more_dash_magick_held()
	more_dash_flutter_held()
	more_dash_glow_cleanup()
	more_dash_blind_cost()
	more_dash_trail_hook()
end


function more_dash_shown(traitList)
	if type(traitList) ~= 'table' then return traitList end
	local hidden = {}
	if boon_edit_mod_present(MORE_DASH_GUID) then
		local live = more_dash_live()
		for _, copy in ipairs(MORE_DASH_COPIES) do
			hidden[live and more_dash_source(copy) or copy.Name] = true
		end
	end

	local shown, seen = {}, {}
	for _, name in ipairs(traitList) do
		if not hidden[name] and not seen[name] and game.TraitData[name] then
			seen[name] = true
			table.insert(shown, name)
		end
	end
	return shown
end


once('MoreDashBoonsRequirementList', function()
	modutil.mod.Path.Wrap('CreateTraitRequirementList', function(base, screen, headerTextArgs, traitList, startY, metRequirement)
		if type(traitList) ~= 'table' then return base(screen, headerTextArgs, traitList, startY, metRequirement) end
		if metRequirement == nil then
			for _, name in ipairs(traitList) do
				if game.HeroHasTrait(name) then metRequirement = true end
			end
		end
		local shown = more_dash_shown(traitList)
		if #shown == 0 then return startY end
		return base(screen, headerTextArgs, shown, startY, metRequirement)
	end)
end)


local function more_dash_self_spark(victim, triggerArgs)
	local hero = game.CurrentRun and game.CurrentRun.Hero
	return hero ~= nil and victim == hero and type(triggerArgs) == 'table' and triggerArgs.SourceProjectile == 'BlinkTrailZeusSpark'
end

once('MoreDashBoonsSelfSpark', function()
	modutil.mod.Path.Wrap('CheckImpactReaction', function(base, attackerWeaponData, sourceProjectileData, victim, triggerArgs)
		if more_dash_self_spark(victim, triggerArgs) then
			triggerArgs.SourceProjectile = 'ProjectileZeusSpark'
		end
		return base(attackerWeaponData, sourceProjectileData, victim, triggerArgs)
	end)

	modutil.mod.Path.Wrap('DamageHero', function(base, victim, triggerArgs)
		if more_dash_self_spark(victim, triggerArgs) then
			triggerArgs.SourceProjectile = 'ProjectileZeusSpark'
			triggerArgs.SkipOnDamagedPowers = true
			triggerArgs.DamageAmount = 0
		end
		return base(victim, triggerArgs)
	end)
end)


function more_dash_cap(hero)
	local tuning = mod.tuning.MoreDashBoons
	for _, trait in ipairs(hero.Traits or {}) do
		local name = trait.Name
		if type(name) == 'string' and name:find('FamilyTrade', 1, true) and name:sub(-4) == 'Boon' then
			return tuning.FamilyTradeMaxHeld
		end
	end
	return tuning.MaxHeld
end


local moreDashNames = nil

function more_dash_is_blink(trait)
	if type(trait) ~= 'table' then return false end
	if trait[MORE_DASH_ON_SPRINT] then return true end
	if not moreDashNames then
		moreDashNames = {}
		for _, copy in ipairs(MORE_DASH_COPIES) do
			moreDashNames[copy.Name] = true
			moreDashNames[more_dash_source(copy)] = true
		end
	end
	return moreDashNames[trait.Name] == true
end


function mod.SWuMoreDashLimit(source)
	local hero = game.CurrentRun and game.CurrentRun.Hero
	if not hero then return true end
	local held, seen = 0, {}
	for _, trait in ipairs(hero.Traits or {}) do
		local name = trait.Name
		if more_dash_is_blink(trait) and not seen[name] and not (source and name == source.Name) then
			seen[name] = true
			held = held + 1
		end
	end
	return held < more_dash_cap(hero)
end


once('MoreDashBoonsLimit', function()
	modutil.mod.Path.Wrap('IsTraitEligible', function(base, traitData, args)
		if boon_edit_mod_present(MORE_DASH_GUID) and more_dash_live() and more_dash_is_blink(traitData)
			and not mod.SWuMoreDashLimit(traitData) then
			return false
		end
		return base(traitData, args)
	end)
end)


function more_dash_trail_hook()
	if game.SWuMoreDashTrailHooked then return end
	game.SWuMoreDashTrailHooked = true
	modutil.mod.Path.Wrap('StartBlinkTrailPresentation', function(base, ...)
		return more_dash_trails(base, ...)
	end)
end


local function more_dash_copy_field(value)
	if type(value) == 'table' then return game.DeepCopyTable(value) end
	return value
end


function more_dash_magick_held()
	local hero = game.CurrentRun and game.CurrentRun.Hero
	if not hero then return end
	for _, copy in ipairs(MORE_DASH_COPIES) do
		local data = game.TraitData[copy.Name]
		if data and (more_dash_priming(copy.Name) or more_dash_cost(copy.Name)) then
			local held = false
			for _, trait in ipairs(hero.Traits or {}) do
				if trait.Name == copy.Name then
					held = true
					trait.SetupFunction = more_dash_copy_field(data.SetupFunction)
					trait.StatLines = more_dash_copy_field(data.StatLines)
					trait.ExtractValues = more_dash_copy_field(data.ExtractValues)
					trait.BoonEditDashMagick = data.BoonEditDashMagick
					local action, base = trait[MORE_DASH_ON_SPRINT], data[MORE_DASH_ON_SPRINT]
					if type(action) == 'table' and type(base) == 'table' then action.FunctionName = base.FunctionName end
				end
			end
			local reserved = hero.ReserveManaSources and hero.ReserveManaSources[copy.Name]
			if reserved and not data.SetupFunction then
				game.UnreserveMana(copy.Name)
			elseif held and not reserved and more_dash_reserves(data) then
				game.TraitReserveMana(hero, data.SetupFunction.Args)
			end
		end
	end
end


local function more_dash_foes()
	for _, enemy in pairs(game.ActiveEnemies or {}) do
		if type(enemy) == 'table' and not enemy.IsDead and not boon_ignores(enemy) and not is_spared_ally(enemy) then
			return true
		end
	end
	return false
end


local function more_dash_mana_cost(amount)
	local hero = game.CurrentRun.Hero
	local weapon = game.GetWeaponData(hero, 'WeaponSprint') or { Name = 'WeaponSprint' }
	return game.GetManaCost(weapon, false, { ManaCostOverride = amount, TraitSource = true }) or amount
end


local function more_dash_in_fight()
	local hero = game.CurrentRun and game.CurrentRun.Hero
	if not hero or hero.IsDead then return false end
	return more_dash_rework() and more_dash_foes()
end


local function more_dash_sprint_tick(traitName)
	local _, _, amount = more_dash_cost(traitName)
	return more_dash_mana_cost(amount) * mod.tuning.MoreDashBoons.DashMagickCost.Interval
end


function more_dash_sprint_broke(traitName)
	if not more_dash_in_fight() then return false end
	return (game.CurrentRun.Hero.Mana or 0) < more_dash_sprint_tick(traitName)
end


function more_dash_sprint_meter(traitName)
	return { Trait = traitName, Owed = 0, Last = game._worldTime }
end


function more_dash_sprint_pay(meter)
	local now = game._worldTime
	local elapsed = math.max(0, now - meter.Last)
	meter.Last = now
	local sprinting = game.SessionMapState and game.SessionMapState.SprintActive
	if not sprinting or not more_dash_in_fight() then return true end

	local _, _, rate = more_dash_cost(meter.Trait)
	meter.Owed = meter.Owed + more_dash_mana_cost(rate) * elapsed
	local spend = math.floor(meter.Owed)
	if spend <= 0 then return true end
	local hero = game.CurrentRun.Hero
	if (hero.Mana or 0) < spend then return false end
	meter.Owed = meter.Owed - spend
	game.ManaDelta(-spend)
	return true
end


function more_dash_pay(traitName)
	if not more_dash_in_fight() then return true end
	local _, _, amount = more_dash_cost(traitName)
	local price = more_dash_mana_cost(amount)
	if price <= 0 then return true end
	local hero = game.CurrentRun.Hero
	if (hero.Mana or 0) < price then return false end
	game.ManaDelta(-price)
	return true
end


local function more_dash_pay_dash(traitName, fight)
	if not fight then return true end
	local kind = more_dash_cost(traitName)
	if kind == 'PerDash' then return more_dash_pay(traitName) end
	if kind == 'SprintPerSecond' then return not more_dash_sprint_broke(traitName) end
	return true
end


function more_dash_trails(base, ...)
	if not more_dash_live() or game.MapState.BabyPolymorph then return base(...) end
	local hero = game.CurrentRun.Hero
	local fight = more_dash_in_fight()
	local actions, skipped = {}, false
	for _, trait in ipairs(hero.Traits or {}) do
		local action = trait[MORE_DASH_ON_SPRINT]
		if action then
			if more_dash_pay_dash(trait.Name, fight) then
				table.insert(actions, action)
			else
				skipped = true
			end
		end
	end
	if #actions == 0 and skipped then return end
	if not skipped and #actions < 2 then return base(...) end

	for i, data in ipairs(actions) do
		if i == 1 then
			game.thread(game.CallFunctionName, data.FunctionName, data.FunctionArgs)
		else
			local trails = game.MapState.BlinkDropTrail
			game.MapState.BlinkDropTrail = nil
			game.thread(game.CallFunctionName, data.FunctionName, data.FunctionArgs)
			local own = game.MapState.BlinkDropTrail
			game.MapState.BlinkDropTrail = trails or {}
			for id, ids in pairs(own or {}) do game.MapState.BlinkDropTrail[id] = ids end
		end
	end
end


MORE_DASH_GLOWS = { 'BlinkTrailAphroditeProjectileGlow', 'BlinkTrailAphroditeTarget', 'BlinkTrailAphroditeTargetFast' }


function more_dash_glow_cleanup()
	local zerp = game[MORE_DASH_GUID]
	if type(zerp) ~= 'table' then return end
	local base = zerp.CreateAphroditeProjectile
	if type(base) ~= 'function' or base == zerp.SWuGlowCleanup then return end

	zerp.SWuGlowCleanup = function(id, functionArgs, blinkId)
		base(id, functionArgs, blinkId)
		if blinkId then
			game.StopAnimation({ Names = MORE_DASH_GLOWS, DestinationId = blinkId, PreventChain = true })
		end
	end
	zerp.CreateAphroditeProjectile = zerp.SWuGlowCleanup
end


MORE_DASH_METER = {
	SWuFlameBlinkBoon = { 'BlinkTrailProjectileHestia', 'BlinkTrailProjectileFireHestia', 'SWuFlameBlinkBall', 'SWuFlameBlinkFire' },
	SWuFlutterBlinkBoon = { 'BlinkTrailProjectileAphrodite' },
	SWuThunderBlinkBoon = { 'BlinkTrailZeusSpark' },
	SWuCrystalBlinkBoon = { 'BlinkTrailDemeterProjectile', 'BlinkTrailDemeterProjectileTracking' },
	SWuSwornBlinkBoon = { 'BlinkTrailProjectileHeraOmega', 'SWuSwornBlinkRift' },
	SWuBloodyBlinkBoon = { 'BlinkTrailProjectileAres' },
	SWuWaveBlinkBoon = { 'PoseidonBlinkWave' },
	SWuBlindingBlinkBoon = { 'BlinkTrailProjectileApollo' },
	SWuVolcanicBlinkBoon = { 'HephMineBlast', 'SWuVolcanicBlinkBlast' },
}


function more_dash_projectile_copies()
	local tuning = mod.tuning.MoreDashBoons
	return {
		{ Name = tuning.SwornRift, InheritFrom = tuning.SwornRiftBase },
		{ Name = tuning.VolcanicBlast, InheritFrom = tuning.VolcanicBlastBase },
		{ Name = tuning.FlameBlinkBall, InheritFrom = tuning.FlameBlinkBallBase, EnemyFile = true },
		{ Name = tuning.FlameBlinkFire, InheritFrom = tuning.FlameBlinkFireBase, EnemyFile = true },
	}
end


local function more_dash_alias_in(node, original, copy, depth, seen)
	if type(node) ~= 'table' or depth > 6 or seen[node] then return end
	seen[node] = true

	local list = rawget(node, 'ValidProjectiles')
	if type(list) == 'table' and game.Contains(list, original) and not game.Contains(list, copy) then
		table.insert(list, copy)
		local lookup = rawget(node, 'ValidProjectilesLookup')
		if type(lookup) == 'table' then lookup[copy] = true end
	end

	for key, value in pairs(node) do
		if type(value) == 'table' and key ~= 'ValidProjectilesLookup' then
			more_dash_alias_in(value, original, copy, depth + 1, seen)
		end
	end
end


local function more_dash_meter(wanted)
	local map = game.ScreenData and game.ScreenData.RunClear and game.ScreenData.RunClear.DamageSourceMap
	if not map then return end
	game.SWuMoreDashMeterBase = game.SWuMoreDashMeterBase or {}
	local base = game.SWuMoreDashMeterBase

	for traitName, sources in pairs(MORE_DASH_METER) do
		for _, source in ipairs(sources) do
			if base[source] == nil then base[source] = map[source] or false end
			if wanted and game.TraitData[traitName] then
				map[source] = traitName
			else
				map[source] = base[source] or nil
			end
		end
	end
end


function more_dash_projectiles()
	if not boon_edit_mod_present(MORE_DASH_GUID) then return end

	local hero = game.CurrentRun and game.CurrentRun.Hero
	for _, copy in ipairs(more_dash_projectile_copies()) do
		local original, name = copy.InheritFrom, copy.Name
		if game.ProjectileData[original] and not game.ProjectileData[name] then
			game.ProjectileData[name] = game.DeepCopyTable(game.ProjectileData[original])
		end
		if game.ProjectileData[name] then game.ProjectileData[name].Name = name end

		for _, set in pairs(game.WeaponSets or {}) do
			if type(set) == 'table' and game.Contains(set, original) and not game.Contains(set, name) then
				table.insert(set, name)
			end
		end

		local seen = {}
		for _, trait in pairs(game.TraitData or {}) do more_dash_alias_in(trait, original, name, 0, seen) end
		for _, trait in ipairs(hero and hero.Traits or {}) do more_dash_alias_in(trait, original, name, 0, seen) end
	end

	more_dash_meter(more_dash_live())
end


function more_dash_ripple(name)
	local tuning = mod.tuning.MoreDashBoons
	return (name == tuning.WaveProjectile or name == tuning.FlutterProjectile)
		and more_dash_live()
end


local function more_dash_sworn(args, tuning, from, to)
	local hero = game.CurrentRun and game.CurrentRun.Hero
	if not hero then return end

	local origin = game.SpawnObstacle({ Name = 'InvisibleTarget', Group = 'Scripting', LocationX = from.X, LocationY = from.Y })
	local anchor = game.SpawnObstacle({ Name = 'InvisibleTarget', Group = 'Scripting',
		LocationX = (from.X + to.X) / 2, LocationY = (from.Y + to.Y) / 2 })
	local angle = game.GetAngleBetween({ Id = origin, DestinationId = hero.ObjectId })
	game.Destroy({ Id = origin })

	game.CreateProjectileFromUnit({
		Name = tuning.SwornRift,
		Id = hero.ObjectId,
		DestinationId = anchor,
		FireFromTarget = true,
		Angle = angle,
		DamageMultiplier = args.DamageMultiplier,
		DataProperties = { StartDelay = tuning.SwornStartDelay },
	})
	game.thread(game.DestroyOnDelay, { anchor }, tuning.SwornAnchorLife)
end


local function more_dash_base_ratio(from, to, property)
	local a = game.GetBaseDataValue({ Type = 'Projectile', Name = from, Property = property })
	local b = game.GetBaseDataValue({ Type = 'Projectile', Name = to, Property = property })
	if type(a) ~= 'number' or type(b) ~= 'number' or a <= 0 or b <= 0 then return 1 end
	return a / b
end


local function more_dash_mine_blast(args, tuning)
	local hero = game.CurrentRun and game.CurrentRun.Hero
	if not hero or not args.FireFromId then return nil end
	local id = game.CreateProjectileFromUnit({
		Name = tuning.VolcanicBlast,
		Id = hero.ObjectId,
		DestinationId = args.FireFromId,
		FireFromTarget = true,
		DamageMultiplier = (args.DamageMultiplier or 1) * more_dash_base_ratio(tuning.VolcanicMine, tuning.VolcanicBlast, 'Damage'),
		BlastRadiusModifier = game.GetTotalHeroTraitValue('MassiveAttackSizeModifier', { IsMultiplier = true }),
	})
end


function mod.SWuVolcanicMineStun(enemy)
	if not more_dash_reworked('SWuVolcanicBlinkBoon') then return end
	if not enemy or not enemy.ObjectId or enemy.IsDead or boon_ignores(enemy) then return end

	local hero = game.CurrentRun and game.CurrentRun.Hero
	if not hero then return end
	local stun = mod.tuning.MoreDashBoons.VolcanicStun
	game.ApplyEffect({
		DestinationId = enemy.ObjectId,
		Id = hero.ObjectId,
		EffectName = stun.EffectName,
		DataProperties = {
			Duration = stun.Duration,
			DisableMove = true,
			DisableRotate = true,
			DisableAttack = true,
			Active = true,
			CanAffectInvulnerable = false,
			Cancelable = true,
		},
	})
end


local function more_dash_aim_spark(args, tuning)
	local best, bestDistance = nil, nil
	local ids = game.GetClosestIds({
		Id = args.FireFromId,
		DestinationName = 'EnemyTeam',
		Distance = tuning.ThunderSeekRange,
		IgnoreInvulnerable = true,
		IgnoreHomingIneligible = true,
	})
	for _, id in ipairs(ids or {}) do
		local enemy = game.ActiveEnemies[id]
		if enemy and not enemy.IsDead and not boon_ignores(enemy) and not is_spared_ally(enemy) then
			local distance = game.GetDistance({ Id = args.FireFromId, DestinationId = id })
			if distance and (not bestDistance or distance < bestDistance) then
				best, bestDistance = id, distance
			end
		end
	end
	if not best then return end
	args.DestinationId = best
	args.FireFromTarget = true
	args.FireFromId = nil
	args.Angle = nil
end


local function more_dash_flat_pool(args, tuning)
	args.DataProperties = args.DataProperties or {}
	local damage = args.DataProperties.DamagePerConsecutiveHit
	if type(damage) ~= 'number' then damage = 1 end
	args.DataProperties.Damage = damage * tuning.FlameBlinkPoolDamage
	args.DataProperties.DamagePerConsecutiveHit = 0
end


once('MoreDashBoonsProjectiles', function()
	modutil.mod.Path.Wrap('CreateProjectileFromUnit', function(base, args)
		local seen = game.SWuMoreDashSeen or setmetatable({}, { __mode = 'k' })
		game.SWuMoreDashSeen = seen
		if type(args) ~= 'table' or seen[args] then return base(args) end
		seen[args] = true

		local tuning = mod.tuning.MoreDashBoons
		if args.Name == tuning.SwornProjectile and more_dash_reworked('SWuSwornBlinkBoon') then return nil end
		if args.Name == tuning.ThunderSpark and args.FireFromId and not args.DestinationId and more_dash_rework() then
			more_dash_aim_spark(args, tuning)
		end

		if args.Name == tuning.FlameBlinkFireBase and more_dash_holds('SWuFlameBlinkBoon') then
			args.Name = tuning.FlameBlinkFire
		end
		if args.Name == tuning.FlameBlinkFire and more_dash_reworked('SWuFlameBlinkBoon') then
			more_dash_flat_pool(args, tuning)
		end

		if args.Name == tuning.VolcanicMine and more_dash_reworked('SWuVolcanicBlinkBoon') then
			return more_dash_mine_blast(args, tuning)
		end
		return base(args)
	end)
end)


local function more_dash_wave(args, tuning)
	local hero = game.CurrentRun and game.CurrentRun.Hero
	if not hero or hero.IsDead then return end
	local name = args.ProjectileName or tuning.WaveProjectile
	local facing = game.GetAngle({ Id = hero.ObjectId }) or 0
	local range = game.GetBaseDataValue({ Type = 'Projectile', Name = name, Property = 'Range' })
	local properties = type(range) == 'number' and { Range = range * tuning.WaveRange } or nil

	for _, offset in ipairs({ -tuning.WaveSpread, tuning.WaveSpread }) do
		game.CreateProjectileFromUnit({
			Name = name,
			Id = hero.ObjectId,
			Angle = facing + offset,
			FireFromTarget = true,
			DamageMultiplier = args.DamageMultiplier,
			ProjectileCap = tuning.WaveCap,
			DataProperties = properties,
		})
	end
end


function mod.SWuWaveBlink(args)
	if not more_dash_rework() then
		return game.CallFunctionName(MORE_DASH_GUID .. '.StartPoseidonBlink', args)
	end

	local tuning = mod.tuning.MoreDashBoons
	more_dash_wave(args, tuning)

	local state = game.MapState
	if not state or state.SWuWaveBlinkActive then return end
	state.SWuWaveBlinkActive = true

	local grace = game._worldTime + tuning.WaveGrace
	local meter = more_dash_sprint_meter('SWuWaveBlinkBoon')
	while game.MapState == state and more_dash_rework() do
		game.wait(tuning.WaveInterval, game.RoomThreadName)
		local sprinting = game.SessionMapState and game.SessionMapState.SprintActive
		if not sprinting and game._worldTime > grace then break end
		if not more_dash_sprint_pay(meter) then break end
		more_dash_wave(args, tuning)
	end
	state.SWuWaveBlinkActive = nil
end


function mod.SWuSwornBlink(args)
	local zerp = MORE_DASH_GUID .. '.StartHeraBlink'
	if not more_dash_rework() then
		return game.CallFunctionName(zerp, args)
	end
	game.thread(game.CallFunctionName, zerp, args)

	local hero = game.CurrentRun and game.CurrentRun.Hero
	local state = game.MapState
	if not hero or not state then return end
	local run = (state.SWuSwornRun or 0) + 1
	state.SWuSwornRun = run

	local tuning = mod.tuning.MoreDashBoons
	local last = game.GetLocation({ Id = hero.ObjectId })
	local delay = tuning.SwornFirstDelay

	while game.MapState == state and state.SWuSwornRun == run do
		game.wait(delay, 'BlinkTrailPresentation')
		delay = tuning.SwornInterval
		if not (game.SessionMapState and game.SessionMapState.SprintActive) then break end
		if not more_dash_reworked('SWuSwornBlinkBoon') then break end

		local here = game.GetLocation({ Id = hero.ObjectId })
		if type(here) == 'table' and here.X and type(last) == 'table' and last.X then
			local dx, dy = here.X - last.X, here.Y - last.Y
			if dx * dx + dy * dy > tuning.SwornMinMove * tuning.SwornMinMove then
				if not more_dash_pay('SWuSwornBlinkBoon') then break end
				more_dash_sworn(args, tuning, last, here)
			end
		end
		last = here
	end
end


local function more_dash_zerp(...)
	local zerp = game[MORE_DASH_GUID]
	if type(zerp) ~= 'table' then return nil end
	for _, name in ipairs({ ... }) do
		if type(zerp[name]) ~= 'function' then return nil end
	end
	return zerp
end


local function more_dash_spot(at)
	return game.SpawnObstacle({ Name = 'BlankObstacle', DestinationId = at or game.CurrentRun.Hero.ObjectId, Group = 'Standing' })
end


local function more_dash_blink_value(property)
	local value = game.GetWeaponDataValue({ Id = game.CurrentRun.Hero.ObjectId, WeaponName = 'WeaponBlink', Property = property })
	return type(value) == 'number' and value or 0
end


local function more_dash_window()
	return more_dash_blink_value('ClipRegenInterval') + more_dash_blink_value('BlinkDuration') - 0.1
end


local function more_dash_clear_trails(fade)
	if game.IsEmpty(game.MapState.BlinkDropTrail) then return end
	for id in pairs(game.MapState.BlinkDropTrail) do
		fade(id)
	end
	game.MapState.BlinkDropTrail = {}
end


local function more_dash_holding(startTime, window, meter)
	local hero = game.CurrentRun and game.CurrentRun.Hero
	if not hero or hero.IsDead then return false end
	local sprinting = game.SessionMapState and game.SessionMapState.SprintActive
	if not sprinting and game._worldTime - startTime >= window then return false end
	return more_dash_sprint_pay(meter)
end


local function more_dash_trail_out(ids, delay)
	local last = table.remove(ids)
	if last then game.thread(game.DestroyOnDelay, { last }, delay) end
	if #ids == 0 then return end
	local interval, skip = 0.16 / #ids, 1
	if interval < 0.06 then
		skip = math.ceil(0.06 / interval)
		interval = interval * skip
	end
	while #ids > 0 do
		for _ = 1, skip do
			local id = table.remove(ids, 1)
			if id then game.thread(game.DestroyOnDelay, { id }, delay) end
		end
		game.wait(interval, 'BlinkTrailPresentation')
	end
end


local MORE_DASH_HOLD_TRAIL = 12


function mod.SWuThunderBlink(args)
	local zerp = more_dash_zerp('ProjectileWithDelay', 'AnimationWithDelay')
	if not more_dash_rework() or not zerp then
		return game.CallFunctionName(MORE_DASH_GUID .. '.StartZeusBlink', args)
	end

	local hero = game.CurrentRun.Hero
	more_dash_clear_trails(function(id)
		game.SetAnimation({ Name = 'ProjectileLightningBallEnd', DestinationId = id, DataProperties = { Duration = 0.2 } })
		game.thread(game.DestroyOnDelay, { id }, 0.1)
	end)

	local initialId = more_dash_spot()
	local prevProj = more_dash_spot()
	local blinkIds = { initialId }
	local window, startTime = more_dash_window(), game._worldTime
	local meter = more_dash_sprint_meter('SWuThunderBlinkBoon')
	game.MapState.BlinkDropTrail = game.MapState.BlinkDropTrail or {}
	game.MapState.BlinkDropTrail[initialId] = blinkIds

	local dry, skippedLast = false, false
	while game.MapState.BlinkDropTrail and game.MapState.BlinkDropTrail[initialId] do
		game.wait(0.16, 'BlinkTrailPresentation')
		if not more_dash_holding(startTime, window, meter) then
			dry = game.CurrentRun.Hero.IsDead == true or (game.SessionMapState and game.SessionMapState.SprintActive) == true
			break
		end
		local distance = game.GetDistance({ Id = blinkIds[#blinkIds], DestinationId = hero.ObjectId })
		if distance > 0 then
			local targetId = more_dash_spot()
			local targetProjId = more_dash_spot()
			table.insert(blinkIds, targetId)
			local segment = { Animation = 'BlinkGhostTrail_ZeusFx', DestinationId = blinkIds[#blinkIds], Id = blinkIds[#blinkIds - 1], Stretch = true, UseZLocation = false }
			game.CreateAnimationsBetween(segment)
			game.thread(zerp.AnimationWithDelay, game.ShallowCopyTable(segment), 0.7)
			if distance > 100 or skippedLast then
				game.SetAnimation({ Name = 'BlinkLightningBall', DestinationId = prevProj })
				game.thread(zerp.ProjectileWithDelay, {
					Name = args.ProjectileName,
					Id = hero.ObjectId,
					FireFromId = prevProj,
					DamageMultiplier = args.DamageMultiplier,
					FizzleOldestProjectileCount = 7,
				}, 1)
				skippedLast = false
			else
				skippedLast = true
			end
			game.thread(game.DestroyOnDelay, { prevProj }, 1.1)
			prevProj = targetProjId
			if #blinkIds > MORE_DASH_HOLD_TRAIL then
				game.thread(game.DestroyOnDelay, { table.remove(blinkIds, 1) }, 1)
			end
		end
	end

	if dry then
		game.Destroy({ Id = prevProj })
	else
		game.wait(0.13, 'BlinkTrailPresentation')
		game.SetAnimation({ Name = 'BlinkLightningBall', DestinationId = prevProj })
		game.thread(zerp.ProjectileWithDelay, {
			Name = args.ProjectileName,
			Id = hero.ObjectId,
			FireFromId = prevProj,
			DamageMultiplier = args.DamageMultiplier,
			FizzleOldestProjectileCount = 7,
		}, 1)
		game.thread(game.DestroyOnDelay, { prevProj }, 1.1)
	end
	if game.MapState.BlinkDropTrail then game.MapState.BlinkDropTrail[initialId] = nil end
	more_dash_trail_out(blinkIds, 1)
end


function mod.SWuFlameBlink(args)
	local zerp = more_dash_zerp('PoseidonProjectileWithDelay')
	if not more_dash_rework() or not zerp then
		return game.CallFunctionName(MORE_DASH_GUID .. '.StartHestiaBlink', args)
	end

	local hero = game.CurrentRun.Hero
	more_dash_clear_trails(function(id)
		game.SetAlpha({ Id = id, Fraction = 0, Duration = 0.15 })
		game.thread(game.DestroyOnDelay, { id }, 0.15)
	end)

	local function fireball(at)
		game.SetAnimation({ Name = 'HestiaBlinkBallIn', DestinationId = at })
		game.thread(zerp.PoseidonProjectileWithDelay, {
			Name = args.ProjectileName,
			Id = hero.ObjectId,
			Angle = math.random(360),
			DamageMultiplier = args.DamageMultiplier,
			FireFromId = at,
		}, 0.4)
	end

	local initialId = more_dash_spot()
	game.thread(game.DestroyOnDelay, { initialId }, 2)
	local blinkIds = { initialId }
	local window, startTime = more_dash_window(), game._worldTime
	local meter = more_dash_sprint_meter('SWuFlameBlinkBoon')
	game.MapState.BlinkDropTrail = game.MapState.BlinkDropTrail or {}
	game.MapState.BlinkDropTrail[initialId] = blinkIds

	local dry, skippedLast = false, false
	while game.MapState.BlinkDropTrail and game.MapState.BlinkDropTrail[initialId] do
		game.wait(0.25, 'BlinkTrailPresentation')
		if not more_dash_holding(startTime, window, meter) then
			dry = game.CurrentRun.Hero.IsDead == true or (game.SessionMapState and game.SessionMapState.SprintActive) == true
			break
		end
		local distance = game.GetDistance({ Id = blinkIds[#blinkIds], DestinationId = hero.ObjectId })
		if distance > 0 then
			local targetId = more_dash_spot()
			game.thread(game.DestroyOnDelay, { targetId }, 2)
			table.insert(blinkIds, targetId)
			game.CreateAnimationsBetween({
				Animation = 'BlinkGhostTrail_HestiaFx', DestinationId = blinkIds[#blinkIds], Id = blinkIds[#blinkIds - 1],
				Stretch = true, UseZLocation = false,
			})
			if distance > 140 or distance > 40 and skippedLast then
				fireball(blinkIds[#blinkIds - 1])
				skippedLast = false
			else
				skippedLast = true
			end
			if #blinkIds > MORE_DASH_HOLD_TRAIL then table.remove(blinkIds, 1) end
		end
	end

	if not dry then
		game.wait(0.25, 'BlinkTrailPresentation')
		local finalId = more_dash_spot()
		game.thread(game.DestroyOnDelay, { finalId }, 2)
		fireball(finalId)
	end
	if game.MapState.BlinkDropTrail then game.MapState.BlinkDropTrail[initialId] = nil end
end


local function more_dash_ends(ghosts, place)
	local hero = game.CurrentRun and game.CurrentRun.Hero
	if not hero or hero.IsDead then return end
	more_dash_clear_trails(function(id)
		game.thread(game.DestroyOnDelay, { id }, 0.1)
	end)

	local startId = more_dash_spot()
	local trail = { startId }
	game.MapState.BlinkDropTrail = game.MapState.BlinkDropTrail or {}
	game.MapState.BlinkDropTrail[startId] = trail
	place(startId)

	game.wait(more_dash_blink_value('BlinkDuration') + more_dash_blink_value('ChargeTime'), 'BlinkTrailPresentation')
	while game.MapState.BlinkDropTrail and game.MapState.BlinkDropTrail[startId] and not hero.IsDead
		and game.SessionMapState and game.SessionMapState.SprintActive do
		game.wait(0.05, 'BlinkTrailPresentation')
	end
	local live = game.MapState.BlinkDropTrail and game.MapState.BlinkDropTrail[startId]
	if game.MapState.BlinkDropTrail then game.MapState.BlinkDropTrail[startId] = nil end
	if not live or hero.IsDead then
		game.thread(game.DestroyOnDelay, { startId }, 0.1)
		return
	end

	local endId = more_dash_spot()
	for _, name in ipairs(ghosts) do
		game.CreateAnimationsBetween({ Animation = name, DestinationId = endId, Id = startId, Stretch = true, UseZLocation = false })
	end
	place(endId, startId)
	game.thread(game.DestroyOnDelay, { startId, endId }, 1)
end


function mod.SWuFlutterTrail(args)
	local zerp = more_dash_zerp('CreateAphroditeProjectile')
	if not more_dash_rework() or not zerp then
		return game.CallFunctionName(MORE_DASH_GUID .. '.StartAphroditeBlink', args)
	end

	more_dash_ends({ 'BlinkGhostTrail_AphroditeFx', 'BlinkGhostTrail_AphroditeFxC', 'BlinkGhostTrail_AphroditeFxC_Back' }, function(anchor, from)
		if from and game.GetDistance({ Id = from, DestinationId = anchor }) <= 100 then return end
		local target = more_dash_spot(anchor)
		local origin = more_dash_spot(anchor)
		game.SetAnimation({ Name = 'BlinkTrailAphroditeTarget', DestinationId = target })
		game.thread(game.DestroyOnDelay, { target }, 1.35)
		game.thread(zerp.CreateAphroditeProjectile, origin, args, target)
	end)
end


function mod.SWuCrystalTrail(args)
	local zerp = more_dash_zerp('DemeterProjectileWithDelay')
	if not more_dash_rework() or not zerp then
		return game.CallFunctionName(MORE_DASH_GUID .. '.StartDemeterBlink', args)
	end

	local hero = game.CurrentRun.Hero
	local count = 0
	local function crystal()
		count = count + 1
		return count % 2 == 1 and more_dash_pay('SWuCrystalBlinkBoon')
	end

	more_dash_clear_trails(function() end)
	local initialId = more_dash_spot()
	local blinkIds = { initialId }
	local window, startTime = more_dash_window(), game._worldTime
	game.MapState.BlinkDropTrail = game.MapState.BlinkDropTrail or {}
	game.MapState.BlinkDropTrail[initialId] = blinkIds

	local linkKey = MORE_DASH_GUID .. 'SWuCrystalLink'
	local turrets = MORE_DASH_GUID .. 'DemeterTurretMap'
	local function unlink()
		local link = game.MapState[linkKey]
		if not link then return end
		game.MapState[linkKey] = nil
		game.ExpireProjectiles({ ProjectileIds = { link.Id } })
		game.thread(game.DestroyOnDelay, { link.Unit }, 1)
	end
	local function link(atId)
		local current = game.MapState[linkKey]
		if current then
			game.Teleport({ Id = current.Unit, DestinationId = atId })
			current.Owner, current.At = initialId, atId
			return
		end
		local unitId = game.SpawnUnit({ Name = 'DummyOlympusTarget', Group = 'Standing', DestinationId = atId, DataProperties = { CollideWithUnits = false } })
		game.SetUnitProperty({ DestinationId = unitId, Property = 'CollideWithUnits', Value = false })
		local projId = game.CreateProjectileFromUnit({
			Name = args.ProjectileName,
			Id = hero.ObjectId,
			DestinationId = unitId,
			DamageMultiplier = args.DamageMultiplier,
			DataProperties = { TotalFuse = 600 },
		})
		game.MapState[turrets] = game.MapState[turrets] or {}
		game.MapState[turrets][projId] = unitId
		game.MapState[linkKey] = { Id = projId, Unit = unitId, Owner = initialId, At = atId }
	end
	local function linked()
		local link = game.MapState[linkKey]
		return link and link.Owner == initialId and link
	end

	local life, fade = 3.4, 0.3
	local alive, placed, beams, born = {}, {}, {}, {}
	local function despawn(id)
		game.wait(life - fade)
		alive[id] = nil
		if beams[id] then game.ExpireProjectiles({ ProjectileIds = beams[id] }) end
		beams[id] = nil
		local current = game.MapState[linkKey]
		if current and current.At == id then unlink() end
		game.SetAlpha({ Id = id, Fraction = 0.0, Duration = fade })
		game.wait(fade)
		game.Destroy({ Id = id })
	end
	local function fire(fromId, toId, angle, range)
		game.wait(0.4)
		if not alive[fromId] or not alive[toId] then return end
		local remaining = born[toId] + life - fade - game._worldTime
		if remaining <= 0.1 then return end
		local tagId = more_dash_spot(fromId)
		local projId = game.CreateProjectileFromUnit({
			Name = args.ProjectileName,
			Id = hero.ObjectId,
			Angle = angle,
			DamageMultiplier = args.DamageMultiplier,
			FireFromId = fromId,
			DataProperties = { Range = range, MaxAdjustRate = 0, AttachToOwner = false, TotalFuse = remaining },
		})
		game.MapState[turrets] = game.MapState[turrets] or {}
		game.MapState[turrets][projId] = tagId
		for _, id in ipairs({ fromId, toId }) do
			beams[id] = beams[id] or {}
			table.insert(beams[id], projId)
		end
	end

	local anchorId
	local function place(atId)
		alive[atId], placed[atId], born[atId] = true, true, game._worldTime
		game.SetAnimation({ Name = 'BlinkTrailDemeterTurret', DestinationId = atId })
		game.thread(despawn, atId)
		if anchorId and alive[anchorId] then
			local angle = game.GetAngleBetween({ DestinationId = atId, Id = anchorId })
			local range = game.GetDistance({ Id = anchorId, DestinationId = atId })
			game.thread(fire, atId, anchorId, (180 + angle) % 360, range)
		end
		anchorId = atId
	end

	if crystal() then
		place(initialId)
		link(initialId)
	end

	local skippedLast = false
	local function trailing()
		if hero.IsDead then return false end
		if game._worldTime - startTime < window then return true end
		return game.SessionMapState and game.SessionMapState.SprintActive
	end
	while game.MapState.BlinkDropTrail and game.MapState.BlinkDropTrail[initialId] and trailing() do
		game.wait(0.2, 'BlinkTrailPresentation')
		local distance = game.GetDistance({ Id = blinkIds[#blinkIds], DestinationId = hero.ObjectId })
		if distance > 140 or distance > 40 and skippedLast then
			local targetId = more_dash_spot()
			local prevId = blinkIds[#blinkIds]
			table.insert(blinkIds, targetId)
			if not placed[prevId] then
				game.thread(game.DestroyOnDelay, { prevId }, 3.4)
			end
			if crystal() then
				place(targetId)
				link(targetId)
			end
			skippedLast = false
		else
			skippedLast = true
		end
	end

	local lastId = blinkIds[#blinkIds]
	if not placed[lastId] then game.thread(game.DestroyOnDelay, { lastId }, 3.4) end
	if game.MapState.BlinkDropTrail and game.MapState.BlinkDropTrail[initialId] then
		local endId = more_dash_spot()
		if more_dash_pay('SWuCrystalBlinkBoon') then
			place(endId)
		else
			game.Destroy({ Id = endId })
		end
		if linked() then unlink() end
	end

	if game.MapState.BlinkDropTrail then game.MapState.BlinkDropTrail[initialId] = nil end
end


function mod.SWuVolcanicTrail(args)
	local zerp = more_dash_zerp('CreateMine')
	if not more_dash_rework() or not zerp then
		return game.CallFunctionName(MORE_DASH_GUID .. '.StartHephBlink', args)
	end

	local key = MORE_DASH_GUID .. 'HephMineUnitList'
	more_dash_ends({ 'BlinkGhostTrail_HephFx', 'BlinkGhostTrailSpark_HephFx' }, function(anchor)
		game.MapState[key] = game.MapState[key] or {}
		if game.GetClosest({ Id = anchor, DestinationIds = game.MapState[key], Distance = 160, ScaleY = 0.5 }) ~= 0 then return end
		game.thread(zerp.CreateMine, 0.2, more_dash_spot(anchor), args)
	end)
end


function more_dash_blind_ready()
	if not more_dash_in_fight() then return true end
	local _, _, amount = more_dash_cost('SWuBlindingBlinkBoon')
	return (game.CurrentRun.Hero.Mana or 0) >= more_dash_mana_cost(amount)
end


function more_dash_blind_cost()
	local zerp = game[MORE_DASH_GUID]
	if type(zerp) ~= 'table' then return end
	local base = zerp.CheckSuperBlindApply
	if type(base) ~= 'function' or base == zerp.SWuBlindCost then return end

	zerp.SWuBlindCost = function(enemy, functionArgs, triggerArgs)
		if not enemy or not enemy.ObjectId or not more_dash_blind_ready() then return end
		local cooldown = functionArgs.Cooldown * game.GetTotalHeroTraitValue('OlympianRechargeMultiplier', { IsMultiplier = true })
		if not game.CheckCooldown('ApolloSuperBlind' .. tostring(enemy.ObjectId), cooldown) then return end
		if not more_dash_pay('SWuBlindingBlinkBoon') then return end
		if zerp.SuperBlind then game.thread(zerp.SuperBlind, enemy, functionArgs, triggerArgs) end
	end
	zerp.CheckSuperBlindApply = zerp.SWuBlindCost
end


function mod.SWuBlindingBlink(enemy, functionArgs, triggerArgs)
	local mdb = MORE_DASH_GUID .. '.CheckSuperBlindApply'
	if not more_dash_rework() then
		return game.CallFunctionName(mdb, enemy, functionArgs, triggerArgs)
	end
	if not enemy or not enemy.ObjectId or enemy.IsDead then return end

	local free = naglfar_wake_fired(triggerArgs)
	if not free and not more_dash_blind_ready() then return end
	local cooldown = functionArgs.Cooldown * game.GetTotalHeroTraitValue('OlympianRechargeMultiplier', { IsMultiplier = true })
	if not game.CheckCooldown('ApolloSuperBlind' .. tostring(enemy.ObjectId), cooldown) then return end
	if not free and not more_dash_pay('SWuBlindingBlinkBoon') then return end

	local blind = game[MORE_DASH_GUID] and game[MORE_DASH_GUID].SuperBlind
	if blind then game.thread(blind, enemy, functionArgs, triggerArgs) end

	if enemy.SkipModifiers or enemy.BlockCritMark then return end
	local effectName = mod.tuning.MoreDashBoons.BlindingEffect
	local data = game.ShallowCopyTable(game.EffectData[effectName].EffectData)
	data.Duration = functionArgs.Duration
	game.ApplyEffect({
		DestinationId = enemy.ObjectId,
		Id = game.CurrentRun.Hero.ObjectId,
		EffectName = effectName,
		DataProperties = data,
	})
end


function more_dash_flutter_held()
	local hero = game.CurrentRun and game.CurrentRun.Hero
	if not hero or not more_dash_rework() then return end
	local names ={ SWuFlutterBlinkBoon = true, [MORE_DASH_GUID .. '-AphroditeBlinkTrailBoon'] = true }
	for _, trait in ipairs(hero.Traits or {}) do
		if names[trait.Name] and not trait.OnEnemyDamagedAction then
			trait.OnEnemyDamagedAction = more_dash_flutter_action(mod.tuning.MoreDashBoons)
		end
	end
end


function mod.SWuFlutterBlink(enemy)
	if not more_dash_rework() or not enemy or not enemy.ObjectId or enemy.IsDead then return end
	if is_allied_summon(enemy) then return end
	if not rolls(mod.tuning.MoreDashBoons.FlutterCharmChance) then return end
	game.thread(obsession_try_charm, enemy)
end


---@diagnostic disable-next-line: unused-local
function mod.SWuSwornHitch(victim, args, triggerArgs)
	if not more_dash_rework() or not victim or not args.VictimWillBeAlive then return end
	apply_hitch(victim)
end


function mod.SWuFlameBlinkScorch(enemy, functionArgs, triggerArgs)
	if not more_dash_rework() or not enemy or not enemy.ObjectId or enemy.IsDead then return end
	local damage = triggerArgs and triggerArgs.DamageAmount
	if type(damage) ~= 'number' or damage <= 0 then return end
	local stacks = math.floor(damage * (functionArgs.Fraction or 1) + 0.5)
	if stacks <= 0 then return end
	return game.ApplyBurn(enemy, { EffectName = functionArgs.EffectName, NumStacks = stacks }, triggerArgs)
end


function mod.SWuCrystalBlink(enemy, functionArgs, triggerArgs)
	if not more_dash_rework() or not enemy or not enemy.ObjectId or enemy.IsDead then return end
	return game.ApplyRoot(enemy, functionArgs, triggerArgs)
end
