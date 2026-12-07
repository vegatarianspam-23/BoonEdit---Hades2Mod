---@meta _


local FIG_LEAF_TRAITS = { 'SkipEncounterKeepsake', 'PersistentDionysusSkipKeepsake' }


once('FigLeaf', function()
	if not boon_edit_on('FigLeaf') then return end

	for _, traitName in ipairs(FIG_LEAF_TRAITS) do
		local trait = game.TraitData[traitName]
		if trait then
			trait.Using = trait.Using or {}
			trait.Using.ObstacleName = trait.Using.ObstacleName or {}
			if not game.Contains(trait.Using.ObstacleName, mod.tuning.FigLeaf.Drink) then
				table.insert(trait.Using.ObstacleName, mod.tuning.FigLeaf.Drink)
			end
		end
	end

	modutil.mod.Path.Wrap('ProcessDionysusSkip', function(base, sourceTrait)
		base(sourceTrait)
		fig_leaf_skipped()
	end)

	modutil.mod.Path.Wrap('StartRoom', function(base, currentRun, currentRoom)
		fig_leaf_leftovers(currentRun, currentRoom)
		return base(currentRun, currentRoom)
	end)
end)


local function fig_leaf_fountain(id)
	local tuning = mod.tuning.FigLeaf
	return {
		Name = 'SWuFigLeafFountain',
		ObjectId = id,
		UseText = 'UseFountainHeal',
		UseSound = '/Leftovers/Menu Sounds/AscensionConfirm',
		OnUsedFunctionName = _PLUGIN.guid .. '.FigLeafFountainUse',
		HealFraction = tuning.HealFraction,
		DestroyGroupOnUse = 'SWuFigLeafFountainLights',
		RefreshExtractValuesOnApproach = true,
		ExtractValues = {
			{ Key = 'HealFraction', ExtractAs = 'TooltipHeal', Format = 'PercentPlayerHealthFountain' },
		},
		OnUsedVoiceLines = {
			[1] = { GlobalVoiceLines = 'UsedFountainVoiceLines' },
		},
	}
end


local function fig_leaf_spots(hero, count)
	local tuning = mod.tuning.FigLeaf
	local spots = {}

	local points = game.GetClosestIds({
		Id = hero.ObjectId, DestinationNames = 'SpawnPoints', Distance = tuning.MaxRange,
		MinDistance = tuning.MinRange, ScaleY = 0.6, RequiredLocationUnblocked = true,
	}) or {}
	local taken = game.SessionMapState.OccupiedSpawnPoints or {}
	for _, point in ipairs(points) do
		if #spots >= count then break end
		if not taken[point] then table.insert(spots, { DestinationId = point }) end
	end

	local where = game.GetLocation({ Id = hero.ObjectId })
	local start = game.RandomFloat(0, 360)
	local missing = count - #spots
	for i = 1, missing do
		local angle = math.rad(start + (i - 1) * 360 / missing)
		table.insert(spots, {
			LocationX = where.X + math.cos(angle) * tuning.Spread,
			LocationY = where.Y + math.sin(angle) * tuning.Spread * 0.6,
		})
	end

	return spots
end


function fig_leaf_spawn(count)
	local hero = game.CurrentRun and game.CurrentRun.Hero
	if not hero or hero.IsDead or count <= 0 then return end

	local tuning = mod.tuning.FigLeaf
	game.LoadPackages({ Names = tuning.Packages, IgnoreAssert = true })

	for _, spot in ipairs(fig_leaf_spots(hero, count)) do
		local id = game.SpawnObstacle({
			Name = tuning.Drink,
			Group = 'Standing',
			DestinationId = spot.DestinationId,
			LocationX = spot.LocationX,
			LocationY = spot.LocationY,
			ForceToValidLocation = true,
		})
		if id then
			game.SetupObstacle(fig_leaf_fountain(id))
			game.UseableOn({ Id = id })
			game.PlaySound({ Name = tuning.SpawnSound, Id = id, ManagerCap = 46 })
			game.CreateAnimation({ Name = tuning.SpawnVfx, DestinationId = id })
		end
	end
end


function fig_leaf_skipped()
	if not boon_edit_on('FigLeaf') then return end

	local room = game.CurrentRun and game.CurrentRun.CurrentRoom
	if not room or room.SWuFigLeafFountain then return end
	room.SWuFigLeafFountain = true

	game.thread(function()
		game.wait(mod.tuning.FigLeaf.SpawnDelay, game.RoomThreadName)
		if game.CurrentRun and game.CurrentRun.CurrentRoom == room then
			fig_leaf_spawn(1)
		end
	end)
end


function fig_leaf_leftovers(currentRun, currentRoom)
	if not boon_edit_on('FigLeaf') then return end
	if not currentRun or not currentRoom or currentRun.SWuFigLeafLeftovers then return end

	local tuning = mod.tuning.FigLeaf
	if not game.Contains(tuning.FinalPreBossRooms, currentRoom.Name) then return end

	local skip = game.GetHeroTrait('PersistentDionysusSkipKeepsake')
	local count = skip and skip.RemainingUses or 0
	if type(count) ~= 'number' or count <= 0 then return end

	currentRun.SWuFigLeafLeftovers = true
	skip.RemainingUses = 0
	skip.CustomTrayText = 'PersistentDionysusSkipKeepsake_NoBiomes'
	game.UpdateTraitNumber(skip)

	game.thread(function()
		game.wait(tuning.LeftoverDelay, game.RoomThreadName)
		if game.CurrentRun and game.CurrentRun.CurrentRoom == currentRoom then
			fig_leaf_spawn(count)
		end
	end)
end


---@diagnostic disable-next-line: unused-local
function mod.FigLeafFountainUse(used, args, user)
	local id = used and used.ObjectId
	if not id then return end

	game.thread(function()
		game.wait(0.15)
		game.CreateAnimation({ Name = 'ItemConsumeFx', DestinationId = id })
		game.SetAlpha({ Id = id, Fraction = 0, Duration = 0.2 })
	end)

	game.UseHealthFountain(used, user)
	game.MapState.ActiveObstacles[id] = nil
	game.Destroy({ Id = id })
end
