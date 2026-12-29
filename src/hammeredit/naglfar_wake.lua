---@meta _
---@diagnostic disable: lowercase-global


local TRAIT = 'SWuNaglfarWakeTrait'

local PLACEHOLDER_GUID = 'SWu-MoreDuosMod'
local PLACEHOLDER_ICON = PLACEHOLDER_GUID .. 'BoonIcons\\Placeholder'
local FALLBACK_ICON = 'Hammer_Lob_20'

local SESSION_KEYS = {
	'SprintActive', 'SprintStartTime', 'SprintSoundId', 'LastHestiaProjectileId',
	'PoseidonSprintSpent', 'AphroditeStartFired',
	'BoonEditBreakerRushStarted', 'BoonEditSmithyRushStarted', 'BoonEditPassionRushStarted',
}

local MAP_KEYS = {
	'BlinkDropTrail', 'SWuWaveBlinkActive', 'SWuSwornRun', 'zerp-More_Dash_BoonsSWuCrystalLink',
}

local TRAILS = {
	[_PLUGIN.guid .. '.BreakerRushStart'] = 'BreakerRush',
	[_PLUGIN.guid .. '.SmithyRushStart'] = 'SmithyRush',
	[_PLUGIN.guid .. '.PassionRushStart'] = 'PassionRush',
}

local GIGAROS_DASH = 'HadesDashSweepBoon'
local GIGAROS_FIRE = 'FireHadesSprintProjectile'

local START_AND_END = {
	[_PLUGIN.guid .. '.SWuFlutterTrail'] = true,
	[_PLUGIN.guid .. '.SWuVolcanicTrail'] = true,
}

local OWN_COOLDOWNS = {
	Interval = true,
	HeraSprintSuction = true,
	HeraCastPresentation = true,
	PoseidonFrontSprint = true,
	ZeusSprintZap = true,
}

local REDIRECTED = {
	GetDistance = { 'Id', 'DestinationId' },
	GetAngleBetween = { 'Id', 'DestinationId' },
	GetClosest = { 'Id' },
	GetClosestIds = { 'Id' },
	GetLocation = { 'Id' },
	SpawnObstacle = { 'DestinationId' },
	SpawnUnit = { 'DestinationId' },
	Attach = { 'DestinationId' },
	CreateAnimation = { 'DestinationId' },
	CreateAnimationsBetween = { 'Id', 'DestinationId' },
}


function naglfar_wake_hook()
	local wrap = modutil.mod.Path.Wrap

	for _, name in ipairs({ 'wait', 'waitUnmodified', 'waitUntil' }) do
		wrap(name, function(base, ...)
			return naglfar_wake_wait(base, ...)
		end)
	end

	wrap('thread', function(base, func, ...)
		return naglfar_wake_thread(base, func, ...)
	end)

	wrap('CheckCooldown', function(base, name, time, unmodified)
		return naglfar_wake_cooldown(base, name, time, unmodified)
	end)

	wrap('GetManaCost', function(base, ...)
		if naglfar_wake_pays_nothing() then return 0 end
		return base(...)
	end)

	wrap('PoseidonSprintSpend', function(base, victim, args, triggerArgs)
		return naglfar_wake_wave_hit(base, victim, args, triggerArgs)
	end)

	wrap('GetAngle', function(base, args)
		return naglfar_wake_angle(args) or base(args)
	end)

	for name, fields in pairs(REDIRECTED) do
		wrap(name, function(base, args)
			return base(naglfar_wake_redirect(args, fields))
		end)
	end

	wrap('CreateProjectileFromUnit', function(base, args)
		return naglfar_wake_projectile(base, args)
	end)
end


