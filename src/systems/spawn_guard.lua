---@meta _
---@diagnostic disable: lowercase-global


local GUARD_STEP = 0.5
local GUARD_STUCK_TIME = 2


local function spawn_guard_stuck(room, encounter)
	return encounter.InProgress
		and game.HasWaitUntil('RequiredEnemyKilled')
		and game.IsEmpty(game.RequiredKillEnemies)
		and game.IsEmpty(game.SessionMapState.ProjectilesCarryingSpawns)
		and game.GetRemainingSpawns(game.CurrentRun, room, encounter) > 0
end


function spawn_guard_watch(room, encounter, state)
	local stuckTime = 0
	while not state.Done and game.CurrentRun.CurrentRoom == room do
		game.wait(GUARD_STEP, 'BoonEditSpawnGuard')
		if state.Done or game.CurrentRun.CurrentRoom ~= room then return end

		stuckTime = spawn_guard_stuck(room, encounter) and stuckTime + GUARD_STEP or 0
		if stuckTime >= GUARD_STUCK_TIME then
			print('[' .. _PLUGIN.guid .. '] spawn guard woke ' .. tostring(encounter.Name) ..
				', active=' .. tostring(game.GetActiveEnemyCount(encounter)))
			stuckTime = 0
			game.notifyExistingWaiters('RequiredEnemyKilled')
		end
	end
end


once('SpawnGuard', function()
	modutil.mod.Path.Wrap('HandleEnemySpawns', function(base, encounter, ...)
		local state = { Done = false }
		game.thread(spawn_guard_watch, game.CurrentRun.CurrentRoom, encounter, state)
		local result = base(encounter, ...)
		state.Done = true
		return result
	end)
end)
