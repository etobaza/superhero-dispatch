--!strict
--[[
	CurrencyService.luau
	Handles currency operations.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")

local Types = require(Shared.Modules.Types)

local PlayerDataService: any

--------------------------------------------------------------------------------
-- SERVICE
--------------------------------------------------------------------------------

local CurrencyService = {}

local isInitialized = false

--------------------------------------------------------------------------------
-- PUBLIC: Add credits to player
--------------------------------------------------------------------------------

function CurrencyService.AddCredits(player: Player, amount: number): boolean
	if amount <= 0 then
		return false
	end

	return PlayerDataService:UpdateData(player, function(data: Types.PlayerData)
		data.Credits += amount
		data.TotalCreditsEarned += amount
	end)
end

--------------------------------------------------------------------------------
-- PUBLIC: Spend credits
--------------------------------------------------------------------------------

function CurrencyService.SpendCredits(player: Player, amount: number): boolean
	if amount <= 0 then
		return false
	end

	local data = PlayerDataService:GetData(player)
	if not data or data.Credits < amount then
		return false
	end

	return PlayerDataService:UpdateData(player, function(playerData: Types.PlayerData)
		playerData.Credits -= amount
	end)
end

--------------------------------------------------------------------------------
-- PUBLIC: Check if player can afford
--------------------------------------------------------------------------------

function CurrencyService.CanAfford(player: Player, amount: number): boolean
	local data = PlayerDataService:GetData(player)
	return data ~= nil and data.Credits >= amount
end

--------------------------------------------------------------------------------
-- PUBLIC: Get current credits
--------------------------------------------------------------------------------

function CurrencyService.GetCredits(player: Player): number
	local data = PlayerDataService:GetData(player)
	return data and data.Credits or 0
end

--------------------------------------------------------------------------------
-- PUBLIC: Add shards to a specific card
--------------------------------------------------------------------------------

function CurrencyService.AddShards(player: Player, cardId: string, amount: number): boolean
	if amount <= 0 then
		return false
	end

	return PlayerDataService:UpdateData(player, function(data: Types.PlayerData)
		local card = data.Cards[cardId]
		if card then
			card.Shards += amount
		end
	end)
end

--------------------------------------------------------------------------------
-- PUBLIC: Spend shards from a specific card
--------------------------------------------------------------------------------

function CurrencyService.SpendShards(player: Player, cardId: string, amount: number): boolean
	if amount <= 0 then
		return false
	end

	local data = PlayerDataService:GetData(player)
	if not data then
		return false
	end

	local card = data.Cards[cardId]
	if not card or card.Shards < amount then
		return false
	end

	return PlayerDataService:UpdateData(player, function(playerData: Types.PlayerData)
		local ownedCard = playerData.Cards[cardId]
		if ownedCard then
			ownedCard.Shards -= amount
		end
	end)
end

--------------------------------------------------------------------------------
-- PUBLIC: Get shards for a specific card
--------------------------------------------------------------------------------

function CurrencyService.GetShards(player: Player, cardId: string): number
	local data = PlayerDataService:GetData(player)
	if not data then
		return 0
	end

	local card = data.Cards[cardId]
	return card and card.Shards or 0
end

--------------------------------------------------------------------------------
-- PUBLIC: Initialize service with dependencies
--------------------------------------------------------------------------------

function CurrencyService.Init(deps: { PlayerDataService: any })
	if isInitialized then
		return
	end
	isInitialized = true

	PlayerDataService = deps.PlayerDataService

	print("[CurrencyService] Initialized")
end

--------------------------------------------------------------------------------
-- PUBLIC: Start service
--------------------------------------------------------------------------------

function CurrencyService.Start()
	print("[CurrencyService] Started")
end

return CurrencyService
