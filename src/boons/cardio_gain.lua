---@meta _


once('CardioGainSprintMana', function()
	if not boon_edit_on('CardioGain') then return end

	game.TraitData.HestiaManaBoon.OnSprintAction = {
		FunctionName = _PLUGIN.guid .. '.CardioGainSprintMana',
		RunOnce = true,
		Args = {},
	}
end)


local cardio_gain_sprint_tick_seconds = 0.1
local cardio_gain_sprint_carry = 0

local function cardio_gain_hit_mana()
	local trait = game.GetHeroTrait('HestiaManaBoon')
	local action = trait and trait.OnEnemyDamagedAction
	local mana = action and action.Args and action.Args.ManaGain
	if type(mana) ~= 'number' then return 0 end
	return mana
end

---@diagnostic disable-next-line: unused-local
function mod.CardioGainSprintMana(args, triggerArgs)
	if not boon_edit_on('CardioGain') then return end

	local secondsPerHit = mod.tuning.CardioGain.SprintSecondsPerHit
	if type(secondsPerHit) == 'number' and secondsPerHit > 0 then
		cardio_gain_sprint_carry = cardio_gain_sprint_carry + cardio_gain_hit_mana() * cardio_gain_sprint_tick_seconds / secondsPerHit
		local whole = math.floor(cardio_gain_sprint_carry)
		if whole > 0 then
			cardio_gain_sprint_carry = cardio_gain_sprint_carry - whole
			game.ManaDelta(whole)
		end
	end

	local hero = game.CurrentRun and game.CurrentRun.Hero
	if hero then
		game.CreateAnimation({ Name = 'FireFootstepL', DestinationId = hero.ObjectId, OffsetX = -20 })
		game.CreateAnimation({ Name = 'FireFootstepR', DestinationId = hero.ObjectId, OffsetX = 20 })
	end
end
