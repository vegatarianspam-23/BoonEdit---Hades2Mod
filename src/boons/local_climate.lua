---@meta _


once('LocalClimateCoversCastBoons', function()
	if not boon_edit_on('LocalClimate') then return end

	local climate = game.TraitData.CastAttachBoon
	local modifiers = climate.AddOutgoingDamageModifiers

	local projectiles, seen = {}, {}
	for _, list in ipairs({ modifiers.ValidProjectiles or {}, game.WeaponSets.CastProjectileNames }) do
		for _, name in ipairs(list) do
			if not seen[name] then
				seen[name] = true
				table.insert(projectiles, name)
			end
		end
	end
	modifiers.ValidProjectiles = projectiles
	modifiers.ValidProjectilesLookup = game.ToLookup(projectiles)

	modifiers.ValidWeapons = game.WeaponSets.HeroRangedWeapons
	modifiers.ValidWeaponsLookup = game.ToLookup(game.WeaponSets.HeroRangedWeapons)
	modifiers.WeaponOrProjectileRequirement = true

	modifiers.RequiredEffects = nil
	modifiers.RequiredSelfEffectsMultiplier = nil

	climate.StatLines = { 'BoonEditLocalClimateDamageStatDisplay' }
end)


once('LocalClimateCastFollows', function()
	if not boon_edit_on('LocalClimate') then return end

	local climate = game.TraitData.CastAttachBoon
	climate.OnProjectileArmFunction = {
		FunctionName = _PLUGIN.guid .. '.LocalClimateCastArmed',
		FunctionArgs = { Speed = 1000 },
	}
	climate.OnWeaponFiredFunctions = {
		ValidWeapons = { 'WeaponCast' },
		FunctionName = 'CheckArmImput',
	}
	climate.OnWeaponChargeCanceledFunctions = {
		ValidWeapons = { 'WeaponCastArm' },
		FunctionName = 'CheckCastDetach',
	}
	climate.PropertyChanges = climate.PropertyChanges or {}
	table.insert(climate.PropertyChanges, { WeaponName = 'WeaponCast', ProjectileProperty = 'AttachToOwner', ChangeValue = true })
	table.insert(climate.PropertyChanges, { WeaponName = 'WeaponCast', ProjectileProperty = 'IgnoreCancelAttachedProjectiles', ChangeValue = true })
end)


function mod.LocalClimateCastArmed(triggerArgs, functionArgs)
	if not boon_edit_on('HostileEnvironment') and game.HeroHasTrait('SelfCastBoon') then return end
	return game.OnDemeterCastArmed(triggerArgs, functionArgs)
end


local CAST_FOLLOW_SCOPED = {
	'OnAresCastArmed',
	'HestiaCastDefense',
	'FireDemeterCastStrike',
	'DemeterCastBlast',
	'DropOriginMarker',
	'ProjectileExCastPreview',
}

local castFollowScope = setmetatable({}, { __mode = 'k' })

function hero_has_trait_raw(name)
	local hero = game.CurrentRun and game.CurrentRun.Hero
	local traits = hero and hero.TraitDictionary
	return traits ~= nil and traits[name] ~= nil and not game.IsEmpty(traits[name])
end

local function cast_follows_with(has)
	if boon_edit_on('LocalClimate') and has('CastAttachBoon') then return true end
	return not boon_edit_on('HostileEnvironment') and has('SelfCastBoon')
end

function cast_follows()
	return cast_follows_with(hero_has_trait_raw)
end

game.BoonEditCastFollows = function()
	if boon_edit_on('LocalClimate') and hero_has_trait_raw('CastAttachBoon') then return true end
	return not boon_edit_on('HostileEnvironment') and hero_has_trait_raw('SelfCastBoon')
		and game.IsControlDown({ Name = 'Attack1' })
end

