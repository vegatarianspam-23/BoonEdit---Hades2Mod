---@meta _


local BREAKER_RUSH_WEAPONS = { 'WeaponBlink', 'WeaponSprint' }


once('BreakerRushWaves', function()
	if not boon_edit_on('BreakerRush') then return end

	local breaker = game.TraitData.PoseidonSprintBoon
	local tuning = mod.tuning.BreakerRush
	local alt = tuning.Alt

	local wave = alt and tuning.WaveProjectile or tuning.RingProjectile
	local waveDamage = game.GetBaseDataValue({ Type = 'Projectile', Name = alt and wave or tuning.RingBase, Property = 'Damage' })
	if type(waveDamage) ~= 'number' or waveDamage <= 0 then
		waveDamage = 60
	end

	local vanillaRarity = breaker.RarityLevels
	print('[SWuBreakerDebug] setup alt=' .. tostring(alt) .. ' wave=' .. tostring(wave) .. ' froth=' .. tostring(tuning.Froth) .. ' baseDamage=' .. tostring(waveDamage) .. ' detonateFx=' .. tostring(game.GetBaseDataValue({ Type = 'Projectile', Name = wave, Property = 'DetonateFx' })))

	if not alt then
		if game.ProjectileData[tuning.RingBase] and not game.ProjectileData[wave] then
			game.ProjectileData[wave] = game.DeepCopyTable(game.ProjectileData[tuning.RingBase])
		end
		if game.ProjectileData[wave] then
			game.ProjectileData[wave].Name = wave
		end
		game.ScreenData.RunClear.DamageSourceMap[wave] = 'PoseidonSprintBoon'
	end
	local rarityDamage = alt and tuning.WaveDamage or tuning.RingDamage
	local pomDamage = alt and tuning.PomDamage or tuning.RingPomDamage

	breaker.RarityLevels = {}
	for rarity, damage in pairs(rarityDamage) do
		breaker.RarityLevels[rarity] = { Multiplier = damage / waveDamage }
	end

	breaker.OnWeaponFiredFunctions = {
		ValidWeapons = game.DeepCopyTable(BREAKER_RUSH_WEAPONS),
		ValidWeaponsLookup = game.ToLookup(BREAKER_RUSH_WEAPONS),
		ExcludeLinked = true,
		FunctionName = _PLUGIN.guid .. '.BreakerRushStart',
		FunctionArgs = {
			ProjectileName = wave,
			DamageMultiplier = {
				BaseValue = 1,
				DecimalPlaces = 3,

				AbsoluteStackValues = {
					[1] = pomDamage.First / waveDamage,
					[2] = pomDamage.Rest / waveDamage,
				},
			},
			ReportValues = { ReportedMultiplier = 'DamageMultiplier' },
		},
	}
	breaker.OnSprintEndAction = { FunctionName = _PLUGIN.guid .. '.BreakerRushEnd' }
	breaker.OnBlinkEndAction = {
		FunctionName = _PLUGIN.guid .. '.BreakerRushEnd',
		FunctionArgs = {
			CheckSprint = true,
			TraitName = 'PoseidonSprintBoon',
			Name = 'BreakerRushNoCooldown',
			Cooldown = 0,
		},
	}

	local extracts = {
		{
			Key = 'ReportedMultiplier',
			ExtractAs = 'Damage',
			Format = 'MultiplyByBase',
			BaseType = 'Projectile',
			BaseName = alt and wave or tuning.RingBase,
			BaseProperty = 'Damage',
		},
	}

	if alt then
		breaker.StatLines = { 'SplashDamageStatDisplay1' }
		breaker.ExtractValues = extracts

		local spend = breaker.OnEnemyDamagedAction
		spend.ValidProjectilesLookup = game.ToLookup(spend.ValidProjectiles)
		spend.Args.DamageMultiplier.CustomRarityMultiplier = vanillaRarity
		return
	end

	breaker.StatLines = { 'ImpactDamageStatDisplay1' }
	breaker.OnEnemyDamagedAction = nil
	breaker.ExtractValues = extracts
	if tuning.Froth then
		breaker.OnEnemyDamagedAction = {
			ValidProjectiles = { wave },
			ValidProjectilesLookup = game.ToLookup({ wave }),
			FunctionName = _PLUGIN.guid .. '.BreakerRushFroth',
			Args = {},
		}
		breaker.ExtractValues = with_keyword_extracts(extracts, 'KnockbackAmplify')
	end
end)


