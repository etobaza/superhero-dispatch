--!strict
--[[
	Economy.luau
]]

local Economy = {}

--------------------------------------------------------------------------------
-- CORE ECONOMY SETTINGS
--------------------------------------------------------------------------------

Economy.BaseClickValue = 1
Economy.StartingCredits = 100
Economy.StarterCardId = "rookie_hero"

--------------------------------------------------------------------------------
-- RARITY SETTINGS
-- BaseMultiplier: Starting multiplier for cards of this rarity
-- ShardValue: How many shards a duplicate of this rarity gives
--------------------------------------------------------------------------------

Economy.Rarities = {
	Common = { BaseMultiplier = 1.0, ShardValue = 5 },
	Rare = { BaseMultiplier = 1.3, ShardValue = 15 },
	Epic = { BaseMultiplier = 1.7, ShardValue = 50 },
	Legendary = { BaseMultiplier = 2.3, ShardValue = 150 },
}

--------------------------------------------------------------------------------
-- UPGRADE SETTINGS
--------------------------------------------------------------------------------

Economy.Upgrades = {
	MaxLevel = 10,

	-- Multiplier bonus per level above 1
	-- Formula: FinalMultiplier = BaseMultiplier + (Level - 1) * LevelMultiplierBonus
	LevelMultiplierBonus = 0.1,

	-- Shards required to upgrade TO each level
	ShardCosts = {
		[2] = 20,
		[3] = 40,
		[4] = 70,
		[5] = 110,
		[6] = 170,
		[7] = 260,
		[8] = 400,
		[9] = 600,
		[10] = 900,
	},
}

--------------------------------------------------------------------------------
-- RATE LIMITING & SECURITY
--------------------------------------------------------------------------------

Economy.RateLimits = {
	-- Maximum clicks per second
	MaxClicksPerSecond = 20,

	-- Rate limit window duration
	RateLimitWindow = 1.0,

	-- Cooldown before warning about rate limiting again
	WarningCooldown = 5.0,

	-- Minimum time between dispatch starts
	DispatchCooldown = 0.5,

	-- Minimum time between case opens
	CaseOpenCooldown = 0.5,

	-- Maximum pending requests before throttling
	MaxPendingRequests = 10,
}

--------------------------------------------------------------------------------
-- DEFAULT DROP TABLE FOR DISPATCH REWARDS
--------------------------------------------------------------------------------

Economy.DispatchDropTable = {
	Common = 60,
	Rare = 30,
	Epic = 9,
	Legendary = 1,
}

return Economy
