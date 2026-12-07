---@meta _


local SPRING = 'SteamBoon'
local STEAM = 'SteamBlast'


once('HotSpring', function()
	modutil.mod.Path.Wrap('CreateProjectileFromUnit', function(base, args)
		local id = base(args)
		hot_spring_spawned(args, id)
		return id
	end)

	if not boon_edit_on('HotSpring') then return end

	froth_allow_steam()

	local spring = game.TraitData[SPRING]
	spring.OnEnemyDamagedAction = nil
	spring.BoonEditSteamMultiplier = mod.tuning.HotSpring.DamageMultiplier
	spring.StatLines = { 'BoonEditHotSpringStatDisplay' }
	spring.ExtractValues = {
		{
			Key = 'BoonEditSteamMultiplier',
			ExtractAs = 'TooltipSteamDamage',
			Format = 'MultiplyByBase',
			BaseType = 'Projectile',
			BaseName = STEAM,
			BaseProperty = 'Damage',
		},
		{
			ExtractAs = 'Fuse',
			SkipAutoExtract = true,
			External = true,
			BaseType = 'ProjectileBase',
			BaseName = STEAM,
			BaseProperty = 'ImmunityDuration',
			DecimalPlaces = 2,
		},
		{
			ExtractAs = 'Duration',
			SkipAutoExtract = true,
			External = true,
			BaseType = 'ProjectileBase',
			BaseName = STEAM,
			BaseProperty = 'TotalFuse',
		},
	}
end)


local function hot_spring_held()
	return boon_edit_on('HotSpring') and game.HeroHasTrait(SPRING)
end


local function hot_spring_puddle(name)
	return name ~= nil and game.Contains(mod.tuning.HotSpring.FirePuddles, name)
end


local function hot_spring_live_vents()
	local session = game.SessionMapState
	local live = {}

	for _, vent in ipairs(session.BoonEditHotSpringVents or {}) do
		if game.ProjectileExists({ Id = vent.Id }) then
			table.insert(live, vent)
		elseif vent.AnchorId then
			game.Destroy({ Id = vent.AnchorId })
		end
	end

	session.BoonEditHotSpringVents = live
	return live
end


function hot_spring_vent(x, y)
	local hero = game.CurrentRun and game.CurrentRun.Hero
	if not hero then return true end

	local tuning = mod.tuning.HotSpring
	local vents = hot_spring_live_vents()
	local reach = tuning.MergeRadius * tuning.MergeRadius

	for _, vent in ipairs(vents) do
		local dx, dy = vent.X - x, vent.Y - y
		if dx * dx + dy * dy <= reach then
			game.RefreshProjectile({ Id = vent.Id })
			return true
		end
	end

	if #vents >= tuning.MaxClouds then return false end

	local anchorId = game.SpawnObstacle({ Name = 'InvisibleTarget', LocationX = x, LocationY = y })
	local id = game.CreateProjectileFromUnit({
		Name = STEAM,
		Id = hero.ObjectId,
		DestinationId = anchorId,
		FireFromTarget = true,
		DamageMultiplier = tuning.DamageMultiplier,
	})

	if not id then
		game.Destroy({ Id = anchorId })
		return true
	end

	table.insert(vents, { Id = id, AnchorId = anchorId, X = x, Y = y })
	return true
end


local function hot_spring_poll()
	local session = game.SessionMapState
	if session.BoonEditHotSpringPolling then return end
	session.BoonEditHotSpringPolling = true

	game.thread(function()
		while true do
			game.wait(mod.tuning.HotSpring.PollInterval, game.RoomThreadName)

			local waiting = session.BoonEditHotSpringWaiting or {}
			local still = {}
			if hot_spring_held() and hero_live() then
				for _, puddle in ipairs(waiting) do
					if game.ProjectileExists({ Id = puddle.Id }) and not hot_spring_vent(puddle.X, puddle.Y) then
						table.insert(still, puddle)
					end
				end
			end

			session.BoonEditHotSpringWaiting = still
			if #still == 0 then
				session.BoonEditHotSpringPolling = nil
				return
			end
		end
	end)
end


function hot_spring_spawned(args, id)
	if not id or type(args) ~= 'table' or not hot_spring_puddle(args.Name) then return end
	if not hot_spring_held() or not hero_live() then return end

	local hero = game.CurrentRun.Hero
	if args.Id ~= hero.ObjectId then return end

	local encounter = game.CurrentRun.CurrentRoom and game.CurrentRun.CurrentRoom.Encounter
	if encounter and encounter.BossKillPresentation then return end

	local from = args.FireFromTarget and args.DestinationId or args.Id
	local spot = from and game.GetLocation({ Id = from })
	if not spot then return end

	local x, y = spot.X + (args.OffsetX or 0), spot.Y + (args.OffsetY or 0)
	if hot_spring_vent(x, y) or not mod.tuning.HotSpring.WaitForRoom then return end

	local session = game.SessionMapState
	session.BoonEditHotSpringWaiting = session.BoonEditHotSpringWaiting or {}
	table.insert(session.BoonEditHotSpringWaiting, { Id = id, X = x, Y = y })
	hot_spring_poll()
end
