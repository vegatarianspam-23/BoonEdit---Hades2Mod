---@meta _


local CROWN = 'AloneDamageBoon'

local FIREBALL = mod.tuning.VolcanicCrown.FireballProjectile
local FIRE = mod.tuning.VolcanicCrown.FireProjectile


local PROJECTILE_FIELDS = {
	'AddOutgoingDamageModifiers', 'AddOutgoingDamageModifiersArray', 'AddOutgoingCritModifiers',
	'OnEnemyDamagedAction',
}


local function volcanic_crown_join(data)
	if type(data) ~= 'table' then return end

	local list = data.ValidProjectiles
	if type(list) ~= 'table' then
		for _, entry in ipairs(data) do
			volcanic_crown_join(entry)
		end
		return
	end

	if not game.Contains(list, 'ProjectileFireball') then return end

	if not game.Contains(list, FIREBALL) then
		table.insert(list, FIREBALL)
	end
	if game.Contains(list, 'HestiaSprintPuddle') and not game.Contains(list, FIRE) then
		table.insert(list, FIRE)
	end

	if data.ValidProjectilesLookup then
		data.ValidProjectilesLookup = game.ToLookup(list)
	end
end


once('SnuffedCandleBecomesVolcanicCrown', function()
	game.ProjectileData[FIREBALL] = game.DeepCopyTable(game.ProjectileData.ProjectileFireball)
	game.ProjectileData[FIREBALL].Name = FIREBALL
	game.ProjectileData[FIRE] = game.DeepCopyTable(game.ProjectileData.HestiaSprintPuddle)
	game.ProjectileData[FIRE].Name = FIRE

	volcanic_crown_join({ ValidProjectiles = game.WeaponSets.OlympianProjectileNames })
	for _, trait in pairs(game.TraitData) do
		for _, field in ipairs(PROJECTILE_FIELDS) do
			volcanic_crown_join(type(trait) == 'table' and trait[field])
		end
	end

	if not boon_edit_on('VolcanicCrown') then return end

	local tuning = mod.tuning.VolcanicCrown
	local crown = game.TraitData[CROWN]

	crown.AddOutgoingDamageModifiers = nil

	crown.RarityLevels = {}
	for rarity, damage in pairs(tuning.FireballDamage) do
		crown.RarityLevels[rarity] = { Multiplier = damage / tuning.FireballDamage.Common }
	end

	crown.BoonEditFireballDamage = {
		BaseValue = tuning.FireballDamage.Common,
		AbsoluteStackValues = tuning.PomDamage,
		AsInt = true,
	}
	crown.BoonEditFireballs = tuning.Fireballs
	crown.BoonEditBounces = tuning.Bounces

	crown.OnProjectileDeathFunction = {
		Name = _PLUGIN.guid .. '.VolcanicCrownDeath',
		ValidProjectiles = { 'ProjectileCast', FIREBALL },
		ValidProjectilesLookup = game.ToLookup({ 'ProjectileCast', FIREBALL }),
	}

	crown.StatLines = { 'FireballDamageStatDisplay1' }
	crown.ExtractValues = {
		{ Key = 'BoonEditFireballDamage', ExtractAs = 'Damage' },
		{ Key = 'BoonEditFireballs', ExtractAs = 'TooltipFireballs', SkipAutoExtract = true },
		{ Key = 'BoonEditBounces', ExtractAs = 'TooltipBounces', SkipAutoExtract = true },
	}

	game.ScreenData.RunClear.DamageSourceMap[FIREBALL] = CROWN
	game.ScreenData.RunClear.DamageSourceMap[FIRE] = CROWN
end)


function mod.VolcanicCrownDeath(triggerArgs, args)
	if triggerArgs and triggerArgs.name == FIREBALL then
		return mod.VolcanicCrownBounce(triggerArgs, args)
	end
	return mod.VolcanicCrown(triggerArgs, args)
end


---@diagnostic disable-next-line: unused-local
function mod.VolcanicCrown(triggerArgs, _args)
	if not boon_edit_on('VolcanicCrown') then return end
	if not triggerArgs or not triggerArgs.Armed or not triggerArgs.Detonated then return end
	if not triggerArgs.LocationX or not triggerArgs.LocationY then return end

	local encounter = game.CurrentRun and game.CurrentRun.CurrentRoom and game.CurrentRun.CurrentRoom.Encounter
	if encounter and encounter.BossKillPresentation then return end

	local repeats = game.SessionMapState.InvalidRepeatCastIds
	if repeats and triggerArgs.ProjectileId and repeats[triggerArgs.ProjectileId] then return end

	if local_climate_armed_early(triggerArgs.ProjectileId) then return end

	volcanic_crown_ring(triggerArgs.LocationX, triggerArgs.LocationY)
end


