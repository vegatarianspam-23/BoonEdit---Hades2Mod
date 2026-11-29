---@meta _
---@diagnostic disable: lowercase-global


local MULTIHIT_HIT_KEYS = { PoseidonSplash = true, SupportFire = true, ManaOnHit = true }
local MULTIHIT_COUNTERS = { PoseidonSplash = true, SupportFire = true, HestiaMana = true }


once('UnlimitedMultihits', function()
	if not boon_edit_on('UnlimitedMultihits') then return end

	modutil.mod.Path.Wrap('ProjectileHasUnitHit', function(base, projectileId, name)
		if MULTIHIT_HIT_KEYS[name] then return false end
		return base(projectileId, name)
	end)

	modutil.mod.Path.Wrap('CheckCooldown', function(base, name, time, unmodified)
		if MULTIHIT_COUNTERS[name] then return true end
		return base(name, time, unmodified)
	end)

	modutil.mod.Path.Wrap('CheckCountInWindow', function(base, name, window, threshold, args)
		if MULTIHIT_COUNTERS[name] then return false end
		return base(name, window, threshold, args)
	end)
end)
