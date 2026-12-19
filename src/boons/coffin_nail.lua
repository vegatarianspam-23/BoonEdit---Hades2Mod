---@meta _


once('CoffinNail', function()
	if not boon_edit_on('CoffinNail') then return end

	local modifier = game.TraitData.RapidSwordBoon.AddOutgoingDamageModifiers
	modifier.ValidBaseDamageAddition = mod.tuning.CoffinNail.BladeDamage
end)
