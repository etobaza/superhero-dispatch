--!nonstrict
--[[
	Config.luau
	Central configuration for all game balance and constants.
]]

local Types = require(script.Parent.Types)

local Config = {}

--------------------------------------------------------------------------------
-- CORE ECONOMY SETTINGS
--------------------------------------------------------------------------------

Config.Economy = {
	-- Base click value before any multipliers
	BaseClickValue = 1,

	-- Starting credits for new players
	StartingCredits = 100,

	-- Starting card ID
	StarterCardId = "rookie_hero",
}

--------------------------------------------------------------------------------
-- RARITY SETTINGS
-- BaseMultiplier: Starting multiplier for cards of this rarity
-- ShardValue: How many shards a duplicate of this rarity gives
--------------------------------------------------------------------------------

Config.Rarities = {
	Common = { BaseMultiplier = 1.0, ShardValue = 5 },
	Rare = { BaseMultiplier = 1.3, ShardValue = 15 },
	Epic = { BaseMultiplier = 1.7, ShardValue = 50 },
	Legendary = { BaseMultiplier = 2.3, ShardValue = 150 },
}

--------------------------------------------------------------------------------
-- UPGRADE SETTINGS
-- LevelMultiplierBonus: Added to base multiplier per level (Level 2 = base + 0.1)
-- ShardCosts: Shards required to upgrade TO that level
--------------------------------------------------------------------------------

