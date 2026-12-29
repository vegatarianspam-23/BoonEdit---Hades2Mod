---@meta _


local OBSESSION_TRAIT = 'RandomStatusBoon'
local WRECK_TRAIT = 'CharmCrowdBoon'
local OBSESSION_MARK = 'BoonEditObsessionMark'

once('EcstaticObsession', function()
	if not boon_edit_on('EcstaticObsession') then return end

	local obsession = game.TraitData[OBSESSION_TRAIT]
	local wreck = game.TraitData[WRECK_TRAIT]
	if not obsession or not wreck then return end

	local wreckCurses = obsession.OnEffectApplyFunction
	local wreckStatLines = obsession.StatLines
	local wreckExtracts = obsession.ExtractValues
	local wreckIcon = obsession.Icon
	local obsessionIcon = wreck.Icon

	wreck.SetupFunction = nil
	wreck.OnEffectApplyFunction = wreckCurses
	wreck.StatLines = wreckStatLines
	wreck.ExtractValues = wreckExtracts
	wreck.Icon = wreckIcon

	obsession.OnEffectApplyFunction = nil
	obsession.Icon = obsessionIcon

	obsession.SetupFunction = {
		Threaded = true,
		Name = _PLUGIN.guid .. '.EcstaticObsession',
		Args = {
			Interval = 0.3,
		},
	}

	obsession.BoonEditCharmChance = mod.tuning.EcstaticObsession.CharmChance
	obsession.BoonEditCharmDuration = mod.tuning.EcstaticObsession.CharmDuration
	obsession.BoonEditDamagePerFriendly = mod.tuning.EcstaticObsession.DamagePerFriendly
	obsession.BoonEditMaxDamageBonus = mod.tuning.EcstaticObsession.MaxDamageBonus
	obsession.BoonEditCritBonus = mod.tuning.EcstaticObsession.CritBonus

	obsession.StatLines = {
		'BoonEditObsessionChanceStatDisplay',
	}

	obsession.ExtractValues = with_keyword_extracts({
		{
			Key = 'BoonEditCharmChance',
			ExtractAs = 'TooltipChance',
			Format = 'LuckModifiedPercent',
			HideSigns = true,
		},
		{ Key = 'BoonEditDamagePerFriendly', ExtractAs = 'TooltipPerFriendly', Format = 'Percent' },
		{ Key = 'BoonEditCharmDuration', ExtractAs = 'TooltipDuration' },
		{ Key = 'BoonEditMaxDamageBonus', ExtractAs = 'TooltipMaxBonus', Format = 'Percent' },
		{ Key = 'BoonEditCritBonus', ExtractAs = 'TooltipCritBonus', Format = 'LuckModifiedPercent', HideSigns = true },
	}, 'Weak')

	game.EffectData.WeakEffect.OnApplyFunctionName = _PLUGIN.guid .. '.EcstaticObsessionWeak'

	game.EffectData[OBSESSION_MARK] = {
		Name = OBSESSION_MARK,
		Vfx = game.EffectData.Charm and game.EffectData.Charm.Vfx,
		EffectData = { Duration = mod.tuning.EcstaticObsession.CharmDuration },
	}

	modutil.mod.Path.Wrap('CharmClear', function(base, triggerArgs)
		local victim = triggerArgs and triggerArgs.Victim
		if victim then
			obsession_release(victim)
			game.RemoveOutgoingDamageModifier(victim, CHARM_MODIFIER_NAME)
			if victim.ObjectId and (victim.IsBoss or victim.UseBossHealthBar) then
				game.StopFlashing({ Id = victim.ObjectId })
			end
		end
		return base(triggerArgs)
	end)

	modutil.mod.Path.Wrap('CalculateDamageMultipliers', function(base, attacker, victim, weaponData, triggerArgs)
		return obsession_weak_stand_in(attacker, victim, function()
			return base(attacker, victim, weaponData, triggerArgs)
		end)
	end)

	modutil.mod.Path.Wrap('CalculateCritChance', function(base, attacker, victim, weaponData, triggerArgs)
		local chance = obsession_weak_stand_in(attacker, victim, function()
			return base(attacker, victim, weaponData, triggerArgs)
		end)
		if not obsession_crit_target(attacker, victim) then return chance end
		chance = (chance or 0) + mod.tuning.EcstaticObsession.CritBonus
		if triggerArgs then triggerArgs.CritChance = chance end
		return chance
	end)
end)