function volcanic_crown_ring(x, y)
	if not boon_edit_on('VolcanicCrown') or not game.HeroHasTrait(CROWN) then return end

	local hero = game.CurrentRun and game.CurrentRun.Hero
	if not hero then return end

	local eruption = volcanic_crown_eruption()
	local facing = game.GetAngle({ Id = hero.ObjectId }) or 0

	local repeats = volcanic_crown_ripples()

	if eruption and type(eruption.Rounds) == 'table' then
		volcanic_crown_rounds(x, y, facing, eruption, repeats)
		return
	end

	local throws = {}
	local count = eruption and eruption.InnerFireballs or mod.tuning.VolcanicCrown.Fireballs
	for i = 1, count do
		table.insert(throws, { Angle = facing + (i - 1) * 360 / count })
	end

	local outer = eruption and eruption.OuterFireballs
	if type(outer) == 'number' and outer >= 1 then
		local offset = 180 / outer
		for i = 1, outer do
			table.insert(throws, { Angle = facing + offset + (i - 1) * 360 / outer, Reach = eruption.Reach, Size = eruption.Size })
		end
	end

	volcanic_crown_volley(x, y, throws, repeats)
end


local function volcanic_crown_fire_volley(x, y, throws)
	for _, throw in ipairs(throws) do
		volcanic_crown_throw(x, y, throw.Angle, 0, throw.Reach, throw.Size)
	end
end


function volcanic_crown_ripples()
	if not mod.tuning.VolcanicCrown.RippleEffect then return 0 end
	if not boon_edit_on('RippleEffect') or not game.HeroHasTrait('MoneyDamageBoon') then return 0 end
	return ripple_effect_rolls()
end


function volcanic_crown_volley(x, y, throws, repeats)
	volcanic_crown_fire_volley(x, y, throws)
	if type(repeats) ~= 'number' or repeats <= 0 then return end

	game.thread(function()
		local interval = game.GetTotalHeroTraitValue('DoubleOlympianProjectileInterval')
		for _ = 1, repeats do
			game.waitUnmodified(interval)
			if not hero_live() then return end
			volcanic_crown_fire_volley(x, y, throws)
		end
	end)
end


function volcanic_crown_rounds(x, y, facing, eruption, repeats)
	local count = eruption.RoundFireballs
	if type(count) ~= 'number' or count < 1 then return end

	local delay = type(eruption.RoundDelay) == 'number' and eruption.RoundDelay or 0
	local step = 360 / count

	game.thread(function()
		for round, reach in ipairs(eruption.Rounds) do
			if round > 1 and delay > 0 then game.wait(delay, game.RoomThreadName) end
			if not hero_live() then return end

			local offset = eruption.RoundOffset and round % 2 == 0 and step / 2 or 0
			local size = type(eruption.RoundSizes) == 'table' and eruption.RoundSizes[round] or nil
			local throws = {}
			for i = 1, count do
				table.insert(throws, { Angle = facing + offset + (i - 1) * step, Reach = reach, Size = size })
			end
			volcanic_crown_volley(x, y, throws, repeats)
		end
	end)
end


---@diagnostic disable-next-line: unused-local
function mod.VolcanicCrownBounce(triggerArgs, _args)
	if not boon_edit_on('VolcanicCrown') then return end
	if not triggerArgs or not triggerArgs.LocationX or not triggerArgs.LocationY then return end

	local flights = game.SessionMapState.BoonEditVolcanicCrown
	local flight = flights and flights[triggerArgs.ProjectileId]
	if not flight then return end
	flights[triggerArgs.ProjectileId] = nil

	volcanic_crown_fire(triggerArgs.LocationX, triggerArgs.LocationY, flight.Size)

	if flight.Reach then return end

	local eruption = volcanic_crown_eruption()
	local bounces = mod.tuning.VolcanicCrown.Bounces + (eruption and eruption.BonusBounces or 0)
	if flight.Bounces >= bounces then return end

	volcanic_crown_throw(triggerArgs.LocationX, triggerArgs.LocationY, flight.Angle, flight.Bounces + 1)
end


function volcanic_crown_eruption()
	local eruption = game.SWuVolcanicEruption
	if type(eruption) ~= 'function' then return nil end

	local ok, mods = pcall(eruption)
	if ok and type(mods) == 'table' then return mods end
	return nil
end


local function volcanic_crown_base(property)
	local value = game.GetBaseDataValue({ Type = 'Projectile', Name = FIREBALL, Property = property })
	if type(value) == 'number' and value > 0 then return value end
	return nil
end


