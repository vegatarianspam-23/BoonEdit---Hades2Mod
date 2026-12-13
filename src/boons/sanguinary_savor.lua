---@meta _


local SANGUINARY_SAVOR = 'DoubleBloodDropBoon'


once('SanguinarySavorFallingBlades', function()
	if not boon_edit_on('SanguinarySavor') then return end

	local trait = game.TraitData[SANGUINARY_SAVOR]
	if not trait then return end

	trait.BloodDropOrRendFallingBladeArgs = {
		ProjectileName = 'ProjectileAresSwordGenerated',
		Range = mod.tuning.SanguinarySavor.BladeRange,
		Multiplier = { BaseValue = mod.tuning.SanguinarySavor.BladeMultiplier, DecimalPlaces = 3 },
	}
end)
