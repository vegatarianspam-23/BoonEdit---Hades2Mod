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


function more_dash_holds(traitName)
	return more_dash_live() and game.HeroHasTrait(traitName)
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


local MORE_DASH_OVERRIDES = {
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
	end,

	SWuSwornBlinkBoon = function(trait, tuning)
		local action = trait[MORE_DASH_ON_SPRINT]
		if action then action.FunctionName = _PLUGIN.guid .. '.SWuSwornBlink' end
		local damage = action and action.FunctionArgs and action.FunctionArgs.DamageMultiplier
		if type(damage) ~= 'table' then return end
		damage.BaseValue = (damage.BaseValue or 1) * tuning.SwornPower
		for i, value in pairs(damage.AbsoluteStackValues or {}) do
			damage.AbsoluteStackValues[i] = value * tuning.SwornPower
		end
	end,

	SWuWaveBlinkBoon = function(trait)
		local action = trait[MORE_DASH_ON_SPRINT]
		if action then action.FunctionName = _PLUGIN.guid .. '.SWuWaveBlink' end
	end,

	SWuThunderBlinkBoon = function(trait)
		local action = trait[MORE_DASH_ON_SPRINT]
		if action then action.FunctionName = _PLUGIN.guid .. '.SWuThunderBlink' end
	end,

	SWuBlindingBlinkBoon = function(trait)
		local action = trait.OnEnemyDamagedAction
		if action then action.FunctionName = _PLUGIN.guid .. '.SWuBlindingBlink' end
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
	if override then override(trait, mod.tuning.MoreDashBoons) end
	game.TraitData[copy.Name] = trait

	local requirements = game.TraitRequirements and game.TraitRequirements[sourceName]
	if requirements and not game.TraitRequirements[copy.Name] then
		game.TraitRequirements[copy.Name] = game.DeepCopyTable(requirements)
	end
	return true
end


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
	more_dash_flutter_held()
	more_dash_glow_cleanup()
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


function more_dash_trails(base, ...)
	if not more_dash_live() or game.MapState.BabyPolymorph then return base(...) end
	local actions = game.GetHeroTraitValues(MORE_DASH_ON_SPRINT)
	if #actions < 2 then return base(...) end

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
	SWuFlameBlinkBoon = { 'BlinkTrailProjectileHestia', 'BlinkTrailProjectileFireHestia' },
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
	if not more_dash_holds('SWuVolcanicBlinkBoon') then return end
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


once('MoreDashBoonsProjectiles', function()
	modutil.mod.Path.Wrap('CreateProjectileFromUnit', function(base, args)
		local seen = game.SWuMoreDashSeen or setmetatable({}, { __mode = 'k' })
		game.SWuMoreDashSeen = seen
		if type(args) ~= 'table' or seen[args] then return base(args) end
		seen[args] = true

		local tuning = mod.tuning.MoreDashBoons
		if args.Name == tuning.SwornProjectile and more_dash_holds('SWuSwornBlinkBoon') then return nil end
		if args.Name == tuning.ThunderSpark and args.FireFromId and not args.DestinationId
			and more_dash_holds('SWuThunderBlinkBoon') then
			return nil
		end

		if args.Name == tuning.VolcanicMine and more_dash_holds('SWuVolcanicBlinkBoon') then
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
	if not more_dash_live() then
		return game.CallFunctionName(MORE_DASH_GUID .. '.StartPoseidonBlink', args)
	end

	local tuning = mod.tuning.MoreDashBoons
	more_dash_wave(args, tuning)

	local state = game.MapState
	if not state or state.SWuWaveBlinkActive then return end
	state.SWuWaveBlinkActive = true

	local grace = game._worldTime + tuning.WaveGrace
	while game.MapState == state and more_dash_live() do
		game.wait(tuning.WaveInterval, game.RoomThreadName)
		local sprinting = game.SessionMapState and game.SessionMapState.SprintActive
		if not sprinting and game._worldTime > grace then break end
		more_dash_wave(args, tuning)
	end
	state.SWuWaveBlinkActive = nil
end


function mod.SWuSwornBlink(args)
	local zerp = MORE_DASH_GUID .. '.StartHeraBlink'
	if not more_dash_live() then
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
	local fired = 0

	while game.MapState == state and state.SWuSwornRun == run and fired < tuning.SwornMaxRifts do
		game.wait(delay, 'BlinkTrailPresentation')
		delay = tuning.SwornInterval
		if not (game.SessionMapState and game.SessionMapState.SprintActive) then break end
		if not more_dash_holds('SWuSwornBlinkBoon') then break end

		local here = game.GetLocation({ Id = hero.ObjectId })
		if type(here) == 'table' and here.X and type(last) == 'table' and last.X then
			local dx, dy = here.X - last.X, here.Y - last.Y
			if dx * dx + dy * dy > tuning.SwornMinMove * tuning.SwornMinMove then
				more_dash_sworn(args, tuning, last, here)
				fired = fired + 1
			end
		end
		last = here
	end
end


function mod.SWuBlindingBlink(enemy, functionArgs, triggerArgs)
	local mdb = MORE_DASH_GUID .. '.CheckSuperBlindApply'
	if not more_dash_live() then
		return game.CallFunctionName(mdb, enemy, functionArgs, triggerArgs)
	end
	if not enemy or not enemy.ObjectId or enemy.IsDead then return end

	local cooldown = functionArgs.Cooldown * game.GetTotalHeroTraitValue('OlympianRechargeMultiplier', { IsMultiplier = true })
	if not game.CheckCooldown('ApolloSuperBlind' .. tostring(enemy.ObjectId), cooldown) then return end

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
	if not hero or not more_dash_live() then return end
	local names ={ SWuFlutterBlinkBoon = true, [MORE_DASH_GUID .. '-AphroditeBlinkTrailBoon'] = true }
	for _, trait in ipairs(hero.Traits or {}) do
		if names[trait.Name] and not trait.OnEnemyDamagedAction then
			trait.OnEnemyDamagedAction = more_dash_flutter_action(mod.tuning.MoreDashBoons)
		end
	end
end


function mod.SWuFlutterBlink(enemy)
	if not more_dash_live() or not enemy or not enemy.ObjectId or enemy.IsDead then return end
	if is_allied_summon(enemy) then return end
	if not rolls(mod.tuning.MoreDashBoons.FlutterCharmChance) then return end
	game.thread(obsession_try_charm, enemy)
end


function mod.SWuCrystalBlink(enemy, functionArgs, triggerArgs)
	if not more_dash_live() or not enemy or not enemy.ObjectId or enemy.IsDead then return end
	return game.ApplyRoot(enemy, functionArgs, triggerArgs)
end


local function more_dash_segment_distance(point, a, b)
	local dx, dy = b.X - a.X, b.Y - a.Y
	local length = dx * dx + dy * dy
	local t = 0
	if length > 0 then
		t = math.max(0, math.min(1, ((point.X - a.X) * dx + (point.Y - a.Y) * dy) / length))
	end
	local x, y = a.X + t * dx - point.X, a.Y + t * dy - point.Y
	return math.sqrt(x * x + y * y)
end


local function more_dash_in_trail(point, trail, radius)
	if #trail == 1 then return more_dash_segment_distance(point, trail[1], trail[1]) <= radius end
	for i = 2, #trail do
		if more_dash_segment_distance(point, trail[i - 1], trail[i]) <= radius then return true end
	end
	return false
end


local function more_dash_thunder_strike(args, tuning, trail, struck)
	local hero = game.CurrentRun and game.CurrentRun.Hero
	if not hero or hero.IsDead then return end
	for _, enemy in pairs(game.ActiveEnemies or {}) do
		local id = enemy.ObjectId
		if id and not struck[id] and not enemy.IsDead and not boon_ignores(enemy) and not is_allied_summon(enemy) then
			local here = game.GetLocation({ Id = id })
			if type(here) == 'table' and here.X and more_dash_in_trail(here, trail, tuning.ThunderRadius) then
				struck[id] = true
				local properties = {
					NumJumps = (game.GetBaseDataValue({ Type = 'Projectile', Name = tuning.ThunderSpark, Property = 'NumJumps' }) or 0)
						+ game.GetTotalHeroTraitValue('ZeusSparkBonusBounces'),
				}
				if game.HeroHasTrait('ReboundingSparkBoon') then
					properties.AllowRepeatedOwnerJumpHit = true
					properties.AffectsSelf = true
				end
				game.CreateProjectileFromUnit({
					Name = tuning.ThunderSpark,
					Id = hero.ObjectId,
					DestinationId = id,
					FireFromTarget = true,
					DamageMultiplier = args.DamageMultiplier,
					ProjectileCap = tuning.ThunderCap,
					DataProperties = properties,
				})
			end
		end
	end
end


function mod.SWuThunderBlink(args)
	local zerp = MORE_DASH_GUID .. '.StartZeusBlink'
	if not more_dash_live() then
		return game.CallFunctionName(zerp, args)
	end
	game.thread(game.CallFunctionName, zerp, args)

	local hero = game.CurrentRun and game.CurrentRun.Hero
	local state = game.MapState
	if not hero or not state then return end
	local run = (state.SWuThunderRun or 0) + 1
	state.SWuThunderRun = run

	local tuning = mod.tuning.MoreDashBoons
	local start = game.GetLocation({ Id = hero.ObjectId })
	if type(start) ~= 'table' or not start.X then return end
	local trail, struck = { { X = start.X, Y = start.Y } }, {}
	local regen = game.GetWeaponDataValue({ Id = hero.ObjectId, WeaponName = 'WeaponBlink', Property = 'ClipRegenInterval' }) or 0
	local blink = game.GetWeaponDataValue({ Id = hero.ObjectId, WeaponName = 'WeaponBlink', Property = 'BlinkDuration' }) or 0
	local drawUntil = game._worldTime + regen + blink - 0.1
	local fadeAt = drawUntil + tuning.ThunderLinger

	more_dash_thunder_strike(args, tuning, trail, struck)
	while game.MapState == state and game._worldTime < fadeAt do
		game.wait(tuning.ThunderInterval, 'BlinkTrailPresentation')
		if not more_dash_holds('SWuThunderBlinkBoon') then break end
		if game._worldTime < drawUntil and state.SWuThunderRun == run then
			local here = game.GetLocation({ Id = hero.ObjectId })
			if type(here) == 'table' and here.X then
				local last = trail[#trail]
				local dx, dy = here.X - last.X, here.Y - last.Y
				if dx * dx + dy * dy > 1 then table.insert(trail, { X = here.X, Y = here.Y }) end
			end
		end
		more_dash_thunder_strike(args, tuning, trail, struck)
	end
end