once('NaglfarWake', function()
	local trait = {
		Name = TRAIT,
		InheritFrom = { 'WeaponTrait', 'LobHammerTrait' },
		DebugOnly = false,
		Icon = FALLBACK_ICON,

		GameStateRequirements = {
			{
				Path = { 'CurrentRun', 'Hero', 'Weapons' },
				HasAll = { 'WeaponLob' },
			},
			{
				Path = { 'GameState', 'LastWeaponUpgradeName', 'WeaponLob' },
				IsAny = { 'LobGunAspect' },
			},
			{ FunctionName = _PLUGIN.guid .. '.NaglfarWakeDashHeld' },
		},
		CodexGameStateRequirements = {
			{ PathTrue = { 'GameState', 'WeaponsUnlocked', 'LobGunAspect' } },
		},

		OnProjectileCreationFunction = {
			ValidProjectiles = mod.tuning.NaglfarWake.Projectiles,
			ValidProjectilesLookup = game.ToLookup(mod.tuning.NaglfarWake.Projectiles),
			Name = _PLUGIN.guid .. '.NaglfarWake',
		},
	}

	game.TraitData[TRAIT] = trait
	game.ProcessDataInheritance(trait, game.TraitData)

	if boon_edit_configured('NaglfarWake') then
		mod.NaglfarWakeHooked = true
		naglfar_wake_hook()
	end
end)


local wakeRuns = setmetatable({}, { __mode = 'k' })
local wakeOwns = setmetatable({}, { __mode = 'k' })
local wakeFired = {}
local wakeActive = nil


local function wake_on()
	return mod.NaglfarWakeHooked == true and boon_edit_configured('NaglfarWake')
end


function naglfar_wake_sync()
	wakeFired = {}
	local trait = game.TraitData[TRAIT]
	if trait and boon_edit_mod_present(PLACEHOLDER_GUID) then trait.Icon = PLACEHOLDER_ICON end
	boon_edit_cross_list(TRAIT, 'WeaponUpgrade', wake_on())
end


function naglfar_wake_fired(triggerArgs)
	return triggerArgs ~= nil and wakeFired[triggerArgs.ProjectileId] ~= nil
end


local function wake_swap(target, held, keys, store)
	for _, key in ipairs(keys) do
		held[key] = target[key]
		target[key] = store[key]
	end
end


local function wake_enter(run)
	if wakeActive == run then return false end
	local over = run.Wake.Done or (run.EndsAt and game._worldTime >= run.EndsAt)
	run.Virtual.SprintActive = not over or nil
	run.Outer = wakeActive
	run.Session, run.Map = game.SessionMapState, game.MapState
	run.HeldSession, run.HeldMap = {}, {}
	wake_swap(run.Session, run.HeldSession, SESSION_KEYS, run.Virtual)
	wake_swap(run.Map, run.HeldMap, MAP_KEYS, run.Virtual)
	wakeActive = run
	return true
end


local function wake_leave(run)
	wake_swap(run.Session, run.Virtual, SESSION_KEYS, run.HeldSession)
	wake_swap(run.Map, run.Virtual, MAP_KEYS, run.HeldMap)
	wakeActive = run.Outer
	run.Outer = nil
end


local function wake_call(run, func, ...)
	local co = coroutine.running()
	local before = wakeRuns[co]
	wakeRuns[co] = run
	local owned = wakeOwns[co]
	wakeOwns[co] = wake_enter(run)

	local ok, err = pcall(func, ...)

	if wakeOwns[co] then wake_leave(run) end
	wakeOwns[co] = owned
	wakeRuns[co] = before
	if not ok then error(err, 0) end
end


local function wake_run()
	if next(wakeRuns) == nil then return nil end
	return wakeRuns[coroutine.running()]
end


function naglfar_wake_wait(base, ...)
	local run = wake_run()
	if not run then return base(...) end

	local co = coroutine.running()
	if wakeOwns[co] then wake_leave(run) end
	base(...)
	wakeOwns[co] = wake_enter(run)
end


function naglfar_wake_thread(base, func, ...)
	local run = wake_run()
	if not run or type(func) ~= 'function' then return base(func, ...) end

	local args = table.pack(...)
	return base(function()
		wake_call(run, func, table.unpack(args, 1, args.n))
	end)
end


