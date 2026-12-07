---@meta _
---@diagnostic disable: lowercase-global


local geyserSpoutFiredAt = {}

function geyser_spout_track_fire(projectileId)
	local now = game._worldTime or 0
	for id, firedAt in pairs(geyserSpoutFiredAt) do
		if now - firedAt > 10 then geyserSpoutFiredAt[id] = nil end
	end
	geyserSpoutFiredAt[projectileId] = now
end


once('GeyserSpoutFastOmegaCast', function()
	modutil.mod.Path.Wrap("WeaponCastFired", function(base, owner, weaponData, args, triggerArgs)
		if triggerArgs and triggerArgs.ProjectileId then
			geyser_spout_track_fire(triggerArgs.ProjectileId)
		end
		return base(owner, weaponData, args, triggerArgs)
	end)

	modutil.mod.Path.Wrap("ProjectileExCastPreview", function(base, triggerArgs, functionArgs)
		local fresh = triggerArgs and triggerArgs.ProjectileId
			and not game.SessionState.PoseidonExCastTarget[triggerArgs.ProjectileId]
		local result = base(triggerArgs, functionArgs)
		if fresh then
			geyser_spout_speed_up(triggerArgs.ProjectileId, functionArgs)
		end
		return result
	end)
end)


function geyser_spout_detonation_fuse()
	local tuning = mod.tuning.GeyserSpout
	if not boon_edit_on('GeyserSpout') or not tuning.InstantDetonation then return nil end
	if not game.HeroHasTrait('PoseidonExCastBoon') then return nil end
	return tuning.DetonationFuse or 0.05
end

game.BoonEditDetonationFuse = geyser_spout_detonation_fuse


function geyser_spout_remaining_fuse(projectileId)
	local fuse = game.GetProjectileDataValue({ Id = game.CurrentRun.Hero.ObjectId, WeaponName = 'WeaponCast', Property = 'Fuse' })
	if type(fuse) ~= 'number' or fuse <= 0 then fuse = 3 end

	local firedAt = geyserSpoutFiredAt[projectileId]
	geyserSpoutFiredAt[projectileId] = nil
	if firedAt then
		fuse = fuse - ((game._worldTime or 0) - firedAt)
	end
	return math.max(fuse, 0.05)
end


function geyser_spout_speed_up(projectileId, functionArgs)
	if not boon_edit_on('GeyserSpout') or not game.HeroHasTrait('PoseidonExCastBoon') then
		geyserSpoutFiredAt[projectileId] = nil
		return
	end

	local tuning = mod.tuning.GeyserSpout
	local remaining = geyser_spout_remaining_fuse(projectileId)

	local speed = tuning.BallAnimationSpeed
	local dropLocation = game.SessionState.PoseidonExCastTarget[projectileId]
	if type(speed) == 'number' and speed > 1 and dropLocation and functionArgs and functionArgs.Animation then
		game.SetAnimation({
			Name = functionArgs.Animation,
			DestinationId = dropLocation,
			PlaySpeed = tuning.AnimationLength * speed / remaining,
		})
	end

	local fuse = geyser_spout_detonation_fuse()
	if fuse then
		game.thread(geyser_spout_force_detonate, projectileId, fuse)
	end
end


function geyser_spout_force_detonate(projectileId, fuse)
	game.wait(fuse, game.RoomThreadName)
	local waited = 0
	local fired = game.SessionMapState.CastAttachedProjectiles
	while waited < 0.5 and not (fired and fired[projectileId]) do
		game.wait(0.05, game.RoomThreadName)
		waited = waited + 0.05
		fired = game.SessionMapState.CastAttachedProjectiles
	end
	if game.ProjectileExists({ Id = projectileId }) then
		game.ArmAndDetonateProjectiles({ Ids = { projectileId }, ForceDetonate = true })
	end
end


once('GeyserSpoutSplash', function()
	modutil.mod.Path.Wrap("CheckArmedApolloCast", function(base, triggerArgs, functionArgs)
		if not geyser_spout_handles(functionArgs) then return base(triggerArgs, functionArgs) end
		return geyser_spout_splash(triggerArgs, functionArgs)
	end)
end)


function geyser_spout_handles(functionArgs)
	return boon_edit_on('GeyserSpout') and functionArgs ~= nil
		and functionArgs.ProjectileName == mod.tuning.GeyserSpout.ImpulseProjectile
end


function geyser_spout_splash(triggerArgs, functionArgs)
	local encounter = game.CurrentRun.CurrentRoom and game.CurrentRun.CurrentRoom.Encounter
	if encounter and encounter.BossKillPresentation then return end

	if not triggerArgs or triggerArgs.name ~= functionArgs.ValidProjectileName then return end
	if not triggerArgs.Armed or not triggerArgs.Detonated then return end
	if not triggerArgs.LocationX or not triggerArgs.LocationY then return end

	local repeats = game.SessionMapState.InvalidRepeatCastIds
	if repeats and repeats[triggerArgs.ProjectileId] then return end

	local tuning = mod.tuning.GeyserSpout
	local scale = poseidon_splash_scale()
	local modifier = game.GetProjectileProperty({ ProjectileId = triggerArgs.ProjectileId, Property = 'BlastRadiusModifier' })
	if type(modifier) ~= 'number' or modifier <= 0 then modifier = 1 end

	local derived = game.GetDerivedPropertyChangeValues({
		ProjectileName = tuning.ImpulseProjectile,
		WeaponName = triggerArgs.WeaponName,
		Type = 'Projectile',
		MatchProjectileName = true,
	})

	local dropLocation = game.SpawnObstacle({ Name = 'InvisibleTarget', LocationX = triggerArgs.LocationX, LocationY = triggerArgs.LocationY })
	game.CreateProjectileFromUnit({
		Name = tuning.ImpulseProjectile,
		Id = game.CurrentRun.Hero.ObjectId,
		DestinationId = dropLocation,
		FireFromTarget = true,
		BlastRadiusModifier = modifier * scale,
		DamageMultiplier = functionArgs.DamageMultiplier,
		DataProperties = derived.PropertyChanges,
		ThingProperties = derived.ThingPropertyChanges,
	})
	game.Destroy({ Id = dropLocation })

	local radius = game.GetBaseDataValue({ Type = 'Projectile', Name = tuning.ImpulseProjectile, Property = 'DamageRadius' })
	if type(radius) ~= 'number' or radius <= 0 then return end

	poseidon_circle_splash({
		X = triggerArgs.LocationX,
		Y = triggerArgs.LocationY,
		Radius = radius * modifier * scale,
		Damage = geyser_spout_damage(),
		Knockback = tuning.Knockback,
		From = 2,
	})
end


function geyser_spout_damage()
	local derived = game.GetDerivedPropertyChangeValues({
		ProjectileName = 'ProjectileCast',
		WeaponName = 'WeaponCast',
		Type = 'Projectile',
	})
	local damage = derived and derived.PropertyChanges and derived.PropertyChanges.ArmedExpirationDamage
	if type(damage) == 'number' and damage > 0 then return damage end

	local base = game.GetBaseDataValue({ Type = 'Projectile', Name = 'ProjectileCast', Property = 'ArmedExpirationDamage' })
	return type(base) == 'number' and base or 0
end
