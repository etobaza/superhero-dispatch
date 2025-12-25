--!strict
--[[
	Cards.luau
	All card definitions and card pool generation.
]]

local Types = require(script.Parent.Parent.Types)

local Cards = {}

--------------------------------------------------------------------------------
-- CARDS DATABASE
--------------------------------------------------------------------------------

Cards.Definitions = {
	-- COMMON CARDS
	rookie_hero = {
		Id = "rookie_hero",
		Name = "Rookie Hero",
		Rarity = "Common" :: Types.Rarity,
		BaseMultiplier = 1.0,
	},
	street_guardian = {
		Id = "street_guardian",
		Name = "Street Guardian",
		Rarity = "Common" :: Types.Rarity,
		BaseMultiplier = 1.0,
	},
	night_watch = {
		Id = "night_watch",
		Name = "Night Watch",
		Rarity = "Common" :: Types.Rarity,
		BaseMultiplier = 1.0,
	},
	civic_defender = {
		Id = "civic_defender",
		Name = "Civic Defender",
		Rarity = "Common" :: Types.Rarity,
		BaseMultiplier = 1.0,
	},

	-- RARE CARDS
	shadow_striker = {
		Id = "shadow_striker",
		Name = "Shadow Striker",
		Rarity = "Rare" :: Types.Rarity,
		BaseMultiplier = 1.3,
	},
	iron_fist = {
		Id = "iron_fist",
		Name = "Iron Fist",
		Rarity = "Rare" :: Types.Rarity,
		BaseMultiplier = 1.3,
	},
	swift_justice = {
		Id = "swift_justice",
		Name = "Swift Justice",
		Rarity = "Rare" :: Types.Rarity,
		BaseMultiplier = 1.3,
	},
	storm_caller = {
		Id = "storm_caller",
		Name = "Storm Caller",
		Rarity = "Rare" :: Types.Rarity,
		BaseMultiplier = 1.3,
	},

	-- EPIC CARDS
	crimson_avenger = {
		Id = "crimson_avenger",
		Name = "Crimson Avenger",
		Rarity = "Epic" :: Types.Rarity,
		BaseMultiplier = 1.7,
	},
	quantum_shield = {
		Id = "quantum_shield",
		Name = "Quantum Shield",
		Rarity = "Epic" :: Types.Rarity,
		BaseMultiplier = 1.7,
	},
	phoenix_flame = {
		Id = "phoenix_flame",
		Name = "Phoenix Flame",
		Rarity = "Epic" :: Types.Rarity,
		BaseMultiplier = 1.7,
	},
	mind_warden = {
		Id = "mind_warden",
		Name = "Mind Warden",
		Rarity = "Epic" :: Types.Rarity,
		BaseMultiplier = 1.7,
	},

	-- LEGENDARY CARDS
	omega_sentinel = {
		Id = "omega_sentinel",
		Name = "Omega Sentinel",
		Rarity = "Legendary" :: Types.Rarity,
		BaseMultiplier = 2.3,
	},
	void_walker = {
		Id = "void_walker",
		Name = "Void Walker",
		Rarity = "Legendary" :: Types.Rarity,
		BaseMultiplier = 2.3,
	},
	eternal_guardian = {
		Id = "eternal_guardian",
		Name = "Eternal Guardian",
		Rarity = "Legendary" :: Types.Rarity,
		BaseMultiplier = 2.3,
	},
	cosmic_champion = {
		Id = "cosmic_champion",
		Name = "Cosmic Champion",
		Rarity = "Legendary" :: Types.Rarity,
		BaseMultiplier = 2.3,
	},
}

--------------------------------------------------------------------------------
-- CARD POOLS BY RARITY
--------------------------------------------------------------------------------

Cards.Pools = {
	Common = {} :: { string },
	Rare = {} :: { string },
	Epic = {} :: { string },
	Legendary = {} :: { string },
}

do
	for cardId, cardDef in pairs(Cards.Definitions) do
		local rarity = cardDef.Rarity
		local pool = Cards.Pools[rarity]
		if pool then
			table.insert(pool, cardId)
		end
	end
end

return Cards