function obsession_weak_stand_in(attacker, victim, call)
	local hero = game.CurrentRun and game.CurrentRun.Hero
	if not hero or attacker ~= hero or not victim or not victim.BoonEditCharmWeak or victim.IsDead then
		return call()
	end

	local active = victim.ActiveEffects
	local vulnerable = victim.VulnerabilityEffects
	local addEffect = active == nil or active.WeakEffect == nil
	local addVulnerable = vulnerable == nil or vulnerable.Weak == nil
	if addEffect then
		victim.ActiveEffects = active or {}
		victim.ActiveEffects.WeakEffect = 1
	end
	if addVulnerable then
		victim.VulnerabilityEffects = vulnerable or {}
		victim.VulnerabilityEffects.Weak = true
	end

	local ok, result = pcall(call)

	if addEffect then
		if active then active.WeakEffect = nil else victim.ActiveEffects = nil end
	end
	if addVulnerable then
		if vulnerable then vulnerable.Weak = nil else victim.VulnerabilityEffects = nil end
	end
	if not ok then error(result, 0) end
	return result
end


function obsession_crit_target(attacker, victim)
	local tuning = mod.tuning.EcstaticObsession
	if tuning.Alt or not tuning.CritBonus or tuning.CritBonus <= 0 then return false end
	if not victim or victim.IsDead or victim.SkipModifiers then return false end
	local hero = game.CurrentRun and game.CurrentRun.Hero
	if not hero or attacker ~= hero then return false end
	if not (victim.BoonEditCharmed or victim.BoonEditSoftCharmed or victim.Charmed) then return false end
	return game.HeroHasTrait(OBSESSION_TRAIT)
end


local function obsession_debug(message)
	if not mod.tuning.EcstaticObsession.Debug then return end
	print('[' .. _PLUGIN.guid .. '] EcstaticObsession: ' .. message)
end


local function obsession_unit_label(unit)
	if not unit then return 'nil' end
	if unit == (game.CurrentRun and game.CurrentRun.Hero) then return 'Hero' end
	return tostring(unit.Name) .. '#' .. tostring(unit.ObjectId)
end


local function obsession_unit_state(unit)
	local modifiers = {}
	for _, modifier in ipairs(unit.OutgoingDamageModifiers or {}) do
		local parts = { tostring(modifier.Name) }
		for _, key in ipairs({ 'NonPlayerMultiplier', 'FriendMultiplier', 'PlayerMultiplier' }) do
			if modifier[key] ~= nil then table.insert(parts, key .. '=' .. tostring(modifier[key])) end
		end
		table.insert(modifiers, table.concat(parts, ' '))
	end
	local engineCharmed = unit.ObjectId and game.IsCharmed({ Id = unit.ObjectId })
	return 'Charmed=' .. tostring(unit.Charmed) .. ' IsCharmed=' .. tostring(engineCharmed)
		.. ' modifiers=[' .. table.concat(modifiers, '; ') .. ']'
end


local function obsession_attacker_charmed(attacker)
	if not attacker or attacker == (game.CurrentRun and game.CurrentRun.Hero) then return false end
	if attacker.Charmed or attacker.BoonEditSoftCharmed then return true end
	return attacker.ObjectId ~= nil and game.IsCharmed({ Id = attacker.ObjectId }) == true
end


local function obsession_hero_hit(attacker, victim)
	local hero = game.CurrentRun and game.CurrentRun.Hero
	return hero ~= nil and attacker == hero and victim ~= nil and victim ~= hero
end