once('CastFollowScope', function()
	modutil.mod.Path.Wrap('HeroHasTrait', function(base, name, ...)
		if name == 'SelfCastBoon' and castFollowScope[coroutine.running()] then
			return cast_follows_with(base)
		end
		return base(name, ...)
	end)

	for _, name in ipairs(CAST_FOLLOW_SCOPED) do
		modutil.mod.Path.Wrap(name, function(base, ...)
			local co = coroutine.running()
			if castFollowScope[co] then return base(...) end

			castFollowScope[co] = true
			local results = table.pack(pcall(base, ...))
			castFollowScope[co] = nil
			if not results[1] then error(results[2], 0) end
			return table.unpack(results, 2, results.n)
		end)
	end
end)


once('LocalClimateCastFollowsEverywhere', function()
	if not boon_edit_on('LocalClimate') then return end

	modutil.mod.Path.Wrap("CheckCastDetach", function(base, weaponData, args, triggerArgs)
		if local_climate_keeps_cast() then return end
		return base(weaponData, args, triggerArgs)
	end)

	modutil.mod.Path.Wrap("HestiaCastDefense", function(base, weaponData, traitArgs, triggerArgs)
		base(weaponData, traitArgs, triggerArgs)
		cast_defense_follows_caster()
	end)

	modutil.mod.Path.Wrap("CheckFamiliarLink", function(base, weaponData, functionArgs, triggerArgs)
		base(weaponData, functionArgs, triggerArgs)
		familiar_cast_follows_familiar()
	end)

	modutil.mod.Path.Wrap("DemeterCastBlast", function(base, weaponData, traitArgs, triggerArgs)
		local storms = game.MapState.CastStorms
		local before = storms and storms[#storms]
		base(weaponData, traitArgs, triggerArgs)
		cast_storm_follows_caster(triggerArgs, before)
	end)

	modutil.mod.Path.Wrap("FireCastAtLocation", function(base, triggerArgs, ...)
		if local_climate_cast_thrown(triggerArgs) then return end
		return base(local_climate_cast_on_caster(triggerArgs), ...)
	end)

	modutil.mod.Path.Wrap("AttachCastAtLocation", function(base, triggerArgs, ...)
		if local_climate_cast_thrown(triggerArgs) then return end
		return base(triggerArgs, ...)
	end)

	modutil.mod.Path.Wrap("CheckPlayerOnFirePowers", function(base, triggerArgs, ...)
		local result = base(triggerArgs, ...)
		local_climate_cast_on_throw(triggerArgs)
		return result
	end)

	modutil.mod.Path.Wrap("FireAnywhereCastAtLocation", function(base, owner, weaponData, functionArgs, triggerArgs)
		if not local_climate_keeps_cast() then
			return base(owner, weaponData, functionArgs, triggerArgs)
		end
		return local_climate_anywhere_cast(triggerArgs)
	end)

	modutil.mod.Path.Wrap("OnDemeterCastArmed", function(base, triggerArgs, functionArgs)
		base(triggerArgs, functionArgs)
		local_climate_cast_armed(triggerArgs)
	end)

	modutil.mod.Path.Wrap("CheckArmedApolloCast", function(base, triggerArgs, functionArgs)
		if local_climate_flare_fired(triggerArgs, functionArgs) then return end
		return base(triggerArgs, functionArgs)
	end)
end)


function local_climate_keeps_cast()
	return boon_edit_on('LocalClimate') and game.HeroHasTrait('CastAttachBoon')
end

game.BoonEditFlaresOnArm = local_climate_keeps_cast

function cast_defense_follows_caster()
	if not local_climate_keeps_cast() then return end

	local defenses = game.SessionMapState.CastDefense
	local projectileId = defenses and defenses[#defenses]
	if not projectileId then return end

	game.AttachProjectiles({ Ids = { projectileId }, DestinationId = game.CurrentRun.Hero.ObjectId })
end

function familiar_cast_follows_familiar()
	if not local_climate_keeps_cast() then return end

	local projectileId = game.SessionMapState.FamiliarCastProjectileId
	local anchorId = game.MapState.FamiliarLocationId
	if not projectileId or not anchorId then return end

	game.AttachProjectiles({ Ids = { projectileId }, DestinationId = anchorId })
end


function cast_storm_follows_caster(triggerArgs, before)
	if not local_climate_keeps_cast() then return end

	local storms = game.MapState.CastStorms
	local ids = storms and storms[#storms]
	if not ids or ids == before or game.IsEmpty(ids) then return end

	local followers = {}
	for _, id in ipairs(ids) do
		if not hostile_environment_is_hunting(id) then table.insert(followers, id) end
	end
	if #followers == 0 then return end

	local anchorId = game.CurrentRun.Hero.ObjectId
	if triggerArgs and triggerArgs.UnitIdOverride then
		anchorId = game.MapState.FamiliarLocationId
	end
	if not anchorId then return end

	game.AttachProjectiles({ Ids = followers, DestinationId = anchorId })
end


function local_climate_cast_on_throw(triggerArgs)
	if not local_climate_keeps_cast() or not triggerArgs then return end
	if not mod.tuning.LocalClimate.InstantCasts[triggerArgs.name] then return end

	local hero = game.CurrentRun and game.CurrentRun.Hero
	if not hero or triggerArgs.OwnerTable ~= hero then return end

	local session = game.SessionMapState
	session.BoonEditThrownCasts = (session.BoonEditThrownCasts or 0) + 1
	game.FireWeaponFromUnit({ Weapon = 'WeaponCast', Id = hero.ObjectId, DestinationId = hero.ObjectId, FireFromTarget = true })
end

function local_climate_cast_thrown(triggerArgs)
	local copies = mod.RippleCastCopies
	if copies and triggerArgs and triggerArgs.ProjectileId and copies[triggerArgs.ProjectileId] then return false end

	local session = game.SessionMapState
	local thrown = session and session.BoonEditThrownCasts or 0
	if thrown <= 0 then return false end

	session.BoonEditThrownCasts = thrown - 1
	return true
end

function local_climate_cast_on_caster(triggerArgs)
	if not local_climate_keeps_cast() or not triggerArgs then return triggerArgs end

	local hero = game.CurrentRun and game.CurrentRun.Hero
	local location = hero and game.GetLocation({ Id = hero.ObjectId })
	if not location then return triggerArgs end

	local moved = game.ShallowCopyTable(triggerArgs)
	moved.LocationX = location.X
	moved.LocationY = location.Y
	return moved
end

function local_climate_anywhere_cast(triggerArgs)
	if not triggerArgs or not triggerArgs.ProjectileX or not triggerArgs.ProjectileY then return end

	local hero = game.CurrentRun.Hero
	game.FireWeaponFromUnit({ Weapon = 'WeaponCast', Id = hero.ObjectId, DestinationId = hero.ObjectId, FireFromTarget = true })

	local doubleBoltChance = game.GetTotalHeroTraitValue('DoubleBoltChance')
	if not game.RandomChance(doubleBoltChance * game.GetTotalHeroTraitValue('LuckMultiplier', { IsMultiplier = true })) then
		return
	end

	local dropLocation = game.SpawnObstacle({ Name = 'InvisibleTarget', LocationX = triggerArgs.ProjectileX, LocationY = triggerArgs.ProjectileY })
	game.wait(0.3, game.RoomThreadName)
	local derivedValues = game.GetDerivedPropertyChangeValues({
		ProjectileName = 'ZeusCastAnywhereBlast',
		WeaponName = 'WeaponAnywhereCast',
		Type = 'Projectile',
	})
	game.CreateProjectileFromUnit({
		Name = 'ZeusCastAnywhereBlast',
		WeaponName = 'WeaponAnywhereCast',
		DataProperties = derivedValues.PropertyChanges,
		DestinationId = dropLocation,
		Id = hero.ObjectId,
		FireFromTarget = true,
	})
	game.Destroy({ Id = dropLocation })
end


local function local_climate_cast_anchor(projectileId)
	if projectileId ~= nil and projectileId == game.SessionMapState.FamiliarCastProjectileId then
		return game.MapState.FamiliarLocationId
	end
	return game.CurrentRun.Hero.ObjectId
end

function local_climate_cast_armed(triggerArgs)
	if not local_climate_keeps_cast() then return end
	if not triggerArgs or not triggerArgs.ProjectileId then return end
	if not triggerArgs.LocationX or not triggerArgs.LocationY then return end

	local encounter = game.CurrentRun.CurrentRoom and game.CurrentRun.CurrentRoom.Encounter
	if encounter and encounter.BossKillPresentation then return end

	local session = game.SessionMapState
	local repeats = session.InvalidRepeatCastIds
	if repeats and repeats[triggerArgs.ProjectileId] then return end

	session.BoonEditArmedCasts = session.BoonEditArmedCasts or {}
	if session.BoonEditArmedCasts[triggerArgs.ProjectileId] then return end
	session.BoonEditArmedCasts[triggerArgs.ProjectileId] = true

	local_climate_flare(triggerArgs, local_climate_cast_anchor(triggerArgs.ProjectileId))
	volcanic_crown_ring(triggerArgs.LocationX, triggerArgs.LocationY)
end

function local_climate_armed_early(projectileId)
	local armed = game.SessionMapState and game.SessionMapState.BoonEditArmedCasts
	return projectileId ~= nil and armed ~= nil and armed[projectileId] == true
end


local function local_climate_flare_args()
	local trait = game.GetHeroTrait('ApolloExCastBoon')
	local death = trait and trait.OnProjectileDeathFunction
	return death and death.Args
end

function local_climate_flare_fired(triggerArgs, functionArgs)
	local args = local_climate_flare_args()
	if not args or not functionArgs or functionArgs.ProjectileName ~= args.ProjectileName then return false end
	return local_climate_armed_early(triggerArgs and triggerArgs.ProjectileId)
end

function local_climate_flare(triggerArgs, anchorId)
	local args = local_climate_flare_args()
	if not args or not anchorId then return end

	local session = game.SessionMapState
	if glorious_disaster_supercharged() and game.HeroHasTrait('ApolloSecondStageCastBoon') then
		session.SuperchargeCast = true
	end

	local castId = triggerArgs.ProjectileId
	local modifier = game.GetProjectileProperty({ ProjectileId = castId, Property = 'BlastRadiusModifier' })
	local derivedValues = game.GetDerivedPropertyChangeValues({
		ProjectileName = args.ProjectileName,
		WeaponName = triggerArgs.WeaponName,
		Type = 'Projectile',
		MatchProjectileName = true,
	})

	local dropLocation = game.SpawnObstacle({ Name = 'InvisibleTarget', LocationX = triggerArgs.LocationX, LocationY = triggerArgs.LocationY })
	local flareId = game.CreateProjectileFromUnit({
		Name = args.ProjectileName,
		Id = game.CurrentRun.Hero.ObjectId,
		DestinationId = dropLocation,
		FireFromTarget = true,
		BlastRadiusModifier = modifier,
		DamageMultiplier = args.DamageMultiplier,
		DataProperties = derivedValues.PropertyChanges,
		ThingProperties = derivedValues.ThingPropertyChanges,
	})
	game.Destroy({ Id = dropLocation })
	if not flareId then return end

	game.AttachProjectiles({ Ids = { flareId }, DestinationId = anchorId })

	local marked = session.MarkedEnemies
	if marked and marked[castId] then
		marked[flareId] = game.DeepCopyTable(marked[castId])
	end

	if game.HeroHasTrait('ApolloSecondStageCastBoon') and (session.SuperchargeCast
		or (game.HeroHasTrait('TransformExCastTalent') and not game.IsEmpty(game.MapState.TransformArgs)))
	then
		session.ValidSuperchargeCastIds[flareId] = true
		session.SuperchargeCast = nil
	end
end
