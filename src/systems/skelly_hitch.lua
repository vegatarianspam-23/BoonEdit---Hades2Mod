---@meta _
---@diagnostic disable: lowercase-global


ZAGREUS_JOURNEY_GUID = 'NikkelM-Zagreus_Journey'

local SKELLY_UNIT = 'TrainingMeleeSummon'
local SKELLY_WARDED = { DamageShareEffect = true, DamageShareDeath = true }


local function skelly_hitch_on()
	return boon_edit_mod_on('ZagreusJourney', ZAGREUS_JOURNEY_GUID) and mod.tuning.ZagreusJourney.SkellyHitch
end


local function skelly_hitchable(unit)
	return type(unit) == 'table' and unit.BoonEditSkellyHitch == true
end


local function skelly_as_foe(unit, call)
	local skipModifiers = unit.SkipModifiers
	unit.SkipModifiers = false
	local ok, err = pcall(call)
	unit.SkipModifiers = skipModifiers
	if not ok then error(err, 0) end
end


local function skelly_take_hero_resistance(unit)
	local multiplier = 1
	for _, modifier in pairs(unit.IncomingDamageModifiers or {}) do
		if modifier.PlayerMultiplier then
			multiplier = multiplier * modifier.PlayerMultiplier
			modifier.PlayerMultiplier = nil
		end
	end
	unit.BoonEditHeroResistance = multiplier
	unit.BlockLifeSteal = true
end


local function skelly_hero_hit(triggerArgs)
	if triggerArgs.PureDamage then return false end
	local attacker = triggerArgs.AttackerTable
	if not attacker then return false end
	return attacker == game.CurrentRun.Hero or game.UnitSets.PlayerSummons[attacker.Name] == true
end


once('SkellyHitch', function()
	modutil.mod.Path.Wrap('SetupUnit', function(base, unit, ...)
		local result = base(unit, ...)
		if unit and unit.Name == SKELLY_UNIT and skelly_hitch_on() then
			unit.BoonEditSkellyHitch = true
			if mod.tuning.ZagreusJourney.ShareFullHits then skelly_take_hero_resistance(unit) end
		end
		return result
	end)

	modutil.mod.Path.Wrap('ApplyDamageShare', function(base, victim, functionArgs, triggerArgs)
		if not skelly_hitchable(victim) then return base(victim, functionArgs, triggerArgs) end

		local args = game.ShallowCopyTable(functionArgs)
		args.EffectArgs = game.ShallowCopyTable(functionArgs.EffectArgs or {})
		args.EffectArgs.Amount = math.max(args.EffectArgs.Amount or 0, mod.tuning.ZagreusJourney.HitchAmount)
		skelly_as_foe(victim, function() base(victim, args, triggerArgs) end)
	end)

	modutil.mod.Path.Wrap('ProcessDamageShare', function(base, victim, triggerArgs)
		if not skelly_hitchable(victim) then return base(victim, triggerArgs) end

		local args = game.ShallowCopyTable(triggerArgs)
		args.DamageAmount = args.DamageAmount * (args.BoonEditShareScale or 1)
		skelly_as_foe(victim, function() game.thread(base, victim, args) end)
	end)

	modutil.mod.Path.Wrap('DamageEnemy', function(base, victim, triggerArgs)
		if skelly_hitchable(victim) and victim.BoonEditHeroResistance and skelly_hero_hit(triggerArgs) then
			local full = triggerArgs.DamageAmount or 0
			if full > 0 then
				triggerArgs.DamageAmount = math.max(1, game.round(full * victim.BoonEditHeroResistance))
				triggerArgs.BoonEditShareScale = full / triggerArgs.DamageAmount
			end
		end
		return base(victim, triggerArgs)
	end)

	modutil.mod.Path.Wrap('Damage', function(base, victim, triggerArgs)
		if skelly_hitchable(victim) and mod.tuning.ZagreusJourney.IgnoreHitchDamage
			and SKELLY_WARDED[triggerArgs.EffectName] then
			return
		end
		return base(victim, triggerArgs)
	end)
end)
