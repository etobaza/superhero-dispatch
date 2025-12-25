--!strict
--[[
	Dispatches.luau
	Dispatch job definitions and slot configuration.
]]

local Dispatches = {}

--------------------------------------------------------------------------------
-- DISPATCH JOBS
--------------------------------------------------------------------------------

Dispatches.Jobs = {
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
--------------------------------------------------------------------------------

Dispatches.Slots = {
	MaxSlots = 3,

	-- Slot 1 is free
	UnlockCosts = {
		[2] = 5000,
		[3] = 25000,
	},
}

return Dispatches
