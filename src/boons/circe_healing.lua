---@meta _


once('CirceHealing', function()
	if not boon_edit_on('CirceHealing') then return end

	local trait = game.TraitData.HealAmplifyTrait
	if not trait then return end

	trait.TraitHealingBonus = mod.tuning.CirceHealing.HealingBonus
end)
