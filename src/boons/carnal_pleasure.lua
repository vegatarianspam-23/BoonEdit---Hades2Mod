---@meta _


local HEARTTHROB = 'AphroditeBurst'


function carnal_pleasure_held()
	return boon_edit_on('CarnalPleasure') and game.HeroHasTrait('BloodManaBurstBoon')
end


boon_patch('CarnalPleasure', 'BloodManaBurstBoon', function(carnal)
	local tuning = mod.tuning.CarnalPleasure

	carnal.DropManaBurstChance = tuning.PickupHeartthrobChance
	carnal.BoonEditManaPerPlasma = tuning.ManaPerPlasma
	carnal.BoonEditDamagePerPlasma = tuning.DamagePerPlasma

	carnal.StatLines = { 'BoonEditCarnalManaStatDisplay' }
	if tuning.BonusPower then table.insert(carnal.StatLines, 'BoonEditCarnalDamageStatDisplay') end

	local extracts = {
		{ Key = 'BoonEditManaPerPlasma', ExtractAs = 'TooltipManaPerPlasma' },
		{ Key = 'BoonEditDamagePerPlasma', ExtractAs = 'TooltipDamagePerPlasma', IncludeSigns = true,
			SkipAutoExtract = not tuning.BonusPower or nil },
	}
	for _, extract in ipairs(carnal.ExtractValues or {}) do
		if extract.SkipAutoExtract then table.insert(extracts, extract) end
	end
	carnal.ExtractValues = extracts
end)


once('CarnalPleasureManaSpend', function()
	modutil.mod.Path.Wrap("BloodDropUse", function(base, args, consumable)
		local result = base(args, consumable)
		carnal_pleasure_spend_mana()
		return result
	end)

	modutil.mod.Path.Wrap("CheckClearCastManaRefund", function(base, functionArgs, manaDelta, triggerArgs)
		if triggerArgs and triggerArgs.BoonEditPlasmaSpend then return end
		return base(functionArgs, manaDelta, triggerArgs)
	end)

	modutil.mod.Path.Wrap("CheckOverTimeManaRefund", function(base, functionArgs, manaDelta, triggerArgs)
		if triggerArgs and triggerArgs.BoonEditPlasmaSpend then return end
		return base(functionArgs, manaDelta, triggerArgs)
	end)

	modutil.mod.Path.Wrap("ChargeSpell", function(base, manaDelta, args)
		if args and args.BoonEditPlasmaSpend and not mod.tuning.CarnalPleasure.ChargeHex then return end
		return base(manaDelta, args)
	end)

	modutil.mod.Path.Wrap("CalculateBaseDamageAdditions", function(base, attacker, victim, triggerArgs)
		return base(attacker, victim, triggerArgs) + carnal_pleasure_heartthrob_power(attacker, triggerArgs)
	end)

	modutil.mod.Path.Wrap("CreateProjectileFromUnit", function(base, args)
		carnal_pleasure_grow_heartthrob(args)
		return base(args)
	end)
end)


local function carnal_pleasure_plasma()
	local room = game.CurrentRun and game.CurrentRun.CurrentRoom
	return (room and room.BloodDropCount) or 0
end


function carnal_pleasure_grow_heartthrob(args)
	if not args or args.Name ~= HEARTTHROB then return end
	if not carnal_pleasure_held() then return end

	local tuning = mod.tuning.CarnalPleasure
	local plasma = carnal_pleasure_plasma()
	if plasma <= 0 then return end

	args.BlastRadiusModifier = (args.BlastRadiusModifier or 1) * (1 + plasma * tuning.BlastSizePerPlasma)
	args.ScaleMultiplier = (args.ScaleMultiplier or 1) * (1 + math.min(plasma * tuning.VisualSizePerPlasma, tuning.MaxVisualSize))
end


function carnal_pleasure_spend_mana()
	if not carnal_pleasure_held() then return end

	local plasma = game.GetTotalHeroTraitValue('BloodDropMultiplier', { IsMultiplier = true })
	local mana = plasma * mod.tuning.CarnalPleasure.ManaPerPlasma
	if mana <= 0 then return end

	game.thread(game.CheckOnManaSpendPowers, -mana, { BoonEditPlasmaSpend = true })
end


function carnal_pleasure_heartthrob_power(attacker, triggerArgs)
	if not triggerArgs or triggerArgs.EffectName or triggerArgs.SourceProjectile ~= HEARTTHROB then return 0 end
	if attacker ~= (game.CurrentRun and game.CurrentRun.Hero) then return 0 end
	if not carnal_pleasure_held() or not mod.tuning.CarnalPleasure.BonusPower then return 0 end

	return carnal_pleasure_plasma() * mod.tuning.CarnalPleasure.DamagePerPlasma
end