local function obsession_charm_label(unit)
	local parts = {}
	if unit.BoonEditCharmed then table.insert(parts, 'BoonEdit') end
	if unit.BoonEditSoftCharmed then table.insert(parts, 'Soft') end
	if unit.Charmed then table.insert(parts, 'Charmed') end
	if unit.ObjectId and game.IsCharmed({ Id = unit.ObjectId }) then table.insert(parts, 'Engine') end
	if #parts == 0 then return 'none' end
	return table.concat(parts, '+')
end


local function obsession_incoming_label(unit)
	local names = {}
	for _, modifier in ipairs(unit.IncomingDamageModifiers or {}) do
		table.insert(names, tostring(modifier.Name))
	end
	return table.concat(names, '; ')
end


once('EcstaticObsessionDebug', function()
	if not boon_edit_on('EcstaticObsession') then return end

	modutil.mod.Path.Wrap('CalculateDamageMultipliers', function(base, attacker, victim, weaponData, triggerArgs)
		local baseDamage = triggerArgs and triggerArgs.DamageAmount
		local multipliers = base(attacker, victim, weaponData, triggerArgs)
		if mod.tuning.EcstaticObsession.Debug and triggerArgs and obsession_hero_hit(attacker, victim) then
			triggerArgs.BoonEditDebugBase = baseDamage
			triggerArgs.BoonEditDebugMultiplier = multipliers
			triggerArgs.BoonEditDebugReduction = game.damageReductionMultipliers
		end
		if mod.tuning.EcstaticObsession.Debug and obsession_attacker_charmed(attacker) then
			obsession_debug('charmed hit: ' .. obsession_unit_label(attacker) .. ' -> ' .. obsession_unit_label(victim)
				.. ' weapon=' .. tostring(triggerArgs and triggerArgs.SourceWeapon)
				.. ' projectile=' .. tostring(triggerArgs and triggerArgs.SourceProjectile)
				.. ' damage=' .. tostring(triggerArgs and triggerArgs.DamageAmount)
				.. ' multiplier=' .. tostring(multipliers)
				.. ' | attacker ' .. obsession_unit_state(attacker))
		end
		return multipliers
	end)

	modutil.mod.Path.Wrap('DamageEnemy', function(base, victim, triggerArgs)
		if mod.tuning.EcstaticObsession.Debug and triggerArgs
			and obsession_hero_hit(triggerArgs.AttackerTable, victim) then
			local health = victim.Health
			local result = base(victim, triggerArgs)
			obsession_debug('hero hit: ' .. obsession_unit_label(victim)
				.. ' charm=' .. obsession_charm_label(victim)
				.. ' weapon=' .. tostring(triggerArgs.SourceWeapon)
				.. ' projectile=' .. tostring(triggerArgs.SourceProjectile)
				.. ' effect=' .. tostring(triggerArgs.EffectName)
				.. ' base=' .. tostring(triggerArgs.BoonEditDebugBase)
				.. ' multiplier=' .. tostring(triggerArgs.BoonEditDebugMultiplier)
				.. ' reduction=' .. tostring(triggerArgs.BoonEditDebugReduction)
				.. ' pure=' .. tostring(triggerArgs.PureDamage == true)
				.. ' crit=' .. tostring(triggerArgs.IsCrit == true)
				.. ' final=' .. tostring(triggerArgs.DamageAmount)
				.. ' health=' .. tostring(health) .. '->' .. tostring(victim.Health)
				.. ' armor=' .. tostring(victim.HealthBuffer)
				.. ' incoming=[' .. obsession_incoming_label(victim) .. ']')
			return result
		end
		return base(victim, triggerArgs)
	end)
end)


local function obsession_interrupt_key(unit)
	return 'BoonEditObsessionInterrupt' .. tostring(unit.ObjectId)
end


local function obsession_charmable(unit)
	if unit.SkipModifiers or unit.BlockCharm then return false end

	if mod.tuning.EcstaticObsession.SpareBosses and (unit.IsBoss or unit.UseBossHealthBar) then
		return false
	end

	return true
end


local function obsession_guardian(unit)
	return unit.IsBoss or unit.UseBossHealthBar
end


