--!strict
--[[
	Cases.luau
	All case definitions.
]]

local Cases = {}

--------------------------------------------------------------------------------
-- CASES
--------------------------------------------------------------------------------

Cases.Definitions = {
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

return Cases