function naglfar_wake_redirect(args, fields)
	local run = wake_run()
	local anchorId = run and run.Wake.AnchorId
	if not anchorId or type(args) ~= 'table' then return args end

	local heroId = game.CurrentRun.Hero.ObjectId
	local copy = nil
	for _, field in ipairs(fields) do
		if args[field] == heroId then
			copy = copy or game.ShallowCopyTable(args)
			copy[field] = anchorId
		end
	end
	return copy or args
end


function naglfar_wake_angle(args)
	local run = wake_run()
	if not run or not run.Wake.AnchorId or type(args) ~= 'table' or args.Id ~= game.CurrentRun.Hero.ObjectId then return nil end
	return run.Wake.Heading
end


function naglfar_wake_cooldown(base, name, time, unmodified)
	local run = OWN_COOLDOWNS[name] and wake_run()
	if not run or not time or time <= 0 then return base(name, time, unmodified) end

	local now = unmodified and game._worldTimeUnmodified or game._worldTime
	local last = run.Cooldowns[name]
	if last and now <= last + time then return false end
	run.Cooldowns[name] = now
	return true
end


function naglfar_wake_pays_nothing()
	return wake_run() ~= nil
end


function naglfar_wake_projectile(base, args)
	local run = wake_run()
	local anchorId = run and run.Wake.AnchorId
	if not anchorId or type(args) ~= 'table' then return base(args) end

	local heroId = game.CurrentRun.Hero.ObjectId
	if args.Id ~= heroId then return base(args) end

	args = game.ShallowCopyTable(args)
	local fromHero = args.DestinationId == heroId
	local unplaced = not args.DestinationId and not args.FireFromId and not args.ProjectileDestinationId
	if fromHero or unplaced then
		args.DestinationId = anchorId
		args.FireFromTarget = true
		args.Angle = args.Angle or run.Wake.Heading
	elseif args.FireFromId == heroId or (not args.FireFromId and not args.FireFromTarget) then
		args.FireFromId = anchorId
	end

	local properties = args.DataProperties
	local follows = type(properties) == 'table' and properties.AttachToOwner
	if follows == nil or type(properties) ~= 'table' then
		follows = game.GetBaseDataValue({ Type = 'Projectile', Name = args.Name, Property = 'AttachToOwner' })
	end
	if follows then
		args.DataProperties = game.ShallowCopyTable(properties) or {}
		args.DataProperties.AttachToOwner = false
	end

	local id = base(args)
	if id then
		wakeFired[id] = run
		if follows then game.AttachProjectiles({ Ids = { id }, DestinationId = anchorId }) end
	end
	return id
end


function naglfar_wake_wave_hit(base, victim, args, triggerArgs)
	local run = triggerArgs and wakeFired[triggerArgs.ProjectileId]
	if not run then return base(victim, args, triggerArgs) end
	if run.Virtual.PoseidonSprintSpent then return end

	wake_call(run, base, victim, args, triggerArgs)
	run.SpentAt = game._worldTime
end


local function wake_new_run(wake)
	return { Wake = wake, Virtual = { SprintStartTime = -999 }, Cooldowns = {} }
end


local function wake_launch(run, name, ...)
	run.Live = true
	local args = table.pack(...)
	game.thread(function()
		wake_call(run, game.CallFunctionName, name, table.unpack(args, 1, args.n))
		run.Live = false
	end)
end


local function wake_sprint(name, weaponName, args)
	return function(source, wake)
		source.Run = source.Run or wake_new_run(wake)
		local run = source.Run
		if run.SpentAt and game._worldTime >= run.SpentAt + mod.tuning.NaglfarWake.WaveRearm then
			run.Virtual.PoseidonSprintSpent = nil
			run.SpentAt = nil
		end
		if weaponName then
			wake_launch(run, name, { Name = weaponName }, args, {})
		else
			wake_launch(run, name, game.ShallowCopyTable(args), {})
		end
		return mod.tuning.NaglfarWake.SprintInterval
	end
end