local function obsession_timed_guardian(unit)
	if not obsession_guardian(unit) then return false end
	local exempt = mod.tuning.EcstaticObsession.FullCharmGuardians
	return not (exempt and game.Contains(exempt, unit.Name))
end


local function obsession_duration(unit, base)
	local tuning = mod.tuning.EcstaticObsession
	if obsession_timed_guardian(unit) and tuning.GuardianCharmDuration then
		return math.min(tuning.GuardianCharmDuration, base or tuning.GuardianCharmDuration)
	end
	return base or tuning.CharmDuration
end


local function obsession_at_cap()
	local cap = mod.tuning.EcstaticObsession.MaxCharmed
	if not cap then return false end

	local charmed = 0
	for _, unit in pairs(game.ActiveEnemies or {}) do
		if unit and not unit.IsDead and (unit.Charmed or unit.BoonEditSoftCharmed) then
			charmed = charmed + 1
			if charmed >= cap then return true end
		end
	end
	return false
end


local function obsession_charm_ready(unit, base)
	if unit.ReachedAIStageEnd then return false end
	if unit.ObjectId and game.IsInvulnerable({ Id = unit.ObjectId }) then return false end
	if obsession_at_cap() then return false end

	if not obsession_timed_guardian(unit) then return true end

	local tuning = mod.tuning.EcstaticObsession
	return game.CheckCooldownNoTrigger('BoonEditObsessionCharm' .. tostring(unit.ObjectId),
		obsession_duration(unit, base) + tuning.GuardianCharmCooldown, true)
end


CHARM_MODIFIER_NAME = 'BoonEditObsessionCharmed'


function obsession_release(unit)
	unit.BoonEditCharmWeak = nil
	if not unit.BoonEditCharmed then return end
	unit.BoonEditCharmed = nil
	if unit.ObjectId then
		game.SetUnitProperty({ DestinationId = unit.ObjectId, Property = 'NoAllegiance', Value = false })
	end
end


local function obsession_break_pattern(unit)
	local weaponData = unit.WeaponName and game.WeaponData[unit.WeaponName]
	if weaponData and weaponData.BlockInterrupt then return false end

	unit.ForcedWeaponInterrupt = unit.WeaponName or true

	if unit.PreAttackLoopingSoundId then
		game.StopSound({ Id = unit.PreAttackLoopingSoundId, Duration = 0.2 })
		unit.PreAttackLoopingSoundId = nil
	end

	return true
end


local function obsession_flash(unit, base)
	local tuning = mod.tuning.EcstaticObsession
	local color = tuning.BossCharmFlashColor and game.Color[tuning.BossCharmFlashColor]
	if not color then return end

	game.Flash({
		Id = unit.ObjectId,
		Speed = tuning.BossCharmFlashSpeed,
		MinFraction = 0,
		MaxFraction = tuning.BossCharmFlashStrength,
		Color = color,
		Duration = obsession_duration(unit, base),
	})
end


local function obsession_charm_watch(unit)
	game.wait(0.2, game.RoomThreadName)
	while unit and unit.ObjectId and not unit.IsDead and game.IsCharmed({ Id = unit.ObjectId }) do
		game.wait(0.2, game.RoomThreadName)
	end
	if not unit then return end

	obsession_debug('charm ended: ' .. obsession_unit_label(unit) .. ' dead=' .. tostring(unit.IsDead)
		.. ' | ' .. obsession_unit_state(unit))

	unit.BoonEditCharmWatch = nil
	unit.Charmed = nil
	obsession_release(unit)
	game.RemoveOutgoingDamageModifier(unit, CHARM_MODIFIER_NAME)
	if unit.ObjectId and (unit.IsBoss or unit.UseBossHealthBar) then
		game.StopFlashing({ Id = unit.ObjectId })
	end
end


local SOFT_CHARM_MODIFIER_NAME = 'BoonEditObsessionSoftCharm'