function fire_breaker_rush_wave(args, _triggerArgs)
	if rush_end_suppressed(args) then return end

	breaker_rush_splash()

	game.SessionMapState.BoonEditBreakerRushStarted = nil
end


function breaker_rush_caught(radius)
	local hero = game.CurrentRun and game.CurrentRun.Hero
	local caught = {}
	if not hero then return caught end

	local nearby = game.GetClosestIds({
		Id = hero.ObjectId,
		DestinationName = 'EnemyTeam',
		IgnoreInvulnerable = true,
		StopsProjectiles = true,
		IgnoreHomingIneligible = true,
		IgnoreSelf = true,
		Distance = radius,
		PreciseCollision = true,
	}) or {}

	for _, id in pairs(nearby) do
		local unit = game.ActiveEnemies[id]
		if unit and not unit.IsDead and not boon_ignores(unit)
			and not is_spared_ally(unit) then
			table.insert(caught, unit)
		end
	end
	return caught
end


function breaker_rush_ring()
	local hero = game.CurrentRun and game.CurrentRun.Hero
	if not hero then return end

	local trait = game.GetHeroTrait('PoseidonSprintBoon')
	local traitArgs = trait and trait.OnWeaponFiredFunctions and trait.OnWeaponFiredFunctions.FunctionArgs
	if not traitArgs then return end

	local location = game.GetLocation({ Id = hero.ObjectId })
	if not location then return end

	local radius = mod.tuning.BreakerRush.ImpactRadius * mod.tuning.BreakerRush.RingScale
	print('[SWuBreakerDebug] ring fired ' .. tostring(traitArgs.ProjectileName) .. ' radius=' .. tostring(radius) .. ' at ' .. tostring(location.X) .. ',' .. tostring(location.Y))
	local tempObstacleId = game.SpawnObstacle({ Name = 'BlankObstacle', LocationX = location.X, LocationY = location.Y })

	game.CreateProjectileFromUnit({
		Name = traitArgs.ProjectileName,
		Id = hero.ObjectId,
		DestinationId = tempObstacleId,
		DamageMultiplier = traitArgs.DamageMultiplier,
		FireFromTarget = true,
		DataProperties =
		{
			DamageRadius = radius,
		},
	})
	rush_impact_ring(mod.tuning.BreakerRush.ImpactFx, radius, mod.tuning.BreakerRush.ImpactPulses, mod.tuning.BreakerRush.ImpactPulseDelay, tempObstacleId)
	game.thread(game.DestroyOnDelay, { tempObstacleId }, mod.tuning.BreakerRush.RingAnchorLife)
end


---@diagnostic disable-next-line: unused-local
function mod.BreakerRushFroth(victim, args, triggerArgs)
	if not boon_edit_on('BreakerRush') or mod.tuning.BreakerRush.Alt or not mod.tuning.BreakerRush.Froth then return end
	if not victim or not victim.ObjectId or victim.IsDead or is_spared_ally(victim) then return end
	local effectName = 'AmplifyKnockbackEffect'
	game.ApplyEffect({
		DestinationId = victim.ObjectId,
		Id = game.CurrentRun.Hero.ObjectId,
		EffectName = effectName,
		DataProperties = game.EffectData[effectName].EffectData,
	})
end


