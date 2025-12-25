--!strict
--[[
	Districts.luau
	District definitions for game progression.
]]

local Districts = {}

--------------------------------------------------------------------------------
-- DISTRICTS
-- Unlock via rebirths, provides credit multiplier bonus
--------------------------------------------------------------------------------

Districts.Definitions = {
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
-- DEFAULT UNLOCKED DISTRICTS
--------------------------------------------------------------------------------

Districts.DefaultUnlocked = { downtown = true }

return Districts
