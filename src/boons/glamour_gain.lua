---@meta _


boon_patch('GlamourGain', 'AphroditeManaBoon', function(glamour)
	glamour.SetupFunction.Name = _PLUGIN.guid .. '.GlamourGainPulse'

	glamour.SetupFunction.RequiredContext = nil

	glamour.SetupFunction.Args.Interval = game.EffectData.WeakEffect.EffectData.Duration

	glamour.SetupFunction.Args.ActiveFx = nil
	glamour.SetupFunction.Args.ManaRegenStartFx = nil

	glamour.StatLines = { 'BoonEditGlamourManaStatDisplay' }
end)


local GLAMOUR_PULSE_FX = 'AphroditeDashNova'

local GLAMOUR_UNLIMITED_RANGE = 3000

function glamour_pulse_active()
	if training_grounds() then return true end

	local room = game.CurrentRun and game.CurrentRun.CurrentRoom
	if not room then return false end
	if game.IsCombatEncounterActive(game.CurrentRun) then return true end
	if not room.Encounter then return true end
	if room.Encounter.DelayedStart and room.Encounter.StartTime then return true end
	return not game.IsEmpty(game.MapState.AggroedUnits)
end

glamour_carried = glamour_carried or 0

function glamour_restore(amount)
	glamour_carried = glamour_carried + amount
	local whole = math.floor(glamour_carried)
	if whole > 0 then
		glamour_carried = glamour_carried - whole
		game.ManaDelta(whole, { Silent = false, SWuManaDrip = true })
	end
end

function glamour_weak_effect(effectName)
	if effectName == 'WeakEffect' then return true end
	local data = effectName and game.EffectData[effectName]
	return data ~= nil and (data.EffectGroup == 'Weak' or data.DisplaySuffix == 'Weak')
end

function glamour_mana_regen()
	local trait = game.GetHeroTrait('AphroditeManaBoon')
	local args = trait and trait.SetupFunction and trait.SetupFunction.Args
	local regen = args and args.ManaRegen
	if type(regen) ~= 'number' then return nil end
	return regen
end

once('GlamourGainAnyWeak', function()
	if not boon_edit_on('GlamourGain') then return end

	modutil.mod.Path.Wrap('EffectApply', function(base, victim, triggerArgs)
		local result = base(victim, triggerArgs)
		glamour_any_weak(triggerArgs and triggerArgs.Victim or victim, triggerArgs)
		return result
	end)
end)

function glamour_any_weak(victim, triggerArgs)
	if not boon_edit_on('GlamourGain') then return end
	local tuning = mod.tuning.GlamourGain
	if not tuning or not tuning.AnyWeak then return end
	if not triggerArgs or not glamour_weak_effect(triggerArgs.EffectName) then return end
	if not victim or not victim.ObjectId or victim.IsDead then return end
	if victim == (game.CurrentRun and game.CurrentRun.Hero) then return end
	if is_allied_summon(victim) or boon_ignores(victim) then return end
	if not hero_live() or not game.HeroHasTrait('AphroditeManaBoon') then return end

	local regen = glamour_mana_regen()
	if not regen then return end

	glamour_restore(regen)
end

function mod.GlamourGainPulse(hero, args)
	local interval = (args and args.Interval) or 1

	while game.CurrentRun and game.CurrentRun.CurrentRoom and hero_live()
		and game.HeroHasTrait('AphroditeManaBoon') do

		if glamour_pulse_active() then
			local range = args.Range
			if game.HeroHasTrait(args.ProximityThresholdExclusionBoon) then
				range = GLAMOUR_UNLIMITED_RANGE
			end

			local nearby = game.GetClosestIds({
				Id = game.CurrentRun.Hero.ObjectId,
				DestinationName = 'EnemyTeam',
				IgnoreInvulnerable = true,
				StopsProjectiles = true,
				IgnoreHomingIneligible = true,
				IgnoreSelf = true,
				Distance = range,
				PreciseCollision = true,
			})

			local struck = 0
			for _, id in pairs(nearby) do
				local enemy = game.ActiveEnemies[id]
				if enemy and not enemy.IsDead and not boon_ignores(enemy) then
					game.ApplyEffect({
						Id = game.CurrentRun.Hero.ObjectId,
						DestinationId = enemy.ObjectId,
						EffectName = args.EffectName,
						DataProperties = game.EffectData[args.EffectName].EffectData,
					})
					struck = struck + 1
				end
			end

			if struck > 0 then
				game.CreateAnimation({
					Name = GLAMOUR_PULSE_FX,
					DestinationId = game.CurrentRun.Hero.ObjectId,
					ScaleRadius = args.Range,
				})

				if not mod.tuning.GlamourGain.AnyWeak then
					glamour_restore(args.ManaRegen * struck)
				end
			end
		end

		game.wait(interval, game.RoomThreadName)
	end
end