local function volcanic_crown_clear(x, y, angle, distance)
	local offset = game.CalcOffset(math.rad(angle), distance)
	local toX, toY = x + offset.X, y + offset.Y
	local fromId = game.SpawnObstacle({ Name = 'InvisibleTarget', LocationX = x, LocationY = y })
	local toId = game.SpawnObstacle({ Name = 'InvisibleTarget', LocationX = toX, LocationY = toY })
	local groundId = game.SpawnObstacle({ Name = 'InvisibleTarget', LocationX = toX, LocationY = toY, ForceToValidLocation = true })

	local clear = game.HasLineOfSight({ Id = fromId, DestinationId = toId, StopsUnits = false, StopsProjectiles = true })
	if clear then
		local slack = mod.tuning.VolcanicCrown.BoundsSlack
		local drift = game.GetDistance({ Id = toId, DestinationId = groundId })
		clear = type(drift) ~= 'number' or drift <= slack
	end
	game.Destroy({ Ids = { fromId, toId, groundId } })
	return clear
end


local function volcanic_crown_aim(x, y, angle, eruption, reach)
	local tuning = mod.tuning.VolcanicCrown
	if not tuning.BoundsGuard and not (eruption and eruption.WallBounce) then return angle end

	local base = eruption and type(eruption.BaseDistance) == 'number' and eruption.BaseDistance or tuning.ThrowDistance
	local distance = type(base) == 'number' and base * reach or 0
	if distance <= 0 then return angle end

	if volcanic_crown_clear(x, y, angle, distance) then return angle end

	local back = (angle + 180) % 360
	if volcanic_crown_clear(x, y, back, distance) then return back end
	return nil
end


local function volcanic_crown_dress(args, x, y, eruption, far, size)
	local reach = far or 1
	if type(reach) ~= 'number' or reach <= 0 then reach = 1 end

	args.ThingProperties = { Graphic = eruption.Graphic }
	if type(size) == 'number' and size > 0 then
		args.ScaleMultiplier = (args.ScaleMultiplier or 1) * size
	end
	if not far then return end

	local speed = volcanic_crown_base('Speed')
	local gravity = volcanic_crown_base('Gravity')
	local boost = type(eruption.Speed) == 'number' and eruption.Speed > 0 and eruption.Speed or 1
	if eruption.ScaleSpeed and type(eruption.Reach) == 'number' and eruption.Reach > 0 then
		boost = boost * reach / eruption.Reach
	end
	if not speed or not gravity then return end

	args.DataProperties = { Speed = speed * boost, Gravity = gravity * boost * boost / reach }

	if reach == 1 or type(eruption.BaseDistance) ~= 'number' or eruption.BaseDistance <= 0 then return end

	local offset = game.CalcOffset(math.rad(args.Angle), eruption.BaseDistance * reach)
	local landingId = game.SpawnObstacle({ Name = 'InvisibleTarget', LocationX = x + offset.X, LocationY = y + offset.Y })
	args.DestinationId = landingId
	game.thread(game.DestroyOnDelay, { landingId }, 5)
end


function volcanic_crown_throw(x, y, angle, bounces, far, size)
	local hero = game.CurrentRun and game.CurrentRun.Hero
	if not hero or not hero_live() then return end

	local origin = game.GetLocation({ Id = hero.ObjectId })
	if not origin then return end

	local args = {
		Name = FIREBALL,
		Id = hero.ObjectId,
		Angle = angle,
		OffsetX = x - origin.X,
		OffsetY = y - origin.Y,
		DamageMultiplier = volcanic_crown_power(),
		BlastRadiusModifier = cast_area_multiplier(),
	}

	local eruption = volcanic_crown_eruption()
	local reach = type(far) == 'number' and far > 0 and far or 1
	args.Angle = volcanic_crown_aim(x, y, angle, eruption, reach)
	if not args.Angle then return end

	if eruption then volcanic_crown_dress(args, x, y, eruption, far, size) end
	angle = args.Angle

	local id = game.CreateProjectileFromUnit(args)
	if not id then return end

	local session = game.SessionMapState
	session.BoonEditVolcanicCrown = session.BoonEditVolcanicCrown or {}
	session.BoonEditVolcanicCrown[id] = { Angle = angle, Bounces = bounces, Reach = far, Size = size }
end


function volcanic_crown_fire(x, y, size)
	local hero = game.CurrentRun and game.CurrentRun.Hero
	if not hero then return end

	local area = cast_area_multiplier()
	if type(size) == 'number' and size > 0 then area = area * size end

	local spotId = game.SpawnObstacle({ Name = 'InvisibleTarget', LocationX = x, LocationY = y })
	game.CreateProjectileFromUnit({
		Name = FIRE,
		Id = hero.ObjectId,
		DestinationId = spotId,
		FireFromTarget = true,
		BlastRadiusModifier = area,
	})
	game.thread(game.DestroyOnDelay, { spotId }, 1)
end


function volcanic_crown_power()
	local trait = game.GetHeroTrait(CROWN)
	local damage = trait and trait.BoonEditFireballDamage
	local base = game.GetBaseDataValue({ Type = 'Projectile', Name = FIREBALL, Property = 'Damage' })
	if type(damage) ~= 'number' or type(base) ~= 'number' or base <= 0 then return 1 end

	return damage / base
end
