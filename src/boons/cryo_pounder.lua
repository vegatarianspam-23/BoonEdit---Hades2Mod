---@meta _


local FREEZE_EFFECT = 'ChillEffect'

local FURNACE_BLASTS = { 'MassiveSlamBlast', 'HephSprintBlast', 'MassiveSlamBlastCast', 'HephLeapBlast' }
local FURNACE_LOOKUP = {}
for _, name in ipairs(FURNACE_BLASTS) do FURNACE_LOOKUP[name] = true end

local CAST_BLAST = 'HephCastBlast'

local SHATTER_BASE = 'DemeterChillKill'

CRYO_POUNDER_SHATTER = 'BoonEditCryoPounderShatter'


once('CryoPounder', function()
	if not boon_edit_on('CryoPounder') then return end

	local cryo = game.TraitData.ClearRootBoon
	local tuning = mod.tuning.CryoPounder

	if game.ProjectileData[SHATTER_BASE] and not game.ProjectileData[CRYO_POUNDER_SHATTER] then
		game.ProjectileData[CRYO_POUNDER_SHATTER] = game.DeepCopyTable(game.ProjectileData[SHATTER_BASE])
	end
	if game.ProjectileData[CRYO_POUNDER_SHATTER] then
		game.ProjectileData[CRYO_POUNDER_SHATTER].Name = CRYO_POUNDER_SHATTER
	end
	game.ScreenData.RunClear.DamageSourceMap[CRYO_POUNDER_SHATTER] = 'ClearRootBoon'

	cryo.AddOutgoingDamageModifiers = nil
	cryo.BoonEditStrikeMultiplier = tuning.FrozenStrikeMultiplier

	cryo.OnEnemyDamagedAction = {
		FunctionName = _PLUGIN.guid .. '.CryoPounderShatter',
	}

	for _, entry in ipairs(cryo.ExtractValues or {}) do
		if entry.Key == 'ReportedWeaponMultiplier' then
			entry.Key = 'BoonEditStrikeMultiplier'
		end
	end
	cryo.ExtractValues = with_keyword_extracts(cryo.ExtractValues, 'DelayedKnockback')
end)


function cryo_pounder_glow_strike(triggerArgs)
	if not triggerArgs or triggerArgs.EffectName ~= nil then return false end

	local projectile = triggerArgs.SourceProjectile
	if not projectile then return false end

	if FURNACE_LOOKUP[projectile] then
		return game.HeroHasTrait('MassiveKnockupBoon')
	end

	if projectile == CAST_BLAST then
		return (boon_edit_on('AnvilRing') and game.HeroHasTrait('HephaestusCastBoon'))
			or (boon_edit_on('SmithyRush') and game.HeroHasTrait('HephaestusSprintBoon'))
	end

	return false
end


local function cryo_pounder_applies(attacker, victim, triggerArgs)
	if not boon_edit_on('CryoPounder') then return false end
	if not game.CurrentRun or attacker ~= game.CurrentRun.Hero then return false end
	if not victim or not victim.RootActive then return false end
	if not game.HeroHasTrait('ClearRootBoon') then return false end
	return cryo_pounder_glow_strike(triggerArgs)
end


once('CryoPounderDamage', function()
	modutil.mod.Path.Wrap('CalculateDamageMultipliers', function(base, attacker, victim, weaponData, triggerArgs)
		local result = base(attacker, victim, weaponData, triggerArgs)
		if not cryo_pounder_applies(attacker, victim, triggerArgs) then return result end

		local summed = game.damageMultipliers
		if type(summed) ~= 'number' or summed <= 0 then return result end

		local bonus = mod.tuning.CryoPounder.FrozenStrikeMultiplier - 1
		return result * (summed + bonus) / summed
	end)
end)


---@diagnostic disable-next-line: unused-local
function mod.CryoPounderShatter(victim, _functionArgs, triggerArgs)
	if not boon_edit_on('CryoPounder') then return end
	if not boon_foe(victim) or not victim.RootActive then return end
	if not cryo_pounder_glow_strike(triggerArgs) then return end

	local tuning = mod.tuning.CryoPounder

	local baseDamage = game.GetBaseDataValue({ Type = 'Projectile', Name = SHATTER_BASE, Property = 'Damage' })
	if type(baseDamage) ~= 'number' or baseDamage <= 0 then
		baseDamage = 100
	end

	game.PlaySound({ Name = '/SFX/DemeterEnemyFreezeShatter', Id = victim.ObjectId })
	game.CreateAnimation({ Name = 'DemeterBossIceShatter', DestinationId = victim.ObjectId })
	game.CreateProjectileFromUnit({
		Name = CRYO_POUNDER_SHATTER,
		Id = game.CurrentRun.Hero.ObjectId,
		DestinationId = victim.ObjectId,
		FireFromTarget = true,
		DamageMultiplier = tuning.ShatterDamage / baseDamage,
	})

	if tuning.EndFreeze then
		cryo_pounder_end_freeze(victim)
	end
end


function cryo_pounder_end_freeze(victim)
	local remaining = game.GetEffectTimeRemaining({ Id = victim.ObjectId, EffectName = FREEZE_EFFECT }) or 0

	game.ClearEffect({ Id = victim.ObjectId, Name = FREEZE_EFFECT })
	if remaining <= 0 then return end

	game.AddEffectBlock({ Id = victim.ObjectId, Name = FREEZE_EFFECT })
	game.thread(function()
		game.wait(remaining, game.RoomThreadName)
		if victim and victim.ObjectId then
			game.RemoveEffectBlock({ Id = victim.ObjectId, Name = FREEZE_EFFECT })
		end
	end)
end
