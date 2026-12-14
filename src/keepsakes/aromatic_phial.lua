---@meta _


local PHIAL = 'FountainRarityKeepsake'

once('AromaticPhial', function()
	if not boon_edit_on('AromaticPhial') then return end

	local phial = game.TraitData[PHIAL]
	if not phial or not phial.RarityLevels or not phial.RarityLevels.Epic then return end

	phial.RarityLevels.Heroic = phial.RarityLevels.Heroic
		or { Multiplier = phial.RarityLevels.Epic.Multiplier }
end)


function aromatic_phial_apply()
	if not boon_edit_on('AromaticPhial') then return end

	local hero = game.CurrentRun and game.CurrentRun.Hero
	if not hero then return end

	local trait = game.GetHeroTrait(PHIAL)
	if not trait or not trait.FountainRarity then return end

	trait.FountainRarity.NumTraits = trait.Rarity == 'Heroic'
		and mod.tuning.AromaticPhial.HeroicBlessings
		or mod.tuning.AromaticPhial.Blessings

	game.ExtractValues(hero, trait, trait)
end


local PHIAL_REPRIEVES = {
	'F_Reprieve01', 'G_Reprieve01', 'I_Reprieve01', 'O_Reprieve01', 'P_Reprieve01',
}


local PHIAL_IS_REPRIEVE = {}
for _, name in ipairs(PHIAL_REPRIEVES) do
	PHIAL_IS_REPRIEVE[name] = true
end


local function aromatic_phial_forces_fountain()
	if not boon_edit_on('AromaticPhial') or not mod.tuning.AromaticPhial.FountainGuarantee then return false end
	if not in_run() then return false end

	local trait = game.GetHeroTrait(PHIAL)
	return trait ~= nil and (trait.Uses or 0) > 0
end


function aromatic_phial_force_room(nextRoomData)
	if not nextRoomData or not PHIAL_IS_REPRIEVE[nextRoomData.Name] then return false end
	return aromatic_phial_forces_fountain()
end


function aromatic_phial_keep_reprieve_offered()
	if not aromatic_phial_forces_fountain() then return end

	local run = game.CurrentRun
	if not run.CurrentRoom or not run.RoomCreations then return end

	run.SWuReprievesEntered = run.SWuReprievesEntered or {}
	for _, name in ipairs(PHIAL_REPRIEVES) do
		if run.CurrentRoom.Name == name then
			run.SWuReprievesEntered[name] = true
		end
		if not run.SWuReprievesEntered[name] then
			run.RoomCreations[name] = nil
		end
	end
end