function obsession_soft_charm_end(unit, duration)
	game.wait(duration, game.RoomThreadName)
	if not unit then return end

	unit.BoonEditSoftCharmed = nil
	unit.BoonEditCharmWeak = nil
	game.RemoveOutgoingDamageModifier(unit, SOFT_CHARM_MODIFIER_NAME)
end


local function obsession_soft_charm(unit, base)
	local duration = obsession_duration(unit, base)

	unit.BoonEditSoftCharmed = true
	game.RemoveOutgoingDamageModifier(unit, SOFT_CHARM_MODIFIER_NAME)
	game.AddOutgoingDamageModifier(unit, { Name = SOFT_CHARM_MODIFIER_NAME, PlayerMultiplier = 0 })

	if game.EffectData[OBSESSION_MARK] then
		game.ApplyEffect({
			Id = game.CurrentRun.Hero.ObjectId,
			DestinationId = unit.ObjectId,
			EffectName = OBSESSION_MARK,
			DataProperties = { Duration = duration },
		})
	end

	game.thread(obsession_soft_charm_end, unit, duration)
end


local function obsession_charm(unit, base)
	if is_spared_ally(unit) then return end
	local tuning = mod.tuning.EcstaticObsession
	local duration = obsession_duration(unit, base)

	if tuning.SoftCharmUnits and game.Contains(tuning.SoftCharmUnits, unit.Name) then
		obsession_soft_charm(unit, base)
		game.CheckCooldown('BoonEditObsessionCharm' .. tostring(unit.ObjectId),
			duration + tuning.GuardianCharmCooldown, true)
		obsession_flash(unit, base)
		return
	end

	game.ApplyEffect({
		Id = game.CurrentRun.Hero.ObjectId,
		DestinationId = unit.ObjectId,
		EffectName = 'Charm',
		DataProperties = {
			Type = 'CHARM',
			Duration = duration,
			Active = true,
			TimeModifierFraction = 0,
		},
	})

	unit.Charmed = true
	unit.BoonEditCharmed = true
	if tuning.CharmedHittable then
		game.SetUnitProperty({ DestinationId = unit.ObjectId, Property = 'NoAllegiance', Value = true })
	end
	if not unit.BoonEditCharmWatch then
		unit.BoonEditCharmWatch = true
		game.thread(obsession_charm_watch, unit)
	end

	local multiplier = tuning.CharmedDamageMultiplier
	local friendly = tuning.CharmedFriendlyFireMultiplier

	if (multiplier and multiplier > 1) or friendly then
		game.RemoveOutgoingDamageModifier(unit, CHARM_MODIFIER_NAME)
		game.AddOutgoingDamageModifier(unit, {
			Name = CHARM_MODIFIER_NAME,
			NonPlayerMultiplier = (multiplier and multiplier > 1) and multiplier or nil,
			FriendMultiplier = friendly,
		})
	end

	obsession_debug('charm applied: ' .. obsession_unit_label(unit)
		.. ' duration=' .. tostring(duration) .. ' | ' .. obsession_unit_state(unit))

	local guardian = obsession_guardian(unit)
	if not guardian or tuning.InterruptBossAttacks then
		obsession_break_pattern(unit)
	end

	if guardian then
		game.CheckCooldown('BoonEditObsessionCharm' .. tostring(unit.ObjectId),
			duration + tuning.GuardianCharmCooldown, true)
		obsession_flash(unit, base)
	end
end


local function obsession_interrupt(unit)
	local weaponName = unit.WeaponName
	if not weaponName or not game.WeaponData[weaponName] then return false end

	local cooldown = mod.tuning.EcstaticObsession.InterruptCooldown
	if not game.CheckCooldown(obsession_interrupt_key(unit), cooldown) then return false end

	unit.ForcedWeaponInterrupt = true

	if game.EffectData[OBSESSION_MARK] then
		game.ApplyEffect({
			Id = game.CurrentRun.Hero.ObjectId,
			DestinationId = unit.ObjectId,
			EffectName = OBSESSION_MARK,
			DataProperties = { Duration = mod.tuning.EcstaticObsession.CharmDuration },
		})
	end

	return true
end


