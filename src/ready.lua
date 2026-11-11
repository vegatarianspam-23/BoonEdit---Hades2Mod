---@meta _


local traitText = rom.path.combine(rom.paths.Content, 'Game/Text/en/TraitText.en.sjson')
sjson.hook(traitText, function(data)
	return sjson_TraitText(data)
end)

local helpText = rom.path.combine(rom.paths.Content, 'Game/Text/en/HelpText.en.sjson')
sjson.hook(helpText, function(data)
	return sjson_HelpText(data)
end)

local enemyProjectiles = rom.path.combine(rom.paths.Content, 'Game/Projectiles/Enemy_General_Projectiles.sjson')
sjson.hook(enemyProjectiles, function(data)
	return sjson_EnemyProjectiles(data)
end)

local playerProjectiles = rom.path.combine(rom.paths.Content, 'Game/Projectiles/PlayerProjectiles.sjson')
sjson.hook(playerProjectiles, function(data)
	return sjson_PlayerProjectiles(data)
end)

local castVfx = rom.path.combine(rom.paths.Content, 'Game/Animations/Melinoe_Cast_VFX.sjson')
sjson.hook(castVfx, function(data)
	return sjson_CastVfx(data)
end)

local aresVfx = rom.path.combine(rom.paths.Content, 'Game/Animations/Melinoe_Ares_VFX.sjson')
sjson.hook(aresVfx, function(data)
	return sjson_AresVfx(data)
end)

local poseidonVfx = rom.path.combine(rom.paths.Content, 'Game/Animations/Melinoe_Poseidon_VFX.sjson')
sjson.hook(poseidonVfx, function(data)
	return sjson_PoseidonVfx(data)
end)

local hestiaVfx = rom.path.combine(rom.paths.Content, 'Game/Animations/Melinoe_Hestia_VFX.sjson')
sjson.hook(hestiaVfx, function(data)
	return sjson_HestiaVfx(data)
end)


modutil.mod.Path.Wrap("SetupMap", function(base, ...)
	prefix_SetupMap()
	return base(...)
end)

modutil.mod.Path.Wrap("WeaponCastFired", function(base, owner, weaponData, args, triggerArgs)
	if not triggerArgs or not triggerArgs.ProjectileId then return end
	return base(owner, weaponData, args, triggerArgs)
end)

modutil.mod.Path.Wrap("StartNewRun", function(base, currentRun, args)
	boon_patches_reconcile(args and args.ActiveBounty or false)
	return base(currentRun, args)
end)

modutil.mod.Path.Wrap("FillInShopOptions", function(base, args)
	if args and args.StoreData then
		args.StoreData = boon_edit_trial_shop(args.StoreData)
	end
	return base(args)
end)

modutil.mod.Path.Wrap("ChooseRoomReward", function(base, run, room, rewardStoreName, previouslyChosenRewards, args)
	local chosen = base(run, room, rewardStoreName, previouslyChosenRewards, args)
	local fallback = chosen == "RoomRewardHealDrop" and boon_edit_trial_reward_fallback()
	if fallback and room and room.Reward and room.Reward.Name == "RoomRewardHealDrop" then
		room.Reward = { Name = fallback }
		return fallback
	end
	return chosen
end)

modutil.mod.Path.Wrap("RandomFogSpawn", function(base, unit, args)
	while game.CurrentRun and not game.CurrentRun.CurrentRoom do
		game.wait(0.1)
	end
	return base(unit, args)
end)

modutil.mod.Path.Wrap("IsTraitEligible", function(base, traitData, args)
	if traitData and boon_edit_trial_blocks(traitData.Name) then return false end
	return base(traitData, args)
end)

modutil.mod.Path.Wrap("GetTraitTooltip", function(base, trait, args)
	return boon_edit_text_id(base(trait, args))
end)

modutil.mod.Path.Wrap("GetTraitTooltipTitle", function(base, trait)
	return boon_edit_text_id(base(trait))
end)

modutil.mod.Path.Wrap("CreateTextBox", function(base, args)
	return base(boon_edit_text_args(args))
end)

modutil.mod.Path.Wrap("ModifyTextBox", function(base, args)
	return base(boon_edit_text_args(args))
end)


local TRAY_TRAITS = {
	BoonEditFlawlessExecutionBoon = true,
	BoonEditFlawlessExecutionDuoBoon = true,
}

local function tray_lists(trait)
	return TRAY_TRAITS[trait.Name] == true
end

local trayListing = nil

local function tray_proxy(trait)
	local proxy = game.ShallowCopyTable(trait)
	proxy.SWuTrayProxy = true
	proxy.AnchorId = nil
	proxy.TraitInfoCardId = nil
	proxy.TraitInfoChargeId = nil
	proxy.CustomLabel = nil
	return proxy
end

modutil.mod.Path.Wrap("TraitTrayShowTraits", function(base, ...)
	trayListing = 'tray'
	local result = base(...)
	trayListing = nil
	return result
end)

modutil.mod.Path.Wrap("ShowTraitUI", function(base, ...)
	local result = base(...)
	if trayListing ~= 'tray' then return result end
	trayListing = nil
	local shallowCopy = game.ShallowCopyTable
	game.ShallowCopyTable = function(orig, ...)
		game.ShallowCopyTable = shallowCopy
		local copy = shallowCopy(orig, ...)
		if type(copy) ~= 'table' or not game.CurrentRun or not game.CurrentRun.Hero or orig ~= game.CurrentRun.Hero.Traits then
			return copy
		end
		for i, trait in pairs(copy) do
			if type(trait) == 'table' and not trait.SWuTrayProxy and trait.ShowInHUD and tray_lists(trait) then
				copy[i] = tray_proxy(trait)
			end
		end
		return copy
	end
	return result
end)

modutil.mod.Path.Wrap("IsShownInHUD", function(base, trait, ...)
	if trait and trait.SWuTrayProxy then return false end
	return base(trait, ...)
end)
