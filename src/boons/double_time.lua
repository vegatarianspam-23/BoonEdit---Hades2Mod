---@meta _


DOUBLE_TIME_CASTS = {
	'WeaponCast',
	'WeaponAnywhereCast',
	'WeaponCastLob',
	'WeaponCastProjectile',
	'WeaponCastProjectileHades',
}


DOUBLE_TIME_TRAIT = 'BoonEditSecondWindBoon'


DOUBLE_TIME_SWAPPED_CASTS = {
	SetupCastCast = 'WeaponCastProjectile',
	SetupLobCast = 'WeaponCastLob',
	SetupAnywhereCast = 'WeaponAnywhereCast',
	SetupHadesCast = 'WeaponCastProjectileHades',
}


DOUBLE_TIME_CAP_PROPERTIES = {
	ActiveProjectileCap = 1,
	ExcludeInProjectileCap = false,
}


once('DoubleTime', function()
	if not game.TraitData[DOUBLE_TIME_TRAIT] then
		local propertyChanges = {}
		for _, weaponName in ipairs(DOUBLE_TIME_CASTS) do
			table.insert(propertyChanges, {
				WeaponName = weaponName,
				WeaponProperty = 'ActiveProjectileCap',
				ChangeValue = mod.tuning.DoubleTime.ExtraCasts,
				ChangeType = 'Add',
			})
		end

		for weaponName, projectileName in pairs(mod.tuning.DoubleTime.InFlightCasts) do
			table.insert(propertyChanges, {
				WeaponName = weaponName,
				WeaponProperty = 'ExcludeInProjectileCap',
				ChangeValue = projectileName,
				ChangeType = 'Absolute',
			})
		end

		table.insert(propertyChanges, {
			WeaponName = 'WeaponBlink',
			WeaponProperty = 'ClipSize',
			ChangeValue = mod.tuning.DoubleTime.ExtraDashes,
			ChangeType = 'Add',
			ExcludeLinked = true,
		})

		table.insert(propertyChanges, {
			WeaponName = 'WeaponBlink',
			WeaponProperty = 'ClipRegenInterval',
			ChangeValue = mod.tuning.DoubleTime.DashRechargeMultiplier,
			ChangeType = 'Multiply',
			ExcludeLinked = true,
		})

		table.insert(propertyChanges, {
			WeaponName = 'WeaponBlink',
			WeaponProperty = 'Cooldown',
			ChangeValue = mod.tuning.DoubleTime.DashCooldownMultiplier,
			ChangeType = 'Multiply',
			ExcludeLinked = true,
		})

		local doubleTime = boon_edit_new_legendary(DOUBLE_TIME_TRAIT, mod.tuning.DoubleTime.Icon, mod.tuning.DoubleTime.Element)
		doubleTime.PropertyChanges = propertyChanges
		doubleTime.FlavorText = 'BoonEditDoubleTimeFlavorText'
		doubleTime.StatLines = {}
		doubleTime.ExtractValues = {}
		doubleTime.TraitOrderingValueCache = game.GetTraitOrderingValue(doubleTime)
		game.TraitData[DOUBLE_TIME_TRAIT] = doubleTime
	end

	modutil.mod.Path.Wrap("DemeterCastBlast", function(base, weaponData, traitArgs, triggerArgs)
		double_time_extend_nova(traitArgs)
		return base(weaponData, traitArgs, triggerArgs)
	end)

	for setupName, weaponName in pairs(DOUBLE_TIME_SWAPPED_CASTS) do
		modutil.mod.Path.Wrap(setupName, function(base, unit, ...)
			local result = base(unit, ...)
			double_time_restore_swapped_cast(unit, weaponName)
			return result
		end)
	end
end)


function double_time_extend_nova(traitArgs)
	if not boon_edit_on('DoubleTime') then return end
	if not traitArgs then return end
	if not game.CurrentRun or not game.CurrentRun.Hero then return end
	if not game.HeroHasTrait(DOUBLE_TIME_TRAIT) then return end

	traitArgs.MaxProjectiles = (traitArgs.MaxProjectiles or 1) + mod.tuning.DoubleTime.ExtraCasts
end


function double_time_restore_swapped_cast(unit, weaponName)
	if not boon_edit_on('DoubleTime') then return end
	if not game.CurrentRun or not game.CurrentRun.Hero then return end
	local hero = game.CurrentRun.Hero
	if unit ~= hero or not hero.ObjectId then return end
	if not game.HeroHasTrait(DOUBLE_TIME_TRAIT) then return end
	if not game.MapState.EquippedWeapons or not game.MapState.EquippedWeapons[weaponName] then return end

	local changeList = game.SessionState.PropertyChangeList
	local recorded = changeList and changeList.WeaponChanges and changeList.WeaponChanges[weaponName] or {}

	for property, fallback in pairs(DOUBLE_TIME_CAP_PROPERTIES) do
		local changes = double_time_cap_changes(recorded[property], weaponName, property)
		if #changes > 0 then
			local base = game.GetBaseDataValue({ Type = 'Weapon', Name = weaponName, Property = property })
			if base == nil and fallback then base = fallback end
			if base ~= nil then
				game.SetWeaponProperty({
					WeaponName = weaponName,
					DestinationId = hero.ObjectId,
					Property = property,
					Value = base,
					ValueChangeType = 'Absolute',
				})
			end
			for _, change in ipairs(changes) do
				game.ApplyWeaponPropertyChange(hero, weaponName, change)
			end
		end
	end
end

function double_time_cap_changes(recorded, weaponName, property)
	local changes = {}
	local hasOwn = false
	for _, change in ipairs(recorded or {}) do
		table.insert(changes, change)
		if change.ParentTraitName == DOUBLE_TIME_TRAIT then hasOwn = true end
	end
	if hasOwn then return changes end

	local trait = game.GetHeroTrait(DOUBLE_TIME_TRAIT)
	for _, change in ipairs(trait and trait.PropertyChanges or {}) do
		if change.WeaponName == weaponName and change.WeaponProperty == property then
			table.insert(changes, change)
		end
	end
	return changes
end
