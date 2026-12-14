---@meta _


local GLOW_EFFECT = 'DelayedKnockbackEffect'

once('MoltenTouchGlow', function()
	if not boon_edit_on('MoltenTouch') then return end

	local moltenTouch = game.TraitData.AntiArmorBoon
	local tuning = mod.tuning.MoltenTouch
	local weapons = game.AddLinkedWeapons(game.WeaponSets.HeroPrimarySecondaryWeapons)

	moltenTouch.AddOutgoingDamageModifiers = nil
	moltenTouch.AddOutgoingDamageModifiersArray = {
		{
			ValidActiveEffects = { GLOW_EFFECT },
			ValidWeapons = weapons,
			ValidWeaponsLookup = game.ToLookup(weapons),
			ValidWeaponMultiplier = 1 + tuning.GlowBonus.Common,
			BoonEditMoltenGlow = true,
		},
	}
	moltenTouch.BoonEditMoltenGlowBonus = tuning.GlowBonus.Common

	moltenTouch.OnEnemyDamagedAction = {
		FunctionName = _PLUGIN.guid .. '.MoltenTouchArmorStrip',
		ValidWeapons = weapons,
		ValidWeaponsLookup = game.ToLookup(weapons),
	}

	moltenTouch.StatLines = { 'BoonEditMoltenGlowStatDisplay' }
	moltenTouch.ExtractValues = with_keyword_extracts({
		{ Key = 'BoonEditMoltenGlowBonus', ExtractAs = 'TooltipGlowBonus', Format = 'Percent' },
	}, 'DelayedKnockback')

	modutil.mod.Path.Wrap('GetProcessedTraitData', function(base, args)
		local trait = base(args)
		molten_touch_rarity(trait)
		return trait
	end)
end)


function molten_touch_rarity(trait)
	if not trait or trait.Name ~= 'AntiArmorBoon' or not boon_edit_on('MoltenTouch') then return end

	local bonuses = mod.tuning.MoltenTouch.GlowBonus
	local bonus = bonuses[trait.Rarity or 'Common'] or bonuses.Common

	for _, modifier in ipairs(trait.AddOutgoingDamageModifiersArray or {}) do
		if modifier.BoonEditMoltenGlow then
			modifier.ValidWeaponMultiplier = 1 + bonus
		end
	end
	trait.BoonEditMoltenGlowBonus = bonus
end


function mod.MoltenTouchArmorStrip(victim, _functionArgs, triggerArgs)
	if not boon_edit_on('MoltenTouch') then return end
	if not victim or victim.IsDead or victim == game.CurrentRun.Hero then return end
	if not triggerArgs or triggerArgs.EffectName ~= nil or triggerArgs.SourceWeapon == nil then return end
	if not (victim.ActiveEffects and victim.ActiveEffects[GLOW_EFFECT]) then return end

	local armor = victim.HealthBuffer
	if not armor or armor <= 0 then return end

	local strip = mod.tuning.MoltenTouch.GlowArmorStrip
	if not strip or strip <= 0 then return end

	if strip >= 1 then
		victim.HealthBuffer = 0
		game.DoEnemyHealthBufferDeplete(victim)
		game.thread(game.ArmorBreakPresentation, victim)
	else
		victim.HealthBuffer = armor * (1 - strip)
	end
	game.UpdateHealthBar(victim, 0, { Force = true })
end