local OBSESSION_MODIFIER_NAME = 'BoonEditEcstaticObsession'


local function obsession_set_bonus(friendlyCount)
	local hero = game.CurrentRun and game.CurrentRun.Hero
	if not hero then return end
	hero.OutgoingDamageModifiers = hero.OutgoingDamageModifiers or {}

	local entry
	for _, modifier in ipairs(hero.OutgoingDamageModifiers) do
		if modifier.Name == OBSESSION_MODIFIER_NAME then
			entry = modifier
			break
		end
	end
	if not entry then
		entry = { Name = OBSESSION_MODIFIER_NAME, NonPlayerMultiplier = 1 }
		game.AddOutgoingDamageModifier(hero, entry)
	end

	local tuning = mod.tuning.EcstaticObsession
	entry.NonPlayerMultiplier = 1 + math.min(friendlyCount * tuning.DamagePerFriendly, tuning.MaxDamageBonus)
end


function mod.EcstaticObsession(hero, args)
	local interval = (args and args.Interval) or 0.3

	while game.CurrentRun and game.CurrentRun.CurrentRoom and hero_live()
		and game.HeroHasTrait(OBSESSION_TRAIT) do

		local friendly = 0
		if boon_edit_on('EcstaticObsession') and mod.tuning.EcstaticObsession.Alt then
			local range = mod.tuning.EcstaticObsession.AllyRange
			for _, unit in pairs(game.ActiveEnemies or {}) do
				if unit and unit.ObjectId and not unit.IsDead and is_allied_summon(unit) then
					local distance = game.GetDistance({ Id = hero.ObjectId, DestinationId = unit.ObjectId })
					if distance and distance <= range then
						friendly = friendly + 1
					end
				end
			end
		end

		obsession_set_bonus(friendly)
		game.wait(interval, game.RoomThreadName)
	end

	obsession_set_bonus(0)
end


---@diagnostic disable-next-line: unused-local
function mod.EcstaticObsessionWeak(triggerArgs, _args)
	if not boon_edit_on('EcstaticObsession') then return end
	if not game.HeroHasTrait(OBSESSION_TRAIT) then return end
	if not triggerArgs or triggerArgs.Reapplied then return end

	local victim = triggerArgs.Victim
	if not victim or not victim.ObjectId or victim.IsDead then return end
	if victim == (game.CurrentRun and game.CurrentRun.Hero) then return end

	if is_allied_summon(victim) then return end

	if not rolls(mod.tuning.EcstaticObsession.CharmChance) then return end

	game.thread(obsession_take, victim, triggerArgs.EffectName or 'WeakEffect')
end


function obsession_try_charm(victim)
	game.waitUnmodified(0.01)

	if not victim.ObjectId or victim.IsDead then return end
	if not (game.ActiveEnemies or {})[victim.ObjectId] then return end
	if not obsession_charmable(victim) or not obsession_charm_ready(victim) then return end
	obsession_charm(victim)
end


function obsession_take(victim, effectName)

	game.waitUnmodified(0.01)

	if not victim.ObjectId or victim.IsDead then return end
	if not (game.ActiveEnemies or {})[victim.ObjectId] then return end

	if obsession_charmable(victim) then
		if not obsession_charm_ready(victim) then return end
		obsession_charm(victim)
		if victim.BoonEditCharmed or victim.BoonEditSoftCharmed then
			victim.BoonEditCharmWeak = true
		end
	elseif not obsession_interrupt(victim) then
		return
	end

	game.ClearEffect({ Id = victim.ObjectId, Name = effectName })
end


function boon_edit_charm(unit, duration)
	if not unit or not unit.ObjectId or unit.IsDead then return false end
	if unit == (game.CurrentRun and game.CurrentRun.Hero) or is_allied_summon(unit) then return false end
	if not (game.ActiveEnemies or {})[unit.ObjectId] then return false end
	if not obsession_charmable(unit) or not obsession_charm_ready(unit, duration) then return false end

	obsession_charm(unit, duration)
	return true
end


game.BoonEditCharm = boon_edit_charm
