---@meta _


local PROMINENCE_TRAIT = 'ApolloExCastBoon'
local BLIND_EFFECT = 'BlindEffect'


once('ProminenceFlareDaze', function()
	if not boon_edit_on('ProminenceFlare') then return end

	local trait = game.TraitData[PROMINENCE_TRAIT]
	local projectiles = { mod.tuning.ProminenceFlare.Projectile }

	trait.OnEnemyDamagedAction = {
		ValidProjectiles = projectiles,
		ValidProjectilesLookup = game.ToLookup(projectiles),
		FunctionName = _PLUGIN.guid .. '.ProminenceFlareDaze',
		Args = { Chance = mod.tuning.ProminenceFlare.Chance },
	}

	trait.ExtractValues = with_keyword_extracts(trait.ExtractValues, 'Blind')
end)


---@diagnostic disable-next-line: unused-local
function mod.ProminenceFlareDaze(victim, args, triggerArgs)
	if not boon_edit_on('ProminenceFlare') then return end
	if not victim or not args.VictimWillBeAlive or not rolls(args.Chance) then return end

	local hero = game.CurrentRun and game.CurrentRun.Hero
	if not hero then return end

	game.ApplyEffect({
		DestinationId = victim.ObjectId,
		Id = hero.ObjectId,
		EffectName = BLIND_EFFECT,
		DataProperties = game.EffectData[BLIND_EFFECT].EffectData,
	})
end
