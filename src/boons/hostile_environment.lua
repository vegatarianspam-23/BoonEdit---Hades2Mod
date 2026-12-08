---@meta _


once('HostileEnvironmentHunters', function()
	if not boon_edit_on('HostileEnvironment') then return end

	local duo = game.TraitData.SelfCastBoon
	duo.OnProjectileArmFunction = nil
	duo.OnWeaponFiredFunctions = nil
	duo.OnWeaponChargeCanceledFunctions = nil
	duo.PropertyChanges = nil
	duo.AddOutgoingDamageModifiers = nil
	duo.StatLines = { 'BoonEditHuntingDurationStatDisplay' }
	duo.HuntingDurationMultiplier = mod.tuning.HostileEnvironment.DurationMultiplier
	duo.ExtractValues = with_keyword_extracts({
		{ Key = 'HuntingDurationMultiplier', ExtractAs = 'TooltipHuntingDuration', Format = 'PercentDelta' },
	}, 'SlowField', 'BladeRift')

	modutil.mod.Path.Wrap('CreateProjectileFromUnit', function(base, args)
		if not hostile_environment_hunts(args) then return base(args) end
		return hostile_environment_hunter(base, args)
	end)
end)


function hostile_environment_on()
	return boon_edit_on('HostileEnvironment') and hero_has_trait_raw('SelfCastBoon')
end


local HUNT_INTERVAL = 0.1

local hunterLookup = nil
local riftLookup = nil
local movingLookup = nil
local orbitLookup = nil
local spawningGale = false
mod.HuntingProjectiles = mod.HuntingProjectiles or {}

local function hostile_environment_lookups()
	if hunterLookup then return end
	local tuning = mod.tuning.HostileEnvironment
	hunterLookup = {}
	local lists = { tuning.Rifts, tuning.Storms }
	if tuning.CycloneHunts then table.insert(lists, tuning.CycloneStorms) end
	for _, list in ipairs(lists) do
		for _, name in ipairs(list) do hunterLookup[name] = true end
	end
	riftLookup = game.ToLookup(tuning.Rifts)
	movingLookup = game.ToLookup(tuning.MovingStorms)
	orbitLookup = game.ToLookup(tuning.OrbitingStorms)
end

function hostile_environment_hunts(args)
	if spawningGale or type(args) ~= 'table' or not args.Name then return false end
	hostile_environment_lookups()
	if not hunterLookup[args.Name] then return false end
	return hostile_environment_on()
end

function hostile_environment_is_hunting(projectileId)
	return projectileId ~= nil and mod.HuntingProjectiles[projectileId] ~= nil
end


local function hostile_environment_gale()
	for _, name in ipairs(mod.tuning.HostileEnvironment.GaleTraits) do
		local trait = game.GetHeroTrait(name)
		local fired = trait and trait.OnWeaponFiredFunctions
		local args = fired and fired.FunctionArgs
		local projectile = args and args.ProjectileNames and args.ProjectileNames[1]
		if projectile then
			local multiplier = args.DamageMultiplier
			if type(multiplier) ~= 'number' then multiplier = 1 end
			return projectile, multiplier
		end
	end
end


local function hostile_environment_room()
	return game.CurrentRun and game.CurrentRun.CurrentRoom
end

local function hostile_environment_cluster()
	local cluster = mod.HuntingCluster
	if not cluster then return nil end
	if cluster.Room ~= hostile_environment_room()
		or (game._worldTime or 0) - (cluster.Heartbeat or 0) > 1
		or not game.IdExists({ Id = cluster.AnchorId }) then
		mod.HuntingCluster = nil
		return nil
	end
	return cluster
end

local function hostile_environment_ensure(location)
	local solo = mod.tuning.HostileEnvironment.Independent == true
	local cluster = not solo and hostile_environment_cluster()
	if cluster then return cluster, false end
	cluster = {
		AnchorId = game.SpawnObstacle({ Name = 'InvisibleTarget', LocationX = location.X, LocationY = location.Y }),
		Members = {},
		Room = hostile_environment_room(),
		Heartbeat = game._worldTime or 0,
		Solo = solo,
	}
	if not solo then mod.HuntingCluster = cluster end
	return cluster, true
