---@meta _


local HEARTY_APPETITE = 'MaxHealthDamageBoon'


once('HeartyAppetite', function()
	if not boon_edit_on('HeartyAppetite') then return end

	local trait = game.TraitData[HEARTY_APPETITE]
	if not trait then return end

	trait.TraitHealingBonus = mod.tuning.HeartyAppetite.HealingBonus
	trait.AcquireFunctionName = _PLUGIN.guid .. '.HeartyAppetiteAcquire'
	trait.AcquireFunctionArgs = nil

	trait.StatLines = trait.StatLines or {}
	table.insert(trait.StatLines, 'BoonEditHeartyAppetiteHealingStatDisplay')

	trait.ExtractValues = trait.ExtractValues or {}
	table.insert(trait.ExtractValues, {
		Key = 'TraitHealingBonus',
		ExtractAs = 'TooltipHealingBonus',
		Format = 'PercentDelta',
	})

	trait.CustomStatLinesWithShrineUpgrade = {
		ShrineUpgradeName = 'HealingReductionShrineUpgrade',
		StatLines = {
			'HealthDamageStatDisplay',
			'BoonEditHeartyAppetiteHealingStatDisplay',
			'HealingReductionNotice',
		},
	}
end)


function hearty_appetite_drop_food(count)
	local tuning = mod.tuning.HeartyAppetite
	game.wait(tuning.Delay)

	local hero = game.CurrentRun and game.CurrentRun.Hero
	if not hero or not game.CurrentRun.CurrentRoom then return end

	local where = game.GetLocation({ Id = hero.ObjectId })

	for _ = 1, count do
		local foodId = game.SpawnObstacle({
			Name = tuning.Food,
			Group = 'Standing',
			LocationX = where.X + game.RandomFloat(-tuning.Spread, tuning.Spread),
			LocationY = where.Y + game.RandomFloat(-tuning.Spread, tuning.Spread),
		})
		if not foodId then return end

		local food = game.CreateConsumableItem(foodId, tuning.Food, 0)

		if food and food.ObjectId then
			game.ApplyUpwardForce({ Id = food.ObjectId, Speed = game.RandomFloat(500, 700) })
			game.ApplyForce({
				Id = food.ObjectId,
				Speed = game.RandomFloat(75, 150),
				Angle = game.RandomFloat(0, 360),
				SelfApplied = true,
			})
		end
	end
end


---@diagnostic disable-next-line: unused-local
function mod.HeartyAppetiteAcquire(args, traitData, addArgs)
	if not boon_edit_on('HeartyAppetite') then return end
	game.thread(hearty_appetite_drop_food, mod.tuning.HeartyAppetite.FoodOnPickup)
end
