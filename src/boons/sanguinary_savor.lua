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
		ReportValues = { ReportedBladeDamage = 'Multiplier' },
	}

	trait.StatLines = trait.StatLines or {}
	table.insert(trait.StatLines, 'BoonEditSanguinaryBladeStatDisplay')

	trait.ExtractValues = trait.ExtractValues or {}
	table.insert(trait.ExtractValues, 2, {
		Key = 'ReportedBladeDamage',
		ExtractAs = 'TooltipBladeDamage',
		Format = 'MultiplyByBase',
		BaseType = 'Projectile',
		BaseName = 'ProjectileAresSwordGenerated',
		BaseProperty = 'Damage',
	})
end)