end

local function hostile_environment_join(ids, location)
	local cluster, fresh = hostile_environment_ensure(location)
	local member = { Ids = ids }
	if not fresh then
		member.FeederId = game.SpawnObstacle({ Name = 'InvisibleTarget', LocationX = location.X, LocationY = location.Y })
	end
	cluster.Members[ids[1]] = member
	game.AttachProjectiles({ Ids = ids, DestinationId = member.FeederId or cluster.AnchorId })
	if fresh then game.thread(hostile_environment_hunt, cluster) end
end

local function hostile_environment_origin(args)
	local location = args.DestinationId and game.GetLocation({ Id = args.DestinationId })
	if location then return location end
	local hero = game.CurrentRun and game.CurrentRun.Hero
	return hero and game.GetLocation({ Id = hero.ObjectId })
end

local function hostile_environment_orbiter(base, args, duration)
	local origin = hostile_environment_origin(args)
	if not origin then return base(args) end

	local cluster, fresh = hostile_environment_ensure(origin)
	local orbiter = game.ShallowCopyTable(args)
	orbiter.DestinationId = cluster.AnchorId
	orbiter.DataProperties = game.MergeTables(game.ShallowCopyTable(args.DataProperties or {}), {
		TotalFuse = duration,
		AttachToOwner = false,
	})

	local orbiterId = base(orbiter)
	if orbiterId then
		cluster.Members[orbiterId] = { Ids = { orbiterId }, Orbit = true }
		mod.HuntingProjectiles[orbiterId] = orbiterId
	end
	if fresh then game.thread(hostile_environment_hunt, cluster) end
	return orbiterId
end


function hostile_environment_hunter(base, args)
	local tuning = mod.tuning.HostileEnvironment

	local fuse = (args.DataProperties and args.DataProperties.TotalFuse)
		or game.GetBaseDataValue({ Type = 'Projectile', Name = args.Name, Property = 'TotalFuse' })
	if type(fuse) ~= 'number' or fuse <= 0 then fuse = 3 end
	local duration = fuse * tuning.DurationMultiplier

	if orbitLookup[args.Name] then return hostile_environment_orbiter(base, args, duration) end

	local frostRift = tuning.RiftsCarryGale and riftLookup[args.Name]

	local hunter = game.ShallowCopyTable(args)
	local data = {
		TotalFuse = duration,
		AttachToOwner = false,
	}
	if movingLookup[args.Name] then
		data.Speed = 0
		data.Acceleration = 0
	end
	hunter.DataProperties = game.MergeTables(game.ShallowCopyTable(args.DataProperties or {}), data)
	if frostRift then
		hunter.ThingProperties = game.MergeTables(game.ShallowCopyTable(args.ThingProperties or {}), {
			Graphic = tuning.RiftFx.In,
			AttachedAnim = tuning.RiftFx.Shadow,
		})
	end

	local hunterId = base(hunter)
	if not hunterId then return hunterId end

	local location = game.GetLocation({ IsProjectile = true, Id = hunterId })
	if not location then return hunterId end

	local ids = { hunterId }

	local hero = game.CurrentRun.Hero
	local galeName, galeMultiplier = hostile_environment_gale()
	if frostRift and galeName and hero then
		local galeAnchor = game.SpawnObstacle({ Name = 'InvisibleTarget', LocationX = location.X, LocationY = location.Y })
		spawningGale = true
		local ok, galeId = pcall(game.CreateProjectileFromUnit, {
			Name = galeName,
			Id = hero.ObjectId,
			DestinationId = galeAnchor,
			FireFromTarget = true,
			DamageMultiplier = galeMultiplier,
			BlastRadiusModifier = args.BlastRadiusModifier,
			DataProperties = { AttachToOwner = false, IgnoreCancelAttachedProjectiles = true, TotalFuse = duration },
		})
		spawningGale = false
		game.Destroy({ Id = galeAnchor })
		if ok and galeId then table.insert(ids, galeId) end
	end

	for _, id in ipairs(ids) do mod.HuntingProjectiles[id] = hunterId end
	hostile_environment_join(ids, location)
	return hunterId
end


