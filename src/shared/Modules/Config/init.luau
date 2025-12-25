--!nonstrict
--[[
	Config/init.luau
	Central configuration aggregator.
]]

local Economy = require(script.Economy)
local Cards = require(script.Cards)
local Cases = require(script.Cases)
local Dispatches = require(script.Dispatches)
local Districts = require(script.Districts)
local Utils = require(script.Utils)

local Config = {}

--------------------------------------------------------------------------------
-- SUB-MODULES
--------------------------------------------------------------------------------

Config.Economy = Economy
Config.Cards = Cards
Config.Cases = Cases
Config.Dispatches = Dispatches
Config.Districts = Districts
Config.Utils = Utils

--------------------------------------------------------------------------------
-- ALIASES
--------------------------------------------------------------------------------

-- Economy settings
Config.Rarities = Economy.Rarities
Config.Upgrades = Economy.Upgrades
Config.RateLimits = Economy.RateLimits
Config.DispatchDropTable = Economy.DispatchDropTable

-- Cards
Config.Cards = Cards.Definitions
Config.CardPools = Cards.Pools

-- Cases
Config.Cases = Cases.Definitions

-- Dispatches
Config.DispatchJobs = Dispatches.Jobs
Config.DispatchSlots = Dispatches.Slots

-- Districts
Config.Districts = Districts.Definitions

--------------------------------------------------------------------------------
-- DEFAULT PLAYER DATA
--------------------------------------------------------------------------------

Config.DefaultPlayerData = {
	Credits = Economy.StartingCredits,
	Cards = {
		[Economy.StarterCardId] = {
			CardId = Economy.StarterCardId,
			Level = 1,
			Shards = 0,
		},
	},
	EquippedCardId = Economy.StarterCardId,
	DispatchSlots = 1,
	ActiveDispatches = {},
	UnlockedDistricts = Districts.DefaultUnlocked,
	TotalClicks = 0,
	TotalCreditsEarned = 0,
	Rebirths = 0,
}

--------------------------------------------------------------------------------
-- UTILITY FUNCTIONS
--------------------------------------------------------------------------------

Config.CalculateMultiplier = Utils.CalculateMultiplier
Config.CalculateClickValue = Utils.CalculateClickValue
Config.CalculateDispatchPayout = Utils.CalculateDispatchPayout
Config.GetUpgradeCost = Utils.GetUpgradeCost
Config.RollRarity = Utils.RollRarity
Config.RollCardFromRarity = Utils.RollCardFromRarity

return Config
