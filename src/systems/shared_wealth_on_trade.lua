---@meta _


once('SharedWealthOnTrade', function()
	modutil.mod.Path.Wrap("SetTraitsOnLoot", function(base, lootData, args)
		local result = base(lootData, args)
		shared_wealth_on_trade(lootData)
		return result
	end)
end)


function shared_wealth_on_trade(lootData)
	if not boon_edit_on('SharedWealthOnTrade') then return end
	if type(lootData) ~= 'table' or not lootData.GodLoot or lootData.UseSwapTrait then return end

	local options = lootData.UpgradeOptions
	if type(options) ~= 'table' or #options == 0 then return end
	for _, option in ipairs(options) do
		if not option.TraitToReplace then return end
	end

	local gold = { ItemName = 'FallbackGold', Rarity = 'Common' }
	if #options >= game.GetTotalLootChoices() then
		options[#options] = gold
	else
		table.insert(options, gold)
	end
end