local function wake_dash_interval(name)
	if name == GIGAROS_FIRE then return mod.tuning.NaglfarWake.GigarosInterval end

	local tuning = TRAILS[name] and mod.tuning[TRAILS[name]]
	local interval = tuning and tuning.TrailInterval
	if type(interval) == 'number' and interval > 0 then return interval end
	return mod.tuning.NaglfarWake.DashInterval
end


local function wake_dash(name, args)
	return function(source, wake)
		if source.Run and source.Run.Live then return 0 end
		source.Run = wake_new_run(wake)
		wake_launch(source.Run, name, { Name = 'WeaponBlink' }, args, {})
		return wake_dash_interval(name)
	end
end


local function wake_trail(name, args)
	return function(source, wake)
		if source.Run and source.Run.Live then return 0 end
		source.Run = wake_new_run(wake)
		if START_AND_END[name] then source.Run.EndsAt = game._worldTime + mod.tuning.NaglfarWake.TrailSpan end
		wake_launch(source.Run, name, args)
		return 0
	end
end


local function wake_storm(args)
	return function(source, wake)
		local hero = game.CurrentRun.Hero
		source.Ids = source.Ids or {}
		for i, name in ipairs(args.ProjectileNames or {}) do
			if source.Ids[i] and game.ProjectileExists({ Id = source.Ids[i] }) then
				game.RefreshProjectile({ Ids = { source.Ids[i] } })
			else
				source.Ids[i] = game.CreateProjectileFromUnit({
					Name = name,
					Id = hero.ObjectId,
					DestinationId = wake.AnchorId,
					FireFromTarget = true,
					DamageMultiplier = args.DamageMultiplier,
					BlastRadiusModifier = args.BlastRadiusMultiplier,
					DataProperties = { AttachToOwner = false },
				})
				if source.Ids[i] then
					game.AttachProjectiles({ Ids = { source.Ids[i] }, DestinationId = wake.AnchorId })
				end
			end
		end
		return mod.tuning.NaglfarWake.StormRefresh
	end
end


local function wake_effects(action)
	return function(_, wake)
		local tuning = mod.tuning.NaglfarWake
		local foeIds = game.GetClosestIds({
			Id = wake.AnchorId,
			DestinationName = 'EnemyTeam',
			StopsProjectiles = true,
			IgnoreInvulnerable = true,
			IgnoreHomingIneligible = true,
			PreciseCollision = true,
			Distance = tuning.EffectRadius,
		})
		if game.IsEmpty(foeIds) then return tuning.SprintInterval end

		local names = game.ShallowCopyTable(action.EffectNames) or {}
		if action.EffectName then table.insert(names, action.EffectName) end
		for _, name in ipairs(names) do
			game.ApplyEffect({
				DestinationIds = foeIds,
				Id = game.CurrentRun.Hero.ObjectId,
				EffectName = name,
				DataProperties = game.MergeTables(game.EffectData[name].EffectData, action.Args),
			})
		end
		return tuning.SprintInterval
	end
end


local function wake_fired_source(action)
	local name, args = action.FunctionName, action.FunctionArgs or {}
	if name == 'DemeterSprintBlast' then return wake_storm(args) end
	if name == 'PoseidonSprintSplash' then
		args = game.ShallowCopyTable(args)
		args.SprintSound = nil
	end

	local modded = name:find('.', 1, true)
	if not modded and game.Contains(action.ValidWeapons or {}, 'WeaponSprint') then
		return wake_sprint(name, 'WeaponSprint', args)
	end
	return wake_dash(name, args)
end


local function wake_fires_on_dash(action)
	return mod.tuning.NaglfarWake.SprintBoons or game.Contains(action.ValidWeapons or {}, 'WeaponBlink')
end


