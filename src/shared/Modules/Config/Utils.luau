--!nonstrict
--[[
	Utils.luau
	Utility functions for balance calculations.
]]

local Types = require(script.Parent.Parent.Types)
local Economy = require(script.Parent.Economy)
local Cards = require(script.Parent.Cards)

local Utils = {}

--[[
	Calculate the final multiplier for a card at a given level.
	Formula: BaseMultiplier + (Level - 1) * LevelMultiplierBonus
]]
function Utils.CalculateMultiplier(cardId: string, level: number): number
	local cardDef = Cards.Definitions[cardId]
	if not cardDef then
		return Economy.BaseClickValue
	end

	local baseMultiplier = cardDef.BaseMultiplier
	local levelBonus = (level - 1) * Economy.Upgrades.LevelMultiplierBonus

	return baseMultiplier + levelBonus
end

--[[
	Calculate credits earned from a click.
	Formula: BaseClickValue * CardMultiplier
]]
function Utils.CalculateClickValue(cardId: string, level: number): number
	local multiplier = Utils.CalculateMultiplier(cardId, level)
	return Economy.BaseClickValue * multiplier
end

--[[
	Calculate dispatch payout.
	Formula: JobBaseCredits * CardMultiplier
]]
function Utils.CalculateDispatchPayout(jobId: string, cardId: string, level: number): number
	local Dispatches = require(script.Parent.Dispatches)
	local job = Dispatches.Jobs[jobId]
	if not job then
		return 0
	end

	local multiplier = Utils.CalculateMultiplier(cardId, level)
	return math.floor(job.BaseCredits * multiplier)
end

--[[
	Get shard cost for upgrading to a specific level.
]]
function Utils.GetUpgradeCost(targetLevel: number): number?
	return Economy.Upgrades.ShardCosts[targetLevel]
end

--[[
	Pick a random rarity from a drop table using weighted selection.
]]
function Utils.RollRarity(dropTable: Types.DropTable): Types.Rarity
	local totalWeight = 0
	totalWeight += dropTable.Common or 0
	totalWeight += dropTable.Rare or 0
	totalWeight += dropTable.Epic or 0
	totalWeight += dropTable.Legendary or 0

	local roll = math.random() * totalWeight
	local cumulative = 0

	if dropTable.Common then
		cumulative += dropTable.Common
		if roll <= cumulative then
			return "Common"
		end
	end
	if dropTable.Rare then
		cumulative += dropTable.Rare
		if roll <= cumulative then
			return "Rare"
		end
	end
	if dropTable.Epic then
		cumulative += dropTable.Epic
		if roll <= cumulative then
			return "Epic"
		end
	end
	if dropTable.Legendary then
		cumulative += dropTable.Legendary
		if roll <= cumulative then
			return "Legendary"
		end
	end

	return "Common"
end

--[[
	Pick a random card from a rarity pool.
]]
function Utils.RollCardFromRarity(rarity: Types.Rarity): string?
	local pool = Cards.Pools[rarity]
	if not pool or #pool == 0 then
		return nil
	end

	return pool[math.random(1, #pool)]
end

return Utils
