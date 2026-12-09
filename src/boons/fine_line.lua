---@meta _


local FINE_LINE_TRAIT = 'OmegaHeraProjectileBoon'


once('FineLineHitch', function()
	if not boon_edit_on('FineLine') then return end

	local trait = game.TraitData[FINE_LINE_TRAIT]
	local projectiles = { mod.tuning.FineLine.Projectile }

	trait.OnEnemyDamagedAction = {
		ValidProjectiles = projectiles,
		ValidProjectilesLookup = game.ToLookup(projectiles),
		FunctionName = _PLUGIN.guid .. '.FineLineHitch',
		Args = {},
	}

	trait.ExtractValues = with_keyword_extracts(trait.ExtractValues, 'Link')
end)


---@diagnostic disable-next-line: unused-local
function mod.FineLineHitch(victim, args, triggerArgs)
	if not boon_edit_on('FineLine') then return end
	if not victim or not args.VictimWillBeAlive then return end

	apply_hitch(victim)
end