local function wake_sources(hero)
	local sprintBoons = mod.tuning.NaglfarWake.SprintBoons
	local sources = {}
	for _, trait in ipairs(hero and hero.Traits or {}) do
		local trail = trait[MORE_DASH_ON_SPRINT]
		if type(trail) == 'table' and trail.FunctionName then
			table.insert(sources, { Fire = wake_trail(trail.FunctionName, trail.FunctionArgs) })
		end

		if trait.Slot == 'Rush' or trait.Name == GIGAROS_DASH then
			local fired, sprint, blink = trait.OnWeaponFiredFunctions, trait.OnSprintAction, trait.OnBlinkEndAction
			if fired and fired.FunctionName and wake_fires_on_dash(fired) then
				table.insert(sources, { Fire = wake_fired_source(fired) })
			end
			if sprintBoons and sprint and sprint.FunctionName and sprint.RunOnce then
				table.insert(sources, { Fire = wake_sprint(sprint.FunctionName, nil, sprint.Args or {}) })
			elseif sprintBoons and sprint and not sprint.FunctionName then
				table.insert(sources, { Fire = wake_effects(sprint) })
			end
			if blink and blink.FunctionName and not fired and not sprint then
				table.insert(sources, { Fire = wake_sprint(blink.FunctionName, nil, blink.FunctionArgs or {}) })
			end
		end
	end
	return sources
end


function mod.NaglfarWakeDashHeld()
	return #wake_sources(game.CurrentRun and game.CurrentRun.Hero) > 0
end


local function wake_haste(projectileId)
	if not mod.tuning.NaglfarWake.SprintBoons then return end

	local base = game.GetBaseDataValue({ Type = 'Weapon', Name = 'WeaponSprint', Property = 'SelfVelocityCap' })
	if type(base) ~= 'number' or base <= 0 then return end

	local bonus = 0
	for _, trait in ipairs(game.CurrentRun.Hero.Traits) do
		for _, change in pairs(trait.Slot == 'Rush' and trait.PropertyChanges or {}) do
			if change.WeaponProperty == 'SelfVelocityCap' and change.ChangeType == 'Add'
				and type(change.ChangeValue) == 'number' then
				bonus = bonus + change.ChangeValue
			end
		end
	end
	if bonus <= 0 then return end
	game.SetProjectileProperty({ ProjectileId = projectileId, Property = 'SpeedMultiplier', Value = 1 + bonus / base })
end


local function wake_spot(projectileId)
	if not game.ProjectileExists({ Id = projectileId }) then return nil end
	local spot = game.GetLocation({ Id = projectileId, IsProjectile = true })
	if type(spot) ~= 'table' or not spot.X or not spot.Y then return nil end
	return spot
end


local function wake_follow(wake, projectileId, sources)
	local tuning = mod.tuning.NaglfarWake
	local hero, map = game.CurrentRun.Hero, game.MapState
	local last = wake_spot(projectileId)
	if not last then return end

	wake.Heading = game.GetAngle({ Id = hero.ObjectId }) or 0
	wake.AnchorId = game.SpawnObstacle({ Name = 'BlankObstacle', Group = 'Standing', LocationX = last.X, LocationY = last.Y })

	while game.MapState == map and hero_live() do
		local spot = wake_spot(projectileId)
		if not spot then break end

		local dx, dy = spot.X - last.X, spot.Y - last.Y
		if dx * dx + dy * dy > 1 then
			wake.Heading = math.deg(math.atan2(-dy, dx)) % 360
			game.Teleport({ Id = wake.AnchorId, OffsetX = spot.X, OffsetY = spot.Y })
			last = spot
		end

		for _, source in ipairs(sources) do
			if game._worldTime >= (source.NextAt or 0) then
				source.NextAt = game._worldTime + source:Fire(wake)
			end
		end
		game.wait(tuning.FollowInterval, game.RoomThreadName)
	end

	wake.Done = true
	game.wait(tuning.AnchorLinger, game.RoomThreadName)
	local anchorId = wake.AnchorId
	wake.AnchorId = nil
	game.Destroy({ Id = anchorId })
end


function mod.NaglfarWake(triggerArgs)
	local projectileId = triggerArgs and triggerArgs.ProjectileId
	if not projectileId or not wake_on() or not hero_live() then return end

	local sources = wake_sources(game.CurrentRun.Hero)
	if #sources == 0 then return end

	wake_haste(projectileId)
	game.thread(wake_follow, {}, projectileId, sources)
end