Config.Upgrades = {
	MaxLevel = 10,

	-- Multiplier bonus per level above 1
	-- Formula: FinalMultiplier = BaseMultiplier + (Level - 1) * LevelMultiplierBonus
	LevelMultiplierBonus = 0.1,

	-- Shards required to upgrade TO each level
	-- Formula pattern: Each level costs ~1.5x previous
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
-- DISPATCH JOBS
-- Duration in seconds, BaseCredits is payout before multipliers
--------------------------------------------------------------------------------

Config.DispatchJobs = {
	quick_patrol = {
		Id = "quick_patrol",
		Name = "Quick Patrol",
		Duration = 30,
		BaseCredits = 40,
		ShardChance = 0.05,
		ShardAmount = { Min = 1, Max = 3 },
		CardDropChance = 0.02,
		RequiredDistrict = nil,
	},

	street_sweep = {
		Id = "street_sweep",
		Name = "Street Sweep",
		Duration = 120, -- 2 minutes
		BaseCredits = 200,
		ShardChance = 0.10,
		ShardAmount = { Min = 2, Max = 5 },
		CardDropChance = 0.05,
		RequiredDistrict = nil,
	},

	district_defense = {
		Id = "district_defense",
		Name = "District Defense",
		Duration = 480, -- 8 minutes
		BaseCredits = 900,
		ShardChance = 0.20,
		ShardAmount = { Min = 5, Max = 10 },
		CardDropChance = 0.10,
		RequiredDistrict = nil,
	},
}

--------------------------------------------------------------------------------
-- DISPATCH SLOTS
-- Cost to unlock each additional slot
--------------------------------------------------------------------------------

Config.DispatchSlots = {
	MaxSlots = 3,

	-- 1 is free
	UnlockCosts = {
		[2] = 5000,
		[3] = 25000,
	},
}

--------------------------------------------------------------------------------
-- CASES
-- DropTable weights are relative
--------------------------------------------------------------------------------

Config.Cases = {
	-- TIER 1: Downtown
	downtown_basic = {
		Id = "downtown_basic",
		Name = "Downtown Basic Case",
		Cost = 100,
		DropTable = { Common = 80, Rare = 18, Epic = 2, Legendary = 0 },
		RequiredDistrict = nil,
	},
	downtown_premium = {
		Id = "downtown_premium",
		Name = "Downtown Premium Case",
		Cost = 500,
		DropTable = { Common = 50, Rare = 35, Epic = 13, Legendary = 2 },
		RequiredDistrict = nil,
	},
	downtown_elite = {
		Id = "downtown_elite",
		Name = "Downtown Elite Case",
		Cost = 2000,
		DropTable = { Common = 20, Rare = 40, Epic = 30, Legendary = 10 },
		RequiredDistrict = nil,
	},

	-- TIER 2: Industrial
	industrial_basic = {
		Id = "industrial_basic",
		Name = "Industrial Basic Case",
		Cost = 300,
		DropTable = { Common = 70, Rare = 25, Epic = 5, Legendary = 0 },
		RequiredDistrict = "industrial",
	},
	industrial_premium = {
		Id = "industrial_premium",
		Name = "Industrial Premium Case",
		Cost = 1500,
		DropTable = { Common = 40, Rare = 40, Epic = 17, Legendary = 3 },
		RequiredDistrict = "industrial",
	},
	industrial_elite = {
		Id = "industrial_elite",
		Name = "Industrial Elite Case",
		Cost = 6000,
		DropTable = { Common = 10, Rare = 35, Epic = 40, Legendary = 15 },
		RequiredDistrict = "industrial",
	},

	-- TIER 3: Uptown
	uptown_basic = {
		Id = "uptown_basic",
		Name = "Uptown Basic Case",
		Cost = 800,
		DropTable = { Common = 60, Rare = 30, Epic = 9, Legendary = 1 },
		RequiredDistrict = "uptown",
	},
	uptown_premium = {
		Id = "uptown_premium",
		Name = "Uptown Premium Case",
		Cost = 4000,
		DropTable = { Common = 30, Rare = 40, Epic = 24, Legendary = 6 },
		RequiredDistrict = "uptown",
	},
	uptown_elite = {
		Id = "uptown_elite",
		Name = "Uptown Elite Case",
		Cost = 15000,
		DropTable = { Common = 5, Rare = 25, Epic = 45, Legendary = 25 },
		RequiredDistrict = "uptown",
	},

	-- TIER 4: Metropolis
	metropolis_basic = {
		Id = "metropolis_basic",
		Name = "Metropolis Basic Case",
		Cost = 2500,
		DropTable = { Common = 50, Rare = 35, Epic = 13, Legendary = 2 },
		RequiredDistrict = "metropolis",
	},
	metropolis_premium = {
		Id = "metropolis_premium",
		Name = "Metropolis Premium Case",
		Cost = 12000,
		DropTable = { Common = 20, Rare = 40, Epic = 30, Legendary = 10 },
		RequiredDistrict = "metropolis",
	},
	metropolis_elite = {
		Id = "metropolis_elite",
		Name = "Metropolis Elite Case",
		Cost = 50000,
		DropTable = { Common = 0, Rare = 15, Epic = 50, Legendary = 35 },
		RequiredDistrict = "metropolis",
	},

	-- SPECIAL CASES
	hero_spotlight = {
		Id = "hero_spotlight",
		Name = "Hero Spotlight Case",
		Cost = 100000,
		DropTable = { Common = 0, Rare = 0, Epic = 40, Legendary = 60 },
		RequiredDistrict = "metropolis",
	},
	daily_reward = {
		Id = "daily_reward",
		Name = "Daily Reward Case",
		Cost = 0, -- Free
		DropTable = { Common = 60, Rare = 30, Epic = 9, Legendary = 1 },
		RequiredDistrict = nil,
	},
	event_case = {
		Id = "event_case",
		Name = "Event Case",
		Cost = 1000,
		DropTable = { Common = 40, Rare = 35, Epic = 20, Legendary = 5 },
		RequiredDistrict = nil,
	},
}

--------------------------------------------------------------------------------
-- DISTRICTS
-- Unlock via rebirths, provides credit multiplier bonus
--------------------------------------------------------------------------------

Config.Districts = {
	downtown = {
		Id = "downtown",
		Name = "Downtown",
		UnlockCost = nil,
		RebirthsRequired = 0,
		CreditMultiplier = 1.0,
	},
	industrial = {
		Id = "industrial",
		Name = "Industrial District",
		UnlockCost = 10000,
		RebirthsRequired = 0,
		CreditMultiplier = 1.2,
	},
	uptown = {
		Id = "uptown",
		Name = "Uptown",
		UnlockCost = 50000,
		RebirthsRequired = 1,
		CreditMultiplier = 1.5,
	},
	metropolis = {
		Id = "metropolis",
		Name = "Metropolis",
		UnlockCost = 250000,
		RebirthsRequired = 3,
		CreditMultiplier = 2.0,
	},
}

--------------------------------------------------------------------------------
-- RATE LIMITING & SECURITY
--------------------------------------------------------------------------------

Config.RateLimits = {
	-- Maximum clicks per second
	MaxClicksPerSecond = 20,

	-- Minimum time between dispatch starts
	DispatchCooldown = 0.5,

	-- Minimum time between case opens
	CaseOpenCooldown = 0.5,

	-- Maximum pending requests before throttling
	MaxPendingRequests = 10,
}

--------------------------------------------------------------------------------
-- CARDS DATABASE
-- All card definitions with their base stats
--------------------------------------------------------------------------------

Config.Cards = {
	-- COMMON CARDS
	rookie_hero = {
		Id = "rookie_hero",
		Name = "Rookie Hero",
		Rarity = "Common",
		BaseMultiplier = 1.0,
	},
	street_guardian = {
		Id = "street_guardian",
		Name = "Street Guardian",
		Rarity = "Common",
		BaseMultiplier = 1.0,
	},
	night_watch = {
		Id = "night_watch",
		Name = "Night Watch",
		Rarity = "Common",
		BaseMultiplier = 1.0,
	},
	civic_defender = {
		Id = "civic_defender",
		Name = "Civic Defender",
		Rarity = "Common",
		BaseMultiplier = 1.0,
	},

	-- RARE CARDS
	shadow_striker = {
		Id = "shadow_striker",
		Name = "Shadow Striker",
		Rarity = "Rare",
		BaseMultiplier = 1.3,
	},
	iron_fist = {
		Id = "iron_fist",
		Name = "Iron Fist",
		Rarity = "Rare",
		BaseMultiplier = 1.3,
	},
	swift_justice = {
		Id = "swift_justice",
		Name = "Swift Justice",
		Rarity = "Rare",
		BaseMultiplier = 1.3,
	},
	storm_caller = {
		Id = "storm_caller",
		Name = "Storm Caller",
		Rarity = "Rare",
		BaseMultiplier = 1.3,
	},

	-- EPIC CARDS
	crimson_avenger = {
		Id = "crimson_avenger",
		Name = "Crimson Avenger",
		Rarity = "Epic",
		BaseMultiplier = 1.7,
	},
	quantum_shield = {
		Id = "quantum_shield",
		Name = "Quantum Shield",
		Rarity = "Epic",
		BaseMultiplier = 1.7,
	},
	phoenix_flame = {
		Id = "phoenix_flame",
		Name = "Phoenix Flame",
		Rarity = "Epic",
		BaseMultiplier = 1.7,
	},
	mind_warden = {
		Id = "mind_warden",
		Name = "Mind Warden",
		Rarity = "Epic",
		BaseMultiplier = 1.7,
	},

	-- LEGENDARY CARDS
	omega_sentinel = {
		Id = "omega_sentinel",
		Name = "Omega Sentinel",
		Rarity = "Legendary",
		BaseMultiplier = 2.3,
	},
	void_walker = {
		Id = "void_walker",
		Name = "Void Walker",
		Rarity = "Legendary",
		BaseMultiplier = 2.3,
	},
	eternal_guardian = {
		Id = "eternal_guardian",
		Name = "Eternal Guardian",
		Rarity = "Legendary",
		BaseMultiplier = 2.3,
	},
	cosmic_champion = {
		Id = "cosmic_champion",
		Name = "Cosmic Champion",
		Rarity = "Legendary",
		BaseMultiplier = 2.3,
	},
}

--------------------------------------------------------------------------------
-- CARD POOLS BY RARITY
-- Automatically built from Cards database
--------------------------------------------------------------------------------

Config.CardPools = {
	Common = {} :: { string },
	Rare = {} :: { string },
	Epic = {} :: { string },
	Legendary = {} :: { string },
}

-- Build card pools from card definitions
do
	for cardId, cardDef in pairs(Config.Cards) do
		local rarity = (cardDef :: any).Rarity :: Types.Rarity
		local pool = Config.CardPools[rarity]
		if pool then
			table.insert(pool, cardId)
		end
	end
end

--------------------------------------------------------------------------------
-- DEFAULT PLAYER DATA TEMPLATE
--------------------------------------------------------------------------------

Config.DefaultPlayerData = {
	Credits = Config.Economy.StartingCredits,
	Cards = {
		[Config.Economy.StarterCardId] = {
			CardId = Config.Economy.StarterCardId,
			Level = 1,
			Shards = 0,
		},
	},
	EquippedCardId = Config.Economy.StarterCardId,
	DispatchSlots = 1,
	ActiveDispatches = {},
	UnlockedDistricts = { downtown = true },
	TotalClicks = 0,
	TotalCreditsEarned = 0,
	Rebirths = 0,
}

--------------------------------------------------------------------------------
-- UTILITY FUNCTIONS FOR BALANCE CALCULATIONS
--------------------------------------------------------------------------------

--[[
	Calculate the final multiplier for a card at a given level.
	Formula: BaseMultiplier + (Level - 1) * LevelMultiplierBonus
]]
function Config.CalculateMultiplier(cardId: string, level: number): number
	local cardDef = Config.Cards[cardId]
	if not cardDef then
		return 1.0
	end

	local baseMultiplier = cardDef.BaseMultiplier
	local levelBonus = (level - 1) * Config.Upgrades.LevelMultiplierBonus

	return baseMultiplier + levelBonus
end

--[[
	Calculate credits earned from a click.
	Formula: BaseClickValue * CardMultiplier
]]
function Config.CalculateClickValue(cardId: string, level: number): number
	local multiplier = Config.CalculateMultiplier(cardId, level)
	return Config.Economy.BaseClickValue * multiplier
end

--[[
	Calculate dispatch payout.
	Formula: JobBaseCredits * CardMultiplier
]]
function Config.CalculateDispatchPayout(jobId: string, cardId: string, level: number): number
	local job = Config.DispatchJobs[jobId]
	if not job then
		return 0
	end

	local multiplier = Config.CalculateMultiplier(cardId, level)
	return math.floor(job.BaseCredits * multiplier)
end

--[[
	Get shard cost for upgrading to a specific level.
]]
function Config.GetUpgradeCost(targetLevel: number): number?
	return Config.Upgrades.ShardCosts[targetLevel]
end

--[[
	Pick a random rarity from a drop table using weighted selection.
]]
function Config.RollRarity(dropTable: Types.DropTable): Types.Rarity
	local rarities: { Types.Rarity } = { "Common", "Rare", "Epic", "Legendary" }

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
function Config.RollCardFromRarity(rarity: Types.Rarity): string?
	local pool = Config.CardPools[rarity]
	if not pool or #pool == 0 then
		return nil
	end

	return pool[math.random(1, #pool)]
end

return Config