function breaker_rush_splash()
	local hero = game.CurrentRun and game.CurrentRun.Hero
	if not hero then return end
	print('[SWuBreakerDebug] splash alt=' .. tostring(mod.tuning.BreakerRush.Alt) .. ' heldFn=' .. tostring(game.GetHeroTrait('PoseidonSprintBoon') and game.GetHeroTrait('PoseidonSprintBoon').OnWeaponFiredFunctions and game.GetHeroTrait('PoseidonSprintBoon').OnWeaponFiredFunctions.FunctionName))
	if not mod.tuning.BreakerRush.Alt then return breaker_rush_ring() end

	local trait = game.GetHeroTrait('PoseidonSprintBoon')
	local traitArgs = trait and trait.OnWeaponFiredFunctions and trait.OnWeaponFiredFunctions.FunctionArgs
	if not traitArgs then return end

	local tuning = mod.tuning.BreakerRush
	local reach = tuning.ImpactRadius * tuning.RingScale

	local scale, count, graphic = poseidon_splash_cone()

	rush_impact_ring(tuning.ImpactFx, reach, tuning.ImpactPulses, tuning.ImpactPulseDelay)

	local caught = breaker_rush_caught(reach)
	if game.IsEmpty(caught) then return end

	arterial_spray_begin({ ProjectileName = traitArgs.ProjectileName })

	local limit = tuning.LimitWaves and tuning.MaxWaves or math.huge
	local fired = 0

	local ok, err = pcall(function()
		for _, unit in ipairs(caught) do
			local angle = game.GetAngleBetween({ DestinationId = unit.ObjectId, Id = hero.ObjectId })

			for i = 1, count do
				if fired >= limit then break end
				fired = fired + 1
				game.CreateProjectileFromUnit({
					Name = traitArgs.ProjectileName,
					Id = hero.ObjectId,
					Angle = angle,
					DestinationId = hero.ObjectId,
					FireFromTarget = true,
					DamageMultiplier = traitArgs.DamageMultiplier,
					ScaleMultiplier = scale,
					DataProperties = {
						StartFx = graphic,
						StartDelay = (i - 1) * mod.tuning.PoseidonSplash.WaveDelay,
					},
				})
			end

			game.ApplyForce({ Id = unit.ObjectId, Angle = angle, Speed = tuning.Knockback })
		end
	end)

	arterial_spray_end()
	if not ok then error(err) end
end


function mod.BreakerRushStart(weaponData, _args, _triggerArgs)
	print('[SWuBreakerDebug] start weapon=' .. tostring(weaponData and weaponData.Name))
	if weaponData and weaponData.Name == 'WeaponSprint' then
		if mod.tuning.BreakerRush.StartEndOnly or not mod.tuning.BreakerRush.Alt then return end
		if game.CheckCooldown('BoonEditBreakerRushTrail', stutter_step_interval(mod.tuning.BreakerRush.TrailInterval)) then
			breaker_rush_splash()
		end
		return
	end

	if game.SessionMapState.BoonEditBreakerRushStarted then
		game.thread(function()
			game.wait(mod.tuning.BreakerRush.ChainDelay, game.RoomThreadName)
			breaker_rush_splash()
		end)
	end

	breaker_rush_splash()
	game.SessionMapState.BoonEditBreakerRushStarted = true
end

function mod.BreakerRushEnd(args, triggerArgs)
	print('[SWuBreakerDebug] end started=' .. tostring(game.SessionMapState.BoonEditBreakerRushStarted))
	if not game.SessionMapState.BoonEditBreakerRushStarted then return end
	fire_breaker_rush_wave(args, triggerArgs)
end


once('BreakerRushDebug', function()
	for _, name in ipairs({ 'PoseidonSprintSplash', 'PoseidonSprintSpend', 'CheckPoseidonCastSplash', 'ResetPoseidonSprint' }) do
		modutil.mod.Path.Wrap(name, function(base, ...)
			print('[SWuBreakerDebug] vanilla ' .. name)
			return base(...)
		end)
	end
end)