local function hostile_environment_release(member)
	local leftover = {}
	for i = 2, #member.Ids do
		if game.ProjectileExists({ Id = member.Ids[i] }) then table.insert(leftover, member.Ids[i]) end
	end
	if #leftover > 0 then game.ExpireProjectiles({ ProjectileIds = leftover }) end
	for _, id in ipairs(member.Ids) do mod.HuntingProjectiles[id] = nil end
	if member.FeederId then game.Destroy({ Id = member.FeederId }) end
end

local function hostile_environment_tend(cluster, hunting)
	local tuning = mod.tuning.HostileEnvironment
	local anyLeft = false

	for hunterId, member in pairs(cluster.Members) do
		if not game.ProjectileExists({ Id = hunterId }) then
			hostile_environment_release(member)
			cluster.Members[hunterId] = nil
		else
			anyLeft = true
			if member.FeederId then
				if game.GetDistance({ Id = member.FeederId, DestinationId = cluster.AnchorId }) <= tuning.ConvergeRadius then
					game.Destroy({ Id = member.FeederId })
					member.FeederId = nil
				elseif hunting or not tuning.HoldWhenNoFoes then
					game.Move({ Id = member.FeederId, DestinationId = cluster.AnchorId, Speed = tuning.SeekSpeed })
				else
					game.Stop({ Id = member.FeederId })
				end
			end
			if not member.Orbit then
				game.AttachProjectiles({ Ids = member.Ids, DestinationId = member.FeederId or cluster.AnchorId })
			end
		end
	end

	return anyLeft
end


function hostile_environment_is_foe(enemy)
	if not enemy or enemy.IsDead or enemy.SkipModifiers or enemy.AlwaysTraitor then return false end
	if not enemy.TriggersOnHitEffects or not enemy.ObjectId then return false end
	return not game.IsUntargetable({ Id = enemy.ObjectId })
end

local function hostile_environment_in_range(enemy)
	local range = mod.tuning.HostileEnvironment.HuntRange
	local hero = game.CurrentRun and game.CurrentRun.Hero
	if type(range) ~= 'number' or range <= 0 or not hero or not hero.ObjectId then return true end
	return game.GetDistance({ Id = hero.ObjectId, DestinationId = enemy.ObjectId }) <= range
end

function hostile_environment_target(anchorId)
	local closestId, closestDistance = nil, nil
	local outOfRange = false
	for _, enemy in pairs(game.ShallowCopyTable(game.ActiveEnemies or {})) do
		if hostile_environment_is_foe(enemy) then
			if hostile_environment_in_range(enemy) then
				local distance = game.GetDistance({ Id = anchorId, DestinationId = enemy.ObjectId })
				if not closestDistance or distance < closestDistance then
					closestId, closestDistance = enemy.ObjectId, distance
				end
			else
				outOfRange = true
			end
		end
	end
	return closestId, closestDistance, outOfRange
end


function hostile_environment_hunt(cluster)
	local tuning = mod.tuning.HostileEnvironment
	local speed = tuning.SeekSpeed
	local anchorId = cluster.AnchorId

	while game.IdExists({ Id = anchorId }) and (cluster.Solo or mod.HuntingCluster == cluster) do
		cluster.Heartbeat = game._worldTime or 0
		local targetId, distance, outOfRange = hostile_environment_target(anchorId)
		local hunting = targetId ~= nil
		if not hostile_environment_tend(cluster, hunting) then break end

		if hunting then
			if distance < speed * HUNT_INTERVAL then
				game.Move({ Id = anchorId, DestinationId = targetId, Duration = HUNT_INTERVAL })
			else
				game.Move({ Id = anchorId, DestinationId = targetId, Speed = speed })
			end
		elseif tuning.HoldWhenNoFoes or outOfRange then
			game.Stop({ Id = anchorId })
		end
		game.wait(HUNT_INTERVAL, game.RoomThreadName)
	end

	for hunterId, member in pairs(cluster.Members) do
		hostile_environment_release(member)
		cluster.Members[hunterId] = nil
	end
	if mod.HuntingCluster == cluster then mod.HuntingCluster = nil end
	game.Destroy({ Id = anchorId })
end
